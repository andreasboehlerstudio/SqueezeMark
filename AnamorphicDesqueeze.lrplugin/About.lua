local LrDialogs = import "LrDialogs"
local LrHttp = import "LrHttp"
local LrPathUtils = import "LrPathUtils"
local LrShell = import "LrShell"
local LrView = import "LrView"

local M = { title = "Über SqueezeMark" }

local function webButton(factory, title, url)
    return factory:push_button {
        title = title,
        action = function() LrHttp.openUrlInBrowser(url) end,
    }
end

function M.show()
    local f = LrView.osFactory()
    LrDialogs.presentModalDialog {
        title = M.title,
        contents = f:column {
            spacing = f:control_spacing(),
            f:static_text { title = "Andreas Böhler Studio", font = "<system/bold>" },
            f:static_text { title = "Anamorphotische RAW-Fotos in Lightroom Classic entzerren." },
            f:separator { fill_horizontal = 1 },
            f:row {
                spacing = f:control_spacing(),
                webButton(f, "Entwicklerprofil auf GitHub", "https://github.com/andreasboehlerstudio"),
                webButton(f, "Spenden über GitHub Sponsors", "https://github.com/sponsors/andreasboehlerstudio"),
            },
            f:row {
                spacing = f:control_spacing(),
                f:push_button {
                    title = "Anleitung öffnen",
                    action = function()
                        local path = LrPathUtils.child(_PLUGIN.path, "README.txt")
                        LrShell.openFilesInApp({ path }, "/System/Applications/TextEdit.app")
                    end,
                },
                webButton(f, "Objektivkatalog", "https://github.com/andreasboehlerstudio/SqueezeMark/blob/main/LENSES.md"),
                webButton(f, "ExifTool", "https://exiftool.org/"),
                webButton(f, "Adobe-Kameraliste", "https://helpx.adobe.com/camera-raw/desktop/dng-and-file-formats/camera-raw-plug-supported-cameras.html"),
            },
        },
        actionVerb = "Schließen",
        cancelVerb = "< exclude >",
    }
end

return M
