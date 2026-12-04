local LrDialogs = import "LrDialogs"
local LrHttp = import "LrHttp"
local LrPathUtils = import "LrPathUtils"
local LrShell = import "LrShell"
local LrView = import "LrView"

local M = { title = LOC "$$$/SqueezeMark/About/Title=About SqueezeMark" }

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
            f:static_text { title = LOC "$$$/SqueezeMark/About/Subtitle=Desqueeze anamorphic RAW photos in Lightroom Classic." },
            f:separator { fill_horizontal = 1 },
            f:row {
                spacing = f:control_spacing(),
                webButton(f, LOC "$$$/SqueezeMark/About/Developer=Developer on GitHub", "https://github.com/andreasboehlerstudio"),
                webButton(f, LOC "$$$/SqueezeMark/About/Donate=Donate with GitHub Sponsors", "https://github.com/sponsors/andreasboehlerstudio"),
            },
            f:row {
                spacing = f:control_spacing(),
                f:push_button {
                    title = LOC "$$$/SqueezeMark/About/Manual=Open Guide",
                    action = function()
                        local path = LrPathUtils.child(_PLUGIN.path, LOC "$$$/SqueezeMark/About/GuideFile=README.txt")
                        local editor = WIN_ENV and LrPathUtils.child(os.getenv("SystemRoot") or "C:\\Windows", "notepad.exe") or
                            "/System/Applications/TextEdit.app"
                        LrShell.openFilesInApp({ path }, editor)
                    end,
                },
                webButton(f, LOC "$$$/SqueezeMark/About/Catalog=Lens Catalog", "https://github.com/andreasboehlerstudio/SqueezeMark/blob/main/LENSES.md"),
                webButton(f, "ExifTool", "https://exiftool.org/"),
                webButton(f, LOC "$$$/SqueezeMark/About/CameraList=Adobe Camera List", "https://helpx.adobe.com/camera-raw/desktop/dng-and-file-formats/camera-raw-plug-supported-cameras.html"),
            },
        },
        actionVerb = LOC "$$$/SqueezeMark/About/Close=Close",
        cancelVerb = "< exclude >",
    }
end

return M
