local LrFileUtils = import "LrFileUtils"
local Platform = require "Platform"

local M = {}

local function rationalPair(value)
    if not value then return nil end
    local hn, hd, vn, vd = value:match("^(%d+)/(%d+) (%d+)/(%d+)$")
    if not hn or tonumber(hn) < 1 or tonumber(hd) < 1 or tonumber(vn) < 1 or tonumber(vd) < 1 or
        tonumber(hn) > 4294967295 or tonumber(hd) > 4294967295 or
        tonumber(vn) > 4294967295 or tonumber(vd) > 4294967295 then
        return nil
    end
    return tonumber(hn), tonumber(hd), tonumber(vn), tonumber(vd)
end

local function sameScale(first, second)
    if first == "absent" or second == "absent" then return first == second end
    local ah, ad, av, ae = rationalPair(first)
    local bh, bd, bv, be = rationalPair(second)
    return ah and bh and ah / ad == bh / bd and av / ae == bv / be
end

function M.ratio(scale)
    local h, d, v, e = rationalPair(scale)
    return h and (h / d) / (v / e) or 1
end

function M.target(factor, axis)
    local digits = factor:gsub("%.", "")
    local frac = factor:match("%.(%d+)$") or ""
    local numerator, denominator = tonumber(digits), 10 ^ #frac
    local a, b = numerator, denominator
    while b ~= 0 do a, b = b, a % b end
    local fraction = string.format("%d/%d", numerator / a, denominator / a)
    if axis == "vertical" then return "1/1 " .. fraction end
    return fraction .. " 1/1"
end

function M.read(exifTool, path, log)
    local status = Platform.exifTool(exifTool, {
        "-v2", "-n", "-s", "-FileType", "-EXIF:Orientation", "-DefaultScale",
        "-XMP-squeezemark:PreviousScale", "-XMP-squeezemark:AppliedScale", path,
    }, log, false)
    local text = Platform.readText(log)
    if status ~= 0 or text:match("\nFileType[ \t]*:[ \t]*([^\r\n]+)") ~= "DNG" then
        error(LOC "$$$/SqueezeMark/DngMetadata/ReadError=ExifTool could not reliably read the DNG.", 0)
    end
    local scale = "absent"
    for line in text:gmatch("[^\n]+") do
        if line:match("%) DefaultScale =") then
            local value = line:match("%((%d+/%d+ %d+/%d+)%)%s*$")
            if not rationalPair(value) or (scale ~= "absent" and not sameScale(scale, value)) then
                error(LOC "$$$/SqueezeMark/DngMetadata/InvalidScale=The DNG contains ambiguous or invalid scale values.", 0)
            end
            scale = value
        end
    end
    return {
        scale = scale,
        previous = text:match("\nPreviousScale[ \t]*:[ \t]*([^\r\n]+)"),
        applied = text:match("\nAppliedScale[ \t]*:[ \t]*([^\r\n]+)"),
        orientation = tonumber(text:match("\nOrientation%s*:%s*(%d+)")),
    }
end

function M.adjust(exifTool, source, output, log, target, undo)
    local old = M.read(exifTool, source, log)
    local previous, applied
    if undo then
        if not old.previous and not old.applied then return "noHistory" end
        if (old.previous ~= "absent" and not rationalPair(old.previous)) or
            not rationalPair(old.applied) then
            error(LOC "$$$/SqueezeMark/DngMetadata/IncompleteUndo=The saved undo data is incomplete.", 0)
        end
        if not sameScale(old.scale, old.applied) then
            error(LOC "$$$/SqueezeMark/DngMetadata/UndoConflict=The factor has since changed outside SqueezeMark. The file was skipped.", 0)
        end
        target = old.previous
    elseif sameScale(old.scale, target) then
        if source == output then return "unchanged" end
        previous, applied = old.previous, old.applied
    else
        previous, applied = old.scale, target
    end

    local scaleArg = target == "absent" and "" or target
    local args = {
        "-DefaultScale=" .. scaleArg,
        "-XMP-squeezemark:PreviousScale=" .. (previous or ""),
        "-XMP-squeezemark:AppliedScale=" .. (applied or ""),
    }
    if source == output then
        args[#args + 1] = "-overwrite_original_in_place"
    else
        args[#args + 1] = "-o"
        args[#args + 1] = output
    end
    args[#args + 1] = source
    local status = Platform.exifTool(exifTool, args, log, true)
    if status ~= 0 and (source == output or not LrFileUtils.exists(output)) and
        Platform.readText(log):find("Maker notes could not be parsed", 1, true) then
        table.insert(args, 1, "-m")
        status = Platform.exifTool(exifTool, args, log, true)
    end
    if status ~= 0 or LrFileUtils.exists(output) ~= "file" then
        error(LOC "$$$/SqueezeMark/DngMetadata/WriteError=ExifTool could not write the DNG." .. " " .. Platform.readText(log), 0)
    end

    local written = M.read(exifTool, output, log)
    if not sameScale(written.scale, target) or written.previous ~= previous or written.applied ~= applied then
        error(LOC "$$$/SqueezeMark/DngMetadata/VerifyError=SqueezeMark could not verify the new metadata.", 0)
    end
    return "processed"
end

return M
