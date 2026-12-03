local LrApplication = import "LrApplication"
local LrDialogs = import "LrDialogs"
local LrExportSession = import "LrExportSession"
local LrFileUtils = import "LrFileUtils"
local LrFunctionContext = import "LrFunctionContext"
local LrPathUtils = import "LrPathUtils"
local LrProgressScope = import "LrProgressScope"
local LrTasks = import "LrTasks"
local LrUUID = import "LrUUID"
local LrView = import "LrView"

local DngMetadata = require "DngMetadata"
local Settings = require "Settings"
local shellQuote = DngMetadata.quote
local readText = DngMetadata.readText

local M = {}
local running = false
local palette = nil

local function findExifTool()
    for _, path in ipairs({
        "/usr/local/bin/exiftool",
        "/opt/homebrew/bin/exiftool",
        "/opt/local/bin/exiftool",
        "/usr/bin/exiftool",
    }) do
        if LrFileUtils.exists(path) == "file" and
            LrTasks.execute(shellQuote(path) .. " -ver >/dev/null 2>&1") == 0 then
            return path
        end
    end
end

local function exportDng(photo, directory)
    local session = LrExportSession {
        photosToExport = { photo },
        exportSettings = {
            LR_format = "DNG",
            LR_DNG_conversionMethod = "preserveRAW",
            LR_DNG_previewSize = "none",
            LR_DNG_embedRAW = false,
            LR_DNG_useLossyCompression = false,
            LR_export_destinationType = "specificFolder",
            LR_export_destinationPathPrefix = directory,
            LR_export_useSubfolder = false,
            LR_reimportExportedPhoto = false,
            LR_size_doConstrain = false,
            LR_collisionHandling = "rename",
        },
    }
    for _, rendition in session:renditions() do
        local success, path = rendition:waitForRender()
        if success and LrFileUtils.exists(path) == "file" and (LrPathUtils.extension(path) or ""):lower() == "dng" then
            return path
        end
        error("Der DNG-Export ist fehlgeschlagen: " .. tostring(path), 0)
    end
    error("Lightroom hat kein DNG für dieses Bild erzeugt.", 0)
end

local function availablePath(catalog, original, label)
    local directory = LrPathUtils.parent(original)
    local filename = LrPathUtils.removeExtension(LrPathUtils.leafName(original))
    local stem = filename .. label
    local path = LrPathUtils.child(directory, stem .. ".dng")
    local suffix = 2
    while LrFileUtils.exists(path) or catalog:findPhotoByPath(path) do
        path = LrPathUtils.child(directory, stem .. "-" .. suffix .. ".dng")
        suffix = suffix + 1
    end
    return path
end

local function sourceStamp(path, log)
    local quoted = shellQuote(path)
    local command = "/bin/test ! -L " .. quoted .. " && /bin/test -w " .. quoted ..
        " && /usr/bin/stat -f '%l:%d:%i:%z:%m:%c:%p' " .. quoted ..
        " >" .. shellQuote(log) .. " 2>&1"
    if LrTasks.execute(command) ~= 0 then return nil end
    local stamp = readText(log)
    if not stamp:match("^1:") then return nil end
    return stamp
end

local function editOriginal(catalog, original, staged, log, exifTool, settings)
    local stamp = sourceStamp(original, log)
    if not stamp then
        error("Die DNG-Datei ist schreibgeschützt oder verknüpft. Wähle bei Bedarf den Kopiermodus.", 0)
    end

    local originalArg = shellQuote(original)
    local stagedArg = shellQuote(staged)
    if LrTasks.execute("/bin/cp -p " .. originalArg .. " " .. stagedArg .. " >" .. shellQuote(log) .. " 2>&1") ~= 0 then
        error("Das DNG konnte nicht für die Bearbeitung vorbereitet werden. " .. readText(log), 0)
    end
    local outcome = DngMetadata.adjust(exifTool, staged, staged, log, settings.target, settings.mode == "undo")
    if outcome ~= "processed" then return outcome end

    if stamp ~= sourceStamp(original, log) then
        error("Die Originaldatei wurde während des Vorgangs geändert. Starte die Aktion erneut.", 0)
    end
    if settings.mode == "backup" then
        local backup = availablePath(catalog, original, "-Vor-Desqueeze")
        local copied, issue = LrFileUtils.copy(original, backup)
        if not copied then error("Das Backup konnte nicht gespeichert werden. " .. tostring(issue), 0) end
    end
    if stamp ~= sourceStamp(original, log) then
        error("Die Originaldatei wurde während des Vorgangs geändert. Starte die Aktion erneut.", 0)
    end

    -- The temporary file is on the same volume. rename replaces the file
    -- atomically and leaves the Lightroom catalog path in place.
    local rename = "rename($ARGV[0], $ARGV[1]) or die qq(rename: $!);"
    local status = LrTasks.execute("/usr/bin/perl -e " .. shellQuote(rename) ..
        " -- " .. stagedArg .. " " .. originalArg .. " >" .. shellQuote(log) .. " 2>&1")
    if status ~= 0 then
        error("Die Originaldatei konnte nicht aktualisiert werden. " .. readText(log), 0)
    end
    return outcome
end

local function processPhoto(catalog, photo, original, format, exifTool, settings)
    return LrFunctionContext.callWithContext("DNG-Kopie", function(context)
        local parent = settings.mode == "copy" and LrPathUtils.getStandardFilePath("temp") or LrPathUtils.parent(original)
        local work = LrPathUtils.child(parent, ".LrDesqueeze-" .. LrUUID.generateUUID())
        local made, message = LrFileUtils.createAllDirectories(work)
        if not made then error("Temporärer Ordner konnte nicht erstellt werden. " .. tostring(message), 0) end
        context:addCleanupHandler(function() LrFileUtils.delete(work) end)

        local staged = LrPathUtils.child(work, LrUUID.generateUUID() .. ".dng")
        local log = LrPathUtils.child(work, "exiftool.log")
        if settings.mode ~= "copy" then
            return editOriginal(catalog, original, staged, log, exifTool, settings)
        end

        local source = format == "DNG" and original or exportDng(photo, work)
        DngMetadata.adjust(exifTool, source, staged, log, settings.target, false)

        local axisSuffix = settings.axis == "vertical" and "-vertikal" or ""
        local path = availablePath(catalog, original, "-Desqueeze-" .. settings.factor .. "x" .. axisSuffix)
        local moved, moveError = LrFileUtils.move(staged, path)
        if not moved then error("Die DNG-Kopie konnte nicht gespeichert werden. " .. tostring(moveError), 0) end

        local ok, issue = LrTasks.pcall(function()
            local added
            local result = catalog:withWriteAccessDo("Entzerrtes DNG importieren", function()
                added = catalog:addPhoto(path)
            end, { timeout = 20 })
            if result ~= "executed" or not added then error("Lightroom hat die Kopie nicht importiert.", 0) end
        end)
        if not ok then
            error("Die Kopie wurde gespeichert, aber der Import schlug fehl.\n" .. path .. "\n" .. tostring(issue), 0)
        end
        return "processed"
    end)
end

local function runSelection(context, undo)
    local catalog = LrApplication.activeCatalog()
    local active = catalog:getTargetPhoto()
    if not active then
        LrDialogs.message("Keine Fotos ausgewählt", "Markiere die gewünschten RAWs in der Bibliothek.", "info")
        return
    end
    local selected = catalog:getTargetPhotos()
    if not MAC_ENV then
        LrDialogs.message("macOS erforderlich", "Diese Ausgabe des Plug-ins verwendet ExifTool für macOS.", "warning")
        return
    end
    local exifTool = findExifTool()
    if not exifTool then
        LrDialogs.message("ExifTool fehlt", "Installiere ExifTool, zum Beispiel mit brew install exiftool.", "warning")
        return
    end
    local settings
    if undo then
        local confirm = LrDialogs.confirm(
            "Vorherigen DNG-Faktor wiederherstellen?",
            "SqueezeMark stellt den gespeicherten Faktor der ausgewählten DNGs wieder her.",
            "Wiederherstellen", "Abbrechen")
        if confirm ~= "ok" then return end
        settings = { mode = "undo" }
    else
        settings = Settings.ask(exifTool, selected, active)
        if not settings then return end
    end

    local mode = settings.mode
    local title = undo and "SqueezeMark – Rückgängig" or "SqueezeMark – RAWs entzerren"
    local progress = LrProgressScope { title = title, functionContext = context }
    progress:setCancelable(true)
    local processed, skipped, needsDng = 0, 0, 0
    local noHistory, unchanged = 0, 0
    local errors = {}
    local canceled = false

    for index, photo in ipairs(selected) do
        if progress:isCanceled() then
            canceled = true
            break
        end
        local original = photo:getRawMetadata("path")
        local format = photo:getRawMetadata("fileFormat")
        if photo:getRawMetadata("isVirtualCopy") or (format ~= "RAW" and format ~= "DNG") then
            skipped = skipped + 1
        elseif format ~= "DNG" and mode ~= "copy" then
            needsDng = needsDng + 1
        else
            local name = original and LrPathUtils.leafName(original) or "Datei ohne Pfad"
            progress:setCaption(name)
            local ok, outcome = LrTasks.pcall(function()
                if not original or LrFileUtils.exists(original) ~= "file" then
                    error("Die Originaldatei ist nicht erreichbar.", 0)
                end
                return processPhoto(catalog, photo, original, format, exifTool, settings)
            end)
            if not ok then
                errors[#errors + 1] = name .. " — " .. tostring(outcome)
            elseif outcome == "noHistory" then
                noHistory = noHistory + 1
            elseif outcome == "unchanged" then
                unchanged = unchanged + 1
            else
                processed = processed + 1
            end
        end
        progress:setPortionComplete(index, #selected)
    end
    progress:done()

    local action = mode == "copy" and "importiert" or (undo and "wiederhergestellt" or "aktualisiert")
    local notProcessed = skipped + needsDng + noHistory + unchanged
    local summary = string.format("%d DNG %s · %d übersprungen · %d fehlgeschlagen", processed, action, notProcessed, #errors)
    if needsDng > 0 then
        summary = summary .. (undo and "\nRückgängig ist für DNG-Dateien verfügbar." or
            string.format("\n%d Kamera-RAWs benötigen den Kopiermodus.", needsDng))
    end
    if noHistory > 0 then summary = summary .. string.format("\n%d DNG ohne gespeicherten Rückgängig-Schritt.", noHistory) end
    if unchanged > 0 then summary = summary .. string.format("\n%d DNG bereits mit diesem Faktor.", unchanged) end
    if mode ~= "copy" and processed > 0 then
        summary = summary .. "\nFür die aktualisierte Anzeige: Bibliothek → Metadaten → Metadaten aus Datei lesen."
    end
    if canceled then summary = "Verarbeitung abgebrochen.\n" .. summary end
    if skipped > 0 then summary = summary .. "\nÜbersprungen wurden virtuelle Kopien und Dateien außerhalb der RAW-/DNG-Formate." end
    if #errors > 0 then
        LrDialogs.message(title, summary .. "\n\n" .. table.concat(errors, "\n\n"), "warning")
    else
        LrDialogs.message(title, summary, "info")
    end
end

function M.run(undo)
    if running then return end
    running = true
    LrFunctionContext.postAsyncTaskWithContext("SqueezeMark", function(context)
        context:addCleanupHandler(function() running = false end)
        LrDialogs.attachErrorDialogToFunctionContext(context)
        runSelection(context, undo)
    end)
end

function M.openPalette()
    if palette then
        if palette.toFront then palette.toFront() end
        return
    end
    palette = {}
    LrFunctionContext.postAsyncTaskWithContext("SqueezeMark-Palette", function(context)
        context:addCleanupHandler(function() palette = nil end)
        LrDialogs.attachErrorDialogToFunctionContext(context)
        local f = LrView.osFactory()
        LrDialogs.presentFloatingDialog(_PLUGIN, {
            title = "SqueezeMark",
            blockTask = true,
            save_frame = "SqueezeMark-Palette",
            onShow = function(window) palette = window end,
            contents = f:column {
                spacing = f:control_spacing(),
                f:push_button { title = "Auswahl entzerren …", action = function() M.run(false) end },
                f:push_button { title = "Faktor der Auswahl wiederherstellen …", action = function() M.run(true) end },
            },
        })
    end)
end

return M
