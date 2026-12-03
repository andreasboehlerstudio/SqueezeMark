-- Run from the repository root with Lua 5.1 or later.
local lenses = dofile("AnamorphicDesqueeze.lrplugin/LensCatalog.lua")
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
file:write("# Anamorphotische Objektive und Vorsätze\n\n")
file:write(string.format("SqueezeMark enthält %d belegte Presets in %d Auswahlgruppen. Stand der Recherche ist der 3. Dezember 2026.\n\n", #lenses, groupCount))
file:write([[
Die Recherche umfasst für RAW-Fotos relevante Cine- und Foto-Objektive,
ausgewählte historische Aufnahmeoptiken und Smartphone-Vorsätze. Die Tabelle
bündelt Brennweiten, Anschlüsse und Flare-Varianten, wenn der veröffentlichte
Squeeze-Faktor gleich ist. Sie erhebt keinen Anspruch auf eine weltweite
Vollerfassung aller Sonderanfertigungen und Rehousings. Für nicht gelistete
Optiken kannst du den Faktor manuell einstellen und als eigenes Preset speichern.

Die Werte sind nominelle Bildfaktoren aus Produktdaten, Herstellerunterlagen
oder der technischen ARRI-Referenz für historische Optiken. Die tatsächlich
passende Korrektur kann bei einzelnen Objektiven mit der Fokusdistanz variieren.
Vergleiche bei Bedarf runde Motive in der Vorher/Nachher-Ansicht.
Die Korrekturachse bezieht sich auf den Sensor und bleibt manuell wählbar.

Bei einem Frontvorsatz gilt der eingetragene Faktor für ein sphärisches
Grundobjektiv, sofern der Eintrag keine konkrete Kombination nennt. Bei
gestapelten Anamorphoten müssen die Faktoren entlang derselben Achse kombiniert
werden. Bei Smartphone-Aufsätzen kann die Aufnahme-App die Korrektur bereits
angewendet haben. Ein 1,0×-Preset bewirkt keine geometrische Streckung.

| Marke oder Gruppe | Modell / Serie | Squeeze | Typ | Details und Beleg |
| --- | --- | ---: | --- | --- |
]])
for _, lens in ipairs(lenses) do
    local factor = lens.factor == "1" and "1,0" or lens.factor:gsub("%.", ",")
    file:write(string.format("| %s | %s | %s× | %s | %s · [Quelle](%s) |\n",
        lens.brand, lens.model, factor, lens.type, lens.details, lens.source))
end
file:close()
