local LrFileUtils = import "LrFileUtils"
local LrPathUtils = import "LrPathUtils"
local LrTasks = import "LrTasks"

local M = {}
local windows = WIN_ENV and require "Windows"

local function quote(value)
    return "'" .. value:gsub("'", "'\\''") .. "'"
end

function M.readText(path)
    local text
    if windows then
        local ok, contents = LrTasks.pcall(LrFileUtils.readFile, path)
        if ok then text = contents end
    else
        local file = io.open(path, "rb")
        if file then
            text = file:read("*a")
            file:close()
        end
    end
    return text and text:match("^%s*(.-)%s*$") or ""
end

function M.findExifTool(log)
    if windows then return windows.findExifTool(log) end
    for _, path in ipairs({
        "/usr/local/bin/exiftool",
        "/opt/homebrew/bin/exiftool",
        "/opt/local/bin/exiftool",
        "/usr/bin/exiftool",
    }) do
        if LrFileUtils.exists(path) == "file" and
            LrTasks.execute(quote(path) .. " -ver >/dev/null 2>&1") == 0 then
            return path
        end
    end
end

function M.exifTool(executable, arguments, log, includeErrors)
    if windows then return windows.exifTool(executable, arguments, log, includeErrors) end
    local config = LrPathUtils.child(_PLUGIN.path, "SqueezeMark.config")
    local command = { quote(executable), "-config", quote(config) }
    for _, argument in ipairs(arguments) do command[#command + 1] = quote(argument) end
    return LrTasks.execute(table.concat(command, " ") .. " >" .. quote(log) ..
        (includeErrors and " 2>&1" or " 2>/dev/null"))
end

function M.sourceStamp(path, log)
    if windows then return windows.sourceStamp(path, log) end
    local quoted = quote(path)
    local command = "/bin/test ! -L " .. quoted .. " && /bin/test -w " .. quoted ..
        " && /usr/bin/stat -f '%l:%d:%i:%z:%m:%c:%p' " .. quoted ..
        " >" .. quote(log) .. " 2>&1"
    if LrTasks.execute(command) ~= 0 then return nil end
    local stamp = M.readText(log)
    if stamp:match("^1:") then return stamp end
end

function M.stageOriginal(original, staged, log)
    if windows then return windows.stageOriginal(original, staged, log) end
    return LrTasks.execute("/bin/cp -p " .. quote(original) .. " " .. quote(staged) .. " >" .. quote(log) .. " 2>&1")
end

function M.replaceOriginal(staged, original, stamp, log)
    if windows then return windows.replaceOriginal(staged, original, stamp, log) end
    -- Stage on the original volume so the replacement is a single rename.
    local rename = "rename($ARGV[0], $ARGV[1]) or die qq(rename: $!);"
    return LrTasks.execute("/usr/bin/perl -e " .. quote(rename) ..
        " -- " .. quote(staged) .. " " .. quote(original) .. " >" .. quote(log) .. " 2>&1")
end

function M.imageSize(path, log)
    if windows then return windows.imageSize(path, log) end
    return LrTasks.execute("/usr/bin/sips -g pixelWidth -g pixelHeight " .. quote(path) .. " >" .. quote(log) .. " 2>&1")
end

function M.renderPreview(source, output, width, height, boxWidth, boxHeight, log)
    if windows then return windows.renderPreview(source, output, width, height, boxWidth, boxHeight, log) end
    local redirect = " >" .. quote(log) .. " 2>&1"
    local status = LrTasks.execute(string.format("/usr/bin/sips -z %d %d %s --out %s", height, width,
        quote(source), quote(output)) .. redirect)
    if status ~= 0 then return status end
    return LrTasks.execute(string.format("/usr/bin/sips -p %d %d --padColor 242424 %s", boxHeight, boxWidth,
        quote(output)) .. redirect)
end

return M
