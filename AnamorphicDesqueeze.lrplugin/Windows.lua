local LrFileUtils = import "LrFileUtils"
local LrPathUtils = import "LrPathUtils"
local LrStringUtils = import "LrStringUtils"
local LrTasks = import "LrTasks"

local M = {}

local function run(log, arguments, script)
    -- Transport UTF-8 data separately from the PowerShell code. The resulting
    -- cmd.exe command contains only ASCII and never interpolates photo paths.
    local values = { log }
    for _, value in ipairs(arguments) do values[#values + 1] = tostring(value) end
    local encoded = LrStringUtils.encodeBase64(table.concat(values, "\0"))
    local code = [=[
$ErrorActionPreference = 'Stop'
$utf8 = [Text.UTF8Encoding]::new($false)
$a = $utf8.GetString([Convert]::FromBase64String(']=] .. encoded .. [=[')).Split([char]0)
function Write-Result([string]$text) { [IO.File]::WriteAllText($a[0], $text, $utf8) }
try {
]=] .. script .. [=[
} catch {
    Write-Result $_.Exception.Message
    exit 1
}
]=]
    local command = LrStringUtils.encodeBase64((code:gsub(".", "%0\0")))
    return LrTasks.execute('""%SystemRoot%\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" ' ..
        '-NoLogo -NoProfile -NonInteractive -EncodedCommand ' .. command .. '"')
end

function M.findExifTool(log)
    local bundled = LrPathUtils.child(LrPathUtils.child(_PLUGIN.path, "ExifTool"), "exiftool.exe")
    local status = run(log, { bundled }, [=[
    $path = $a[1]
    if (-not [IO.File]::Exists($path)) {
        $path = (Get-Command exiftool.exe -CommandType Application).Source
    }
    $version = & $path '-ver'
    if ($LASTEXITCODE -ne 0 -or "$version" -notmatch '^\d+\.\d+') { exit 1 }
    Write-Result $path
]=])
    if status == 0 then return LrFileUtils.readFile(log) end
end

function M.exifTool(executable, arguments, log, includeErrors)
    local values = { executable, _PLUGIN.path, includeErrors and "yes" or "no" }
    for _, argument in ipairs(arguments) do values[#values + 1] = argument end
    return run(log, values, [=[
    $proc = New-Object Diagnostics.Process
    $s = $proc.StartInfo
    $s.FileName = $a[1]
    $s.WorkingDirectory = $a[2]
    $s.Arguments = '-config SqueezeMark.config -charset filename=UTF8 -@ -'
    $s.UseShellExecute = $false
    $s.CreateNoWindow = $true
    $s.RedirectStandardInput = $true
    $s.RedirectStandardOutput = $true
    $s.RedirectStandardError = $true
    $s.StandardOutputEncoding = $utf8
    $s.StandardErrorEncoding = $utf8
    try {
        [void]$proc.Start()
        $stdout = $proc.StandardOutput.ReadToEndAsync()
        $stderr = $proc.StandardError.ReadToEndAsync()
        $data = $utf8.GetBytes(($a[4..($a.Length - 1)] -join "`n") + "`n")
        $inputStream = $proc.StandardInput.BaseStream
        $inputStream.Write($data, 0, $data.Length)
        $inputStream.Close()
        $proc.WaitForExit()
        $text = $stdout.Result
        if ($a[3] -eq 'yes') { $text += $stderr.Result }
        Write-Result $text
        exit $proc.ExitCode
    } finally { $proc.Dispose() }
]=])
end

local stampScript = [=[
    $item = Get-Item -LiteralPath $a[1] -Force
    if ($item.PSIsContainer -or $item.IsReadOnly -or $item.LinkType -or
        ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { exit 2 }
    $stamp = '{0}:{1}:{2}:{3}' -f $item.Length, $item.CreationTimeUtc.Ticks,
        $item.LastWriteTimeUtc.Ticks, [int]$item.Attributes
]=]

function M.sourceStamp(path, log)
    local status = run(log, { path }, stampScript .. [=[
    Write-Result $stamp
]=])
    if status == 0 then return LrFileUtils.readFile(log) end
end

function M.stageOriginal(original, staged, log)
    return run(log, { original, staged }, [=[
    [IO.File]::Copy($a[1], $a[2], $false)
]=])
end

function M.replaceOriginal(staged, original, stamp, log)
    return run(log, { original, staged, stamp }, stampScript .. [=[
    if ($stamp -cne $a[3]) { exit 3 }
    [IO.File]::Replace($a[2], $a[1], [NullString]::Value)
]=])
end

function M.imageSize(path, log)
    return run(log, { path }, [=[
    Add-Type -AssemblyName System.Drawing
    $image = [Drawing.Image]::FromFile($a[1])
    try { Write-Result ("pixelWidth: {0}`npixelHeight: {1}" -f $image.Width, $image.Height) }
    finally { $image.Dispose() }
]=])
end

function M.renderPreview(source, output, width, height, boxWidth, boxHeight, log)
    return run(log, { source, output, width, height, boxWidth, boxHeight }, [=[
    Add-Type -AssemblyName System.Drawing
    $image = [Drawing.Image]::FromFile($a[1])
    try {
        $bitmap = [Drawing.Bitmap]::new([int]$a[5], [int]$a[6])
        try {
            $graphics = [Drawing.Graphics]::FromImage($bitmap)
            try {
                $graphics.Clear([Drawing.Color]::FromArgb(36, 36, 36))
                $graphics.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $width = [int]$a[3]
                $height = [int]$a[4]
                $x = [int][Math]::Floor(($bitmap.Width - $width) / 2)
                $y = [int][Math]::Floor(($bitmap.Height - $height) / 2)
                $graphics.DrawImage($image, $x, $y, $width, $height)
            } finally { $graphics.Dispose() }
            $bitmap.Save($a[2], [Drawing.Imaging.ImageFormat]::Jpeg)
        } finally { $bitmap.Dispose() }
    } finally { $image.Dispose() }
]=])
end

return M
