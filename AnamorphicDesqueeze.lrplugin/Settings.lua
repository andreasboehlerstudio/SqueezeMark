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
            LrDialogs.message("Keine RAW-Dateien ausgewählt", "Markiere eine DNG-Datei oder ein Kamera-RAW.", "info")
            return nil
        end

        props.factor = prefs.lastFactor or "1,5"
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
            { title = "Marke wählen", value = "none" },
            { title = "Eigene Presets", value = "custom" },
        }
        local seenBrands = {}
        for _, lens in ipairs(lenses) do
            if not seenBrands[lens.brand] then
                brandItems[#brandItems + 1] = { title = lens.brand, value = lens.brand }
                seenBrands[lens.brand] = true
            end
        end
        if seenBrands[prefs.lastLensBrand] or prefs.lastLensBrand == "custom" then
            props.brand = prefs.lastLensBrand
        end

        local function updatePresets()
            local items = { { title = "Manuell", value = "manual" } }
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
                            title = lens.model .. " · " .. lens.factor:gsub("%.", ",") .. "×",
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
            local path = factor and LrPathUtils.child(_PLUGIN.path, "Sketches/" .. factor .. "-" .. props.axis .. ".png")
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
            props.factor = preset.factor:gsub("%.", ",")
            props.axis = preset.axis or "horizontal"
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
        props:addObserver("axis", markManual)

        local contents = f:column {
            bind_to_object = props,
            spacing = f:control_spacing(),
            f:picture {
                value = LrPathUtils.child(_PLUGIN.path, "Brand/banner.jpg"),
                width = 620,
                height = 88,
                fill_horizontal = 1,
            },
            f:row {
                fill_horizontal = 1,
                spacing = f:control_spacing(),
                f:static_text { title = string.format("%d DNG · %d weitere Kamera-RAWs ausgewählt", dngCount, rawCount) },
                f:spacer { fill_horizontal = 1 },
                f:push_button { title = "ⓘ Info", action = About.show },
            },
            f:row {
                spacing = f:control_spacing(),
                f:static_text { title = "Objektiv" },
                f:popup_menu { value = LrView.bind("brand"), items = brandItems, width_in_chars = 20 },
                f:popup_menu { value = LrView.bind("preset"), items = LrView.bind("presetItems"), width_in_chars = 34 },
                f:push_button {
                    title = "Quelle",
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
                f:static_text { title = "Faktor" },
                f:edit_field { value = LrView.bind("factor"), width_in_chars = 8 },
                f:popup_menu {
                    value = LrView.bind("axis"),
                    items = {
                        { title = "Horizontal auf dem Sensor", value = "horizontal" },
                        { title = "Vertikal auf dem Sensor", value = "vertical" },
                    },
                },
                f:picture { value = LrView.bind("sketch"), width = 112, height = 48 },
            },
            f:row {
                spacing = f:control_spacing(),
                f:static_text { title = "Preset-Name" },
                f:edit_field { value = LrView.bind("presetName"), width_in_chars = 20 },
                f:push_button {
                    title = "Eigenes Preset speichern",
                    action = function()
                        local name = tostring(props.presetName or ""):match("^%s*(.-)%s*$")
                        local factor = normalize(props.factor)
                        if name == "" or #name > 80 or name:find("%c") or not factor then
                            LrDialogs.message("Preset konnte nicht gespeichert werden", "Gib einen Namen und einen gültigen Faktor ein.", "warning")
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
                    title = "Eigenes Preset löschen",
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
                    { title = "DNG direkt bearbeiten", value = "inPlace" },
                    { title = "DNG direkt bearbeiten und Backup behalten", value = "backup" },
                    { title = "Entzerrte DNG-Kopie erstellen und importieren", value = "copy" },
                },
            },
            f:row {
                spacing = f:control_spacing(),
                f:static_text { title = "Vorschaubild" },
                f:popup_menu { value = LrView.bind("photo"), items = photoItems, width_in_chars = 35 },
            },
            f:checkbox { title = "Lightroom-Vorschau ist noch unentzerrt", value = LrView.bind("unscaledPreview") },
            f:static_text { title = "ARW, CR3, NEF und andere Kamera-RAWs benötigen den Kopiermodus." },
        }
        while true do
            local action = LrDialogs.presentModalDialog {
                title = "SqueezeMark",
                contents = contents,
                save_frame = "SqueezeMark-Einstellungen",
                actionVerb = "Anwenden",
                otherVerb = "Vorher / Nachher",
            }
            if action ~= "ok" and action ~= "other" then return nil end
            local factor = normalize(props.factor)
            if not factor then
                LrDialogs.message("Ungültiger Squeeze-Faktor", "Gib eine Zahl zwischen 1 und 10 ein, zum Beispiel 1,5.", "warning")
            else
                local settings = {
                    factor = factor,
                    axis = props.axis,
                    target = DngMetadata.target(factor, props.axis),
                    mode = props.mode,
                    unscaledPreview = props.unscaledPreview,
                }
                if action == "ok" then
                    prefs.lastFactor = factor:gsub("%.", ",")
                    prefs.lastAxis = props.axis
                    prefs.lastLensBrand = props.brand
                    return settings
                end
                local ok, issue = LrTasks.pcall(function()
                    Preview.show(exifTool, selected[props.photo], settings)
                end)
                if not ok then LrDialogs.message("Vorschau konnte nicht geladen werden", tostring(issue), "warning") end
            end
        end
    end)
end

return M
