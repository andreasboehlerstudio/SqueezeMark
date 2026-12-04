local LrBinding = import "LrBinding"
local LrDialogs = import "LrDialogs"
local LrFileUtils = import "LrFileUtils"
local LrFunctionContext = import "LrFunctionContext"
local LrHttp = import "LrHttp"
local LrPathUtils = import "LrPathUtils"
local LrPrefs = import "LrPrefs"
local LrTasks = import "LrTasks"
local LrView = import "LrView"
local DngMetadata = require "DngMetadata"
local Preview = require "Preview"
local Locale = require "Locale"
local About = require "About"
local lenses = require "LensCatalog"

local M = {}
local function normalize(value)
    local entered = tostring(value):match("^%s*(.-)%s*$"):gsub(",", ".")
    local factor = entered:match("^%d+%.?%d*$") and tonumber(entered)
    if not factor or factor < 1 or factor > 10 then return nil end
    return (string.format("%.8f", factor):gsub(",", "."):gsub("0+$", ""):gsub("%.$", ""))
end

local function customPresets(prefs)
    local presets = {}
    for line in (prefs.customPresets or ""):gmatch("[^\n]+") do
        local name, factor, axis = line:match("^([^\t]+)\t([^\t]+)\t([^\t]+)$")
        if name and normalize(factor) and (axis == "horizontal" or axis == "vertical") then
            presets[name] = { factor = normalize(factor), axis = axis }
        end
    end
    return presets
end

local function persistPresets(prefs, presets)
    local rows = {}
    for name, preset in pairs(presets) do
        rows[#rows + 1] = table.concat({ name, preset.factor, preset.axis }, "\t")
    end
    table.sort(rows)
    prefs.customPresets = table.concat(rows, "\n")
end

function M.ask(exifTool, selected, active)
    return LrFunctionContext.callWithContext("SqueezeMark-Einstellungen", function(context)
        local prefs = LrPrefs.prefsForPlugin()
        local f = LrView.osFactory()
        local props = LrBinding.makePropertyTable(context)
        local custom = customPresets(prefs)
        local photoItems = {}
        local dngCount, rawCount = 0, 0
        for index, photo in ipairs(selected) do
            local format = photo:getRawMetadata("fileFormat")
            if not photo:getRawMetadata("isVirtualCopy") and (format == "RAW" or format == "DNG") then
                local path = photo:getRawMetadata("path")
                if path then photoItems[#photoItems + 1] = { title = LrPathUtils.leafName(path), value = index } end
                if path and photo == active then props.photo = index end
                if format == "DNG" then dngCount = dngCount + 1 else rawCount = rawCount + 1 end
            end
        end
        if not photoItems[1] then
            LrDialogs.message(LOC "$$$/SqueezeMark/Settings/NoRaws=No RAW files selected", LOC "$$$/SqueezeMark/Settings/SelectRaw=Select a DNG or a camera RAW file.", "info")
            return nil
        end

        props.factor = Locale.formatDecimal(normalize(prefs.lastFactor) or "1.5")
        props.axis = prefs.lastAxis == "vertical" and "vertical" or "horizontal"
        props.preset = "manual"
        props.brand = "none"
        props.hasSource = false
        props.lensDetails = ""
        props.mode = "inPlace"
        props.photo = props.photo or photoItems[1].value
        props.presetName = ""
        props.unscaledPreview = false

        local brandItems = {
            { title = LOC "$$$/SqueezeMark/Settings/Brand=Choose brand", value = "none" },
            { title = LOC "$$$/SqueezeMark/Settings/CustomPresets=Custom presets", value = "custom" },
        }
        local seenBrands = {}
        for _, lens in ipairs(lenses) do
            if not seenBrands[lens.brand] then
                brandItems[#brandItems + 1] = { title = lens.brandLabel, value = lens.brand }
                seenBrands[lens.brand] = true
            end
        end
        if seenBrands[prefs.lastLensBrand] or prefs.lastLensBrand == "custom" then
            props.brand = prefs.lastLensBrand
        end

        local function updatePresets()
            local items = { { title = LOC "$$$/SqueezeMark/Settings/Manual=Manual", value = "manual" } }
            if props.brand == "custom" then
                local names = {}
                for name in pairs(custom) do names[#names + 1] = name end
                table.sort(names)
                for _, name in ipairs(names) do
                    items[#items + 1] = { title = name, value = "user:" .. name }
                end
            else
                for index, lens in ipairs(lenses) do
                    if lens.brand == props.brand then
                        items[#items + 1] = {
                            title = lens.model .. " · " .. Locale.formatDecimal(lens.factor) .. "×",
                            value = index,
                        }
                    end
                end
            end
            props.presetItems = items
        end
        props:addObserver("brand", function()
            props.preset = "manual"
            updatePresets()
        end)
        updatePresets()

        local function refreshSketch()
            local factor = normalize(props.factor)
            local path = factor and LrPathUtils.child(LrPathUtils.child(_PLUGIN.path, "Sketches"), factor .. "-" .. props.axis .. ".png")
            props.sketch = path and LrFileUtils.exists(path) == "file" and path or nil
        end
        refreshSketch()

        local applyingPreset = false
        props:addObserver("preset", function(_, _, key)
            local lens = lenses[key]
            props.hasSource = lens ~= nil
            props.lensDetails = lens and lens.details or ""
            local preset = lens or (type(key) == "string" and custom[key:match("^user:(.+)$")])
            if not preset then return end
            applyingPreset = true
            props.factor = Locale.formatDecimal(preset.factor)
            if preset.axis then props.axis = preset.axis end
            applyingPreset = false
            refreshSketch()
        end)
        local function markManual()
            if not applyingPreset then
                props.preset = "manual"
                refreshSketch()
            end
        end
        props:addObserver("factor", markManual)
        props:addObserver("axis", function()
            if lenses[props.preset] then
                refreshSketch()
            else
                markManual()
            end
        end)

        local contents = f:column {
            bind_to_object = props,
            spacing = f:control_spacing(),
            f:picture {
                value = LrPathUtils.child(LrPathUtils.child(_PLUGIN.path, "Brand"), "banner.jpg"),
                width = 620,
                height = 88,
                fill_horizontal = 1,
            },
            f:row {
                fill_horizontal = 1,
                spacing = f:control_spacing(),
                f:static_text { title = string.format(LOC "$$$/SqueezeMark/Settings/Selection=Selected · %d DNG · %d other camera RAWs", dngCount, rawCount) },
                f:spacer { fill_horizontal = 1 },
                f:push_button { title = "ⓘ Info", action = About.show },
            },
            f:row {
                spacing = f:control_spacing(),
                f:static_text { title = LOC "$$$/SqueezeMark/Settings/Lens=Lens" },
                f:popup_menu { value = LrView.bind("brand"), items = brandItems, width_in_chars = 20 },
                f:popup_menu { value = LrView.bind("preset"), items = LrView.bind("presetItems"), width_in_chars = 34 },
                f:push_button {
                    title = LOC "$$$/SqueezeMark/Settings/Source=Source",
                    enabled = LrView.bind("hasSource"),
                    action = function()
                        local lens = lenses[props.preset]
                        if lens then LrHttp.openUrlInBrowser(lens.source) end
                    end,
                },
            },
            f:static_text { title = LrView.bind("lensDetails"), width_in_chars = 76 },
            f:row {
                spacing = f:control_spacing(),
                f:static_text { title = LOC "$$$/SqueezeMark/Settings/Factor=Factor" },
                f:edit_field { value = LrView.bind("factor"), width_in_chars = 8 },
                f:popup_menu {
                    value = LrView.bind("axis"),
                    items = {
                        { title = LOC "$$$/SqueezeMark/Settings/Horizontal=Horizontal on the sensor", value = "horizontal" },
                        { title = LOC "$$$/SqueezeMark/Settings/Vertical=Vertical on the sensor", value = "vertical" },
                    },
                },
                f:picture { value = LrView.bind("sketch"), width = 112, height = 48 },
            },
            f:row {
                spacing = f:control_spacing(),
                f:static_text { title = LOC "$$$/SqueezeMark/Settings/PresetName=Preset name" },
                f:edit_field { value = LrView.bind("presetName"), width_in_chars = 20 },
                f:push_button {
                    title = LOC "$$$/SqueezeMark/Settings/SavePreset=Save custom preset",
                    action = function()
                        local name = tostring(props.presetName or ""):match("^%s*(.-)%s*$")
                        local factor = normalize(props.factor)
                        if name == "" or #name > 80 or name:find("%c") or not factor then
                            LrDialogs.message(LOC "$$$/SqueezeMark/Settings/CannotSavePreset=Could not save preset", LOC "$$$/SqueezeMark/Settings/EnterPreset=Enter a name and a valid factor.", "warning")
                            return
                        end
                        custom[name] = { factor = factor, axis = props.axis }
                        persistPresets(prefs, custom)
                        props.brand = "custom"
                        updatePresets()
                        props.preset = "user:" .. name
                    end,
                },
                f:push_button {
                    title = LOC "$$$/SqueezeMark/Settings/DeletePreset=Delete custom preset",
                    action = function()
                        local name = tostring(props.preset):match("^user:(.+)$")
                        if not name or not custom[name] then return end
                        custom[name] = nil
                        props.preset = "manual"
                        persistPresets(prefs, custom)
                        updatePresets()
                    end,
                },
            },
            f:popup_menu {
                value = LrView.bind("mode"),
                items = {
                    { title = LOC "$$$/SqueezeMark/Settings/InPlace=Edit DNG in place", value = "inPlace" },
                    { title = LOC "$$$/SqueezeMark/Settings/Backup=Edit DNG in place and keep a backup", value = "backup" },
                    { title = LOC "$$$/SqueezeMark/Settings/Copy=Create and import a desqueezed DNG copy", value = "copy" },
                },
            },
            f:row {
                spacing = f:control_spacing(),
                f:static_text { title = LOC "$$$/SqueezeMark/Settings/PreviewImage=Preview image" },
                f:popup_menu { value = LrView.bind("photo"), items = photoItems, width_in_chars = 35 },
            },
            f:checkbox { title = LOC "$$$/SqueezeMark/Settings/PreviewUnscaled=Lightroom preview is still squeezed", value = LrView.bind("unscaledPreview") },
            f:static_text { title = LOC "$$$/SqueezeMark/Settings/RawNeedsCopy=ARW, CR3, NEF and other camera RAWs require copy mode." },
        }
        while true do
            local action = LrDialogs.presentModalDialog {
                title = "SqueezeMark",
                contents = contents,
                save_frame = "SqueezeMark-Einstellungen",
                actionVerb = LOC "$$$/SqueezeMark/Settings/Apply=Apply",
                otherVerb = LOC "$$$/SqueezeMark/Settings/Compare=Before / After",
            }
            if action ~= "ok" and action ~= "other" then return nil end
            local factor = normalize(props.factor)
            if not factor then
                LrDialogs.message(LOC "$$$/SqueezeMark/Settings/InvalidFactor=Invalid squeeze factor", LOC "$$$/SqueezeMark/Settings/EnterFactor=Enter a number between 1 and 10, such as 1.5.", "warning")
            else
                local settings = {
                    factor = factor,
                    axis = props.axis,
                    target = DngMetadata.target(factor, props.axis),
                    mode = props.mode,
                    unscaledPreview = props.unscaledPreview,
                }
                if action == "ok" then
                    prefs.lastFactor = factor
                    prefs.lastAxis = props.axis
                    prefs.lastLensBrand = props.brand
                    return settings
                end
                local ok, issue = LrTasks.pcall(function()
                    Preview.show(exifTool, selected[props.photo], settings)
                end)
                if not ok then LrDialogs.message(LOC "$$$/SqueezeMark/Settings/PreviewError=Could not load preview", tostring(issue), "warning") end
            end
        end
    end)
end

return M
