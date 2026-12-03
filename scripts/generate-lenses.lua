-- Run from the repository root with Lua 5.1 or later.
-- Use the English defaults that Lightroom displays outside the German locale.
local environment = setmetatable({
    LOC = function(zstring) return assert(zstring:match("^%$%$%$/[^=]+=(.*)$")) end,
}, { __index = _G })
local path = "AnamorphicDesqueeze.lrplugin/LensCatalog.lua"
local loadCatalog
if setfenv then
    loadCatalog = setfenv(assert(loadfile(path)), environment)
else
    loadCatalog = assert(loadfile(path, "t", environment))
end
local lenses = loadCatalog()
local seen, brands = {}, {}
for _, lens in ipairs(lenses) do
    local id = lens.brand .. "/" .. lens.model
    assert(not seen[id], "Duplicate preset " .. id)
    assert(lens.source:match("^https://"), "Missing HTTPS source for " .. id)
    local factor = tonumber(lens.factor)
    assert(factor and factor >= 1 and factor <= 10, "Invalid squeeze factor for " .. id)
    assert(lens.details ~= "", "Missing details for " .. id)
    for _, axis in ipairs({ "horizontal", "vertical" }) do
        local sketch = assert(io.open("AnamorphicDesqueeze.lrplugin/Sketches/" .. lens.factor .. "-" .. axis .. ".png", "rb"))
        sketch:close()
    end
    seen[id], brands[lens.brand] = true, true
end
local groupCount = 0
for _ in pairs(brands) do groupCount = groupCount + 1 end

local file = assert(io.open(arg[1] or "LENSES.md", "wb"))
file:write("# Anamorphic lenses and adapters\n\n")
file:write(string.format("SqueezeMark includes %d sourced presets in %d selection groups. Research current as of December 3, 2026.\n\n", #lenses, groupCount))
file:write([[
The catalog covers cinema and still photography lenses, selected vintage
taking lenses and phone adapters. It groups focal lengths, mounts and flare
variants that share a published squeeze factor. Coverage of custom builds and
rehousings varies. For unlisted optics, enter the factor manually and save it
as a custom preset.

The values are nominal image squeeze factors from product data, manufacturer
documentation or ARRI's technical reference for historic lenses. For some
lenses, the ideal correction varies with the focus distance. You can use the
Before / After preview to compare round objects. The correction axis refers
to the camera sensor and can be set manually.

A front adapter's factor assumes a spherical taking lens unless the entry
specifies a particular combination. Multiply the factors when stacking
anamorphic optics along the same axis. Some phone camera apps apply the
correction during capture. A 1.0× preset leaves the geometry as captured.

| Brand or group | Model or series | Squeeze | Type | Details and reference |
| --- | --- | ---: | --- | --- |
]])
for _, lens in ipairs(lenses) do
    local factor = lens.factor == "1" and "1.0" or lens.factor
    file:write(string.format("| %s | %s | %s× | %s | %s · [Source](%s) |\n",
        lens.brandLabel, lens.model, factor, lens.type, lens.details, lens.source))
end
file:close()
