local LrDialogs = import "LrDialogs"
local LrExportSession = import "LrExportSession"
local LrFileUtils = import "LrFileUtils"
local LrFunctionContext = import "LrFunctionContext"
local LrPathUtils = import "LrPathUtils"
local LrTasks = import "LrTasks"
local LrUUID = import "LrUUID"
local LrView = import "LrView"
local DngMetadata = require "DngMetadata"
local Locale = require "Locale"

local M = {}
local boxWidth, boxHeight = 330, 210
local swapsAxes = {
    AB = false, BA = false, CD = false, DC = false,
    BC = true, CB = true, DA = true, AD = true,
}

local function renderedJpeg(photo, directory)
    local session = LrExportSession {
        photosToExport = { photo },
        exportSettings = {
            LR_format = "JPEG",
            LR_export_colorSpace = "sRGB",
            LR_jpeg_quality = 0.75,
            LR_size_doConstrain = true,
            LR_size_resizeType = "wh",
            LR_size_units = "pixels",
            LR_size_maxWidth = 640,
            LR_size_maxHeight = 640,
            LR_export_destinationType = "specificFolder",
            LR_export_destinationPathPrefix = directory,
            LR_export_useSubfolder = false,
            LR_reimportExportedPhoto = false,
            LR_useWatermark = false,
        },
    }
    for _, rendition in session:renditions() do
        local ok, path = rendition:waitForRender()
        if ok and LrFileUtils.exists(path) == "file" then return path end
        error(LOC "$$$/SqueezeMark/Preview/RenderError=Lightroom could not render a preview." .. " " .. tostring(path), 0)
    end
    error(LOC "$$$/SqueezeMark/Preview/EmptyPreview=Lightroom did not return a preview.", 0)
end

local function sips(arguments, log)
    local status = LrTasks.execute("/usr/bin/sips " .. arguments .. " >" .. DngMetadata.quote(log) .. " 2>&1")
    if status ~= 0 then error(LOC "$$$/SqueezeMark/Preview/CalculateError=Could not calculate the preview." .. " " .. DngMetadata.readText(log), 0) end
    return DngMetadata.readText(log)
end

function M.renderComparison(rawJpeg, before, after, multiplier, log)
    local quote = DngMetadata.quote
    local info = sips("-g pixelWidth -g pixelHeight " .. quote(rawJpeg), log)
    local width = tonumber(info:match("pixelWidth:%s*(%d+)"))
    local height = tonumber(info:match("pixelHeight:%s*(%d+)"))
    if not width or not height or width < 1 or height < 1 then
        error(LOC "$$$/SqueezeMark/Preview/DimensionsUnavailable=The preview dimensions are unavailable.", 0)
    end

    local ratio = width / height
    for _, layout in ipairs({ { before, ratio }, { after, ratio * multiplier } }) do
        local path, aspect = layout[1], layout[2]
        local w = math.max(1, math.min(boxWidth, math.floor(boxHeight * aspect + 0.5)))
        local h = math.max(1, math.min(boxHeight, math.floor(boxWidth / aspect + 0.5)))
        sips(string.format("-z %d %d %s --out %s", h, w, quote(rawJpeg), quote(path)), log)
        sips(string.format("-p %d %d --padColor 242424 %s", boxHeight, boxWidth, quote(path)), log)
    end
    return ratio, ratio * multiplier
end

function M.show(exifTool, photo, settings)
    LrFunctionContext.callWithContext("SqueezeMark-Vorschau", function(context)
        local directory = LrPathUtils.child(LrPathUtils.getStandardFilePath("temp"), "SqueezeMark-preview-" .. LrUUID.generateUUID())
        local made, message = LrFileUtils.createAllDirectories(directory)
        if not made then error(tostring(message), 0) end
        context:addCleanupHandler(function() LrFileUtils.delete(directory) end)

        local log = LrPathUtils.child(directory, "preview.log")
        local info = {}
        local original = photo:getRawMetadata("path")
        if photo:getRawMetadata("fileFormat") == "DNG" then
            info = DngMetadata.read(exifTool, original, log)
        end
        local develop = photo:getDevelopSettings()
        local turn = develop and swapsAxes[develop.orientation]
        if turn == nil then
            turn = info.orientation and info.orientation >= 5 and info.orientation <= 8
        end
        local base = settings.unscaledPreview and 1 or DngMetadata.ratio(info.scale)
        local correction = DngMetadata.ratio(settings.target) / base
        local multiplier = turn and 1 / correction or correction
        local before = LrPathUtils.child(directory, LrUUID.generateUUID() .. ".jpg")
        local after = LrPathUtils.child(directory, LrUUID.generateUUID() .. ".jpg")
        local current, proposed = M.renderComparison(renderedJpeg(photo, directory), before, after, multiplier, log)

        local f = LrView.osFactory()
        local function panel(label, path, ratio)
            return f:column {
                spacing = f:control_spacing(),
                f:static_text { title = label .. " · " .. Locale.formatDecimal(string.format("%.2f", ratio)) .. ":1" },
                f:picture { value = path, width = boxWidth, height = boxHeight },
            }
        end
        LrDialogs.presentModalDialog {
            title = "SqueezeMark – " .. LrPathUtils.leafName(original),
            contents = f:column {
                spacing = f:control_spacing(),
                f:row {
                    spacing = f:control_spacing(),
                    panel(LOC "$$$/SqueezeMark/Preview/Before=Before", before, current),
                    panel(LOC "$$$/SqueezeMark/Preview/After=After", after, proposed),
                },
                f:static_text { title = LOC "$$$/SqueezeMark/Preview/Explanation=Geometry preview based on the current Lightroom edits." },
            },
            actionVerb = LOC "$$$/SqueezeMark/Preview/Back=Back to Settings",
            cancelVerb = "< exclude >",
        }
    end)
end

return M
