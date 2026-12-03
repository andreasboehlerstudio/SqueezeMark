-- Each preset stores the nominal image squeeze, independent of bokeh shape.
-- Group focal lengths, mounts and coatings that share the same factor.
local presets = {}
local arriReference = "https://www.arri.com/resource/blob/41434/2f8d035d9729399dcced26f4cb24ac50/download-alexa-lf-anamorphic-whitepaper-data.pdf#page=16"
local arriReferenceContinuation = arriReference:gsub("#page=16", "#page=17")
local blazar = "https://store.blazarlens.com/collections/all-products"
local hawkTwo = "https://www.vantagefilm.com/en/downloads/optics/2x-hawk-anamorphic-lenses"
local hawkOne = "https://www.vantagefilm.com/en/downloads/optics/1.3x-hawk-anamorphic-lenses"
local siruiGuide = "https://store.sirui.com/blogs/guides/1-33x-vs-1-6x-vs-1-8x-anamorphic-lens-squeeze-factor"
local siruiSpecs = "https://store.sirui.com/pages/lens-spec-table"
local siruiTable = "https://store.sirui.com/blogs/guides/how-to-desqueeze-anamorphic-footage"

local function add(brand, entries)
    for _, entry in ipairs(entries) do
        presets[#presets + 1] = {
            brand = brand,
            model = entry[1],
            factor = entry[2],
            details = entry[3],
            source = entry[4],
            type = entry[5] or "Objektiv",
        }
    end
end

add("Angénieux", {
    { "Optimo Anamorphic 30–72 / 56–152 / 44–440", "2", "Optimo A2S · Super 35 · Zooms",
        "https://www.angenieux.com/wp-content/uploads/2016/06/20160329-PRESS-RELEASE-ANGENIEUX-NEW-LENS-AT-NAB-2016.pdf#page=1" },
    { "Optimo Anamorphic 42–420 A2S", "2", "Super 35 · Zoom",
        "https://www.angenieux.com/wp-content/uploads/2019/10/42-420-A2S-Product-Sheet.pdf#page=1" },
})
add("ARRI / ZEISS", {
    { "ARRISCOPE", "2", "Historische 35-mm-Objektivreihe", arriReference },
    { "Anamorphic Ultra Wide Zoom", "2", "19–36 mm · T4,2",
        "https://www.arri.com/resource/blob/31070/f971a9c71bc3af8ace542e0f6fee77a2/anamorphic-ultra-wide-zoom-product-leaflet-2016-data.pdf#page=1" },
    { "Master Anamorphic", "2", "28–180 mm · auch mit Flare Sets",
        arriReference },
    { "Horizon Anamorphic", "2", "Vollformat · angekündigter Bereich 35–200 mm",
        "https://www.zeiss.com/photonics-and-optics/en/home/content/newsroom/news-overview/2026/horizon-anamorphic.html" },
})
add("ARRI Rental", {
    { "ALFA", "2", "Large Format · Verleihreihe", "https://www.arrirental.com/en/lenses/anamorphic-lenses/alfa" },
})
add("Atlas Lens Co.", {
    { "Mercury", "1.5", "Vollformat · beide Brennweitengruppen",
        "https://atlaslensco.com/products/mercury-series-anamorphic-lenses" },
    { "Orion", "2", "Super 35 · 18–200 mm", "https://atlaslensco.com/products/orion-series-anamorphic-lenses" },
    { "Orion Silver Edition", "2", "Super 35 · 18–200 mm",
        "https://atlaslensco.com/products/orion-silver-edition-anamorphic-lenses" },
    { "Sirius", "1", "Anamorphotischer Look bei 1,0× · keine geometrische Streckung", "https://atlaslensco.com/" },
})
add("Bausch & Lomb", {
    { "CinemaScope", "2", "Klassische 35-mm-Aufnahmeoptik", arriReference },
})
add("Beastgrip", {
    { "Pro Series Anamorphic MK2 1,33×", "1.33", "Smartphone-Vorsatz", "https://beastgrip.com/collections/anamorphic-lenses", "Smartphone" },
    { "Pro Series Anamorphic MK2 1,55×", "1.55", "Smartphone-Vorsatz", "https://beastgrip.com/collections/anamorphic-lenses", "Smartphone" },
})
add("BLAZAR", {
    { "Apex AF", "1.33", "Autofokus-Serie", "https://blazarlens.com/apex/" },
    { "Beetle", "1.33", "32, 45 und 65 mm", blazar },
    { "Cato", "2", "40, 55, 85 und 125 mm", "https://store.blazarlens.com/collections/cato-2x-anamorphic" },
    { "Mantis", "1.33", "25, 35, 50, 75, 100 und 135 mm", "https://store.blazarlens.com/collections/mantis-1-33x" },
    { "Remus", "1.5", "Ursprüngliche Remus-Reihe", "https://blazarlens.com/remus/" },
    { "Remus II / Remus-M", "1.5", "Mechanische Varianten mit gleichem Squeeze",
        "https://store.blazarlens.com/collections/remus-1-5x-anamorphic" },
    { "Sentinel Zoom", "1.33", "35–60 mm · T2,2–2,8",
        "https://store.blazarlens.com/collections/sentinel-1-33x-anamorphic-zoom" },
    { "Talon AF", "1.5", "35, 50 und 75 mm", blazar },
    { "Viper", "1.5", "35, 50 und 75 mm", blazar },
    { "Nero Frontvorsatz", "1.5", "Faktor bei sphärischem Grundobjektiv",
        "https://store.blazarlens.com/products/nero-1-5x-anamorphic-adapter", "Adapter" },
})
add("Caldwell Optics", {
    { "Chameleon", "1.79", "Super 35 und Vollformat · Herstellerwert 1,79×",
        "https://www.caldwelloptics.com/" },
    { "Chameleon XLC", "1.79", "XLC-Reihe · einschließlich 56 mm",
        "https://www.caldwelloptics.com/product/56mm-chameleon-xlc" },
})
add("Cooke", {
    { "AP3", "1.5", "35, 50 und 85 mm · spiegelloses Vollformat", "https://cookeoptics.com/lens/ap3/" },
    { "Anamorphic/i FF", "1.8", "32–180 mm · auch Macro und Special Flair",
        "https://cookeoptics.com/lens/anamorphic-i-ff/" },
    { "Anamorphic/i S35", "2", "Super 35 · Festbrennweiten",
        "https://cookeoptics.com/lens/anamorphic-i-s35/" },
    { "Anamorphic/i Zoom", "2", "35–140 mm · T3,1",
        "https://www.cookeoptics.com/wp-content/uploads/2021/11/Cooke-Lens-Specs-Brochure.pdf#page=6" },
})
add("DZOFILM", {
    { "Arcana", "1.5", "Vollformat · die 2×-Bokeh-Angabe beschreibt die Blendenform",
        "https://dzofilm.com/en/lens/anamorphic/arcana-1.5x" },
    { "Pavo", "2", "28, 32, 40, 55, 65 Macro, 75, 100, 135 und 180 mm",
        "https://dzofilm.com/en/lens/anamorphic/pavo" },
})
add("Freewell", {
    { "Smartphone Anamorphic 1,33×", "1.33", "Smartphone-Vorsatz · Variante 1,33×",
        "https://freewellgear.com/products/best-anamorphic-lens-1-33", "Smartphone" },
    { "Smartphone Anamorphic 1,55×", "1.55", "Smartphone-Vorsatz · Variante 1,55×",
        "https://freewellgear.com/products/best-anamorphic-lens-1-33", "Smartphone" },
})
add("Glaswerk", {
    { "ONE / ONE+", "2", "VistaVision · Festbrennweiten",
        "https://glaswerk-optics.de/2019/05/31/press-release-glaswerk-one/" },
})
add("Great Joy", {
    { "Full Frame", "1.33", "Ursprüngliche Great-Joy-Reihe ohne Zusatzvorsatz",
        "https://store.blazarlens.com/pages/about" },
    { "T2,9 Anamorphic", "1.8", "35, 50 und 85 mm",
        "https://greatjoylens.com/1-8x-anamorphic-dual-lens-3-lens-bundle/" },
    { "Full Frame + 1,35×-Vorsatz", "1.8", "Nominal ungefähr 1,8× für die Herstellerkombination",
        "https://store.blazarlens.com/pages/about", "Kombination" },
})
add("ISCO / Schneider-Kreuznach", {
    { "ISCORAMA 54 CU / ISCO4all A+", "1.5", "Der ISCORAMA-Frontvorsatz liefert den Squeeze",
        "https://schneiderkreuznach.com/application/files/8616/8570/0180/Factsheet_ISCO4all_A__Schneider-Kreuznach.pdf#page=3", "Adapter" },
})
add("JDC", {
    { "Cooke Xtal / Crystal Express", "2", "Historische 35-mm-Objektivreihe", arriReference },
    { "Cinevision", "2", "Historische 35-mm-Objektivreihe", arriReference },
})
add("Kowa", {
    { "Cine Prominar / MirrorScope", "2", "Historische Aufnahmeoptik · einschließlich gängiger Rehousings", arriReference },
})
add("Laowa", {
    { "Nanomorph S35", "1.5", "27, 35, 50, 65 und 80 mm · PL/EF und Mirrorless",
        "https://laowacine.com/product/laowa-1-5x-nanomorph-27mm-t2-8-35mm-t2-4-50mm-t2-4-pl-ef/" },
    { "Nanomorph 20 mm MFT", "1.5", "20 mm · T2,2 · MFT / PL",
        "https://laowacine.com/product/nanomorph-20mm-t2-2-mft/" },
    { "Nanomorph 60 mm Macro", "1.5", "Super 35 · T2,9 · Makro bis 1:2",
        "https://laowacine.com/product/nanomorph-1-5x-anamorphic-60mm-t2-9-0-5x-macro/" },
    { "Nanomorph LF", "1.5", "32, 42, 55 und 85 mm · Large Format",
        "https://laowacine.com/product/nanomorph-lf-1-5x-anamorphic-series/" },
    { "Nanomorph Zoom", "1.5", "28–55 und 50–100 mm · Super 35",
        "https://laowacine.com/product/laowa-nanomorph-1-5x-anamorphic-zoom-series/" },
    { "Nanomorph + Frontvorsatz", "2", "Herstellerkombination aus Nanomorph und 1,33×-Frontvorsatz",
        "https://laowacine.com/product/1-33x-front-anamorphic-adapter/", "Kombination" },
    { "Proteus", "2", "20, 28, 35, 45, 60, 85, 100 und 135 mm",
        "https://laowacine.com/product/laowa-proteus-2x-anamorphic-series/" },
    { "Proteus Flex", "2", "Version mit wechselbaren Flare-Modulen",
        "https://laowacine.com/product/laowa-proteus-2x-anamorphic-flex-series/" },
    { "Proteus Zoom", "2", "26–45 und 45–85 mm · Super 35",
        "https://laowacine.com/product/laowa-proteus-2x-anamorphic-zoom-lens-series/" },
    { "Sunlight FF Zoom", "2", "40–80 und 70–135 mm · Vollformat",
        "https://laowacine.com/product/laowa-sunlight-2x-ff-anamorphic-zoom-series/" },
})
add("LOMO", {
    { "Round Front / Square Front", "2", "Historische 35-mm-Aufnahmeoptik", arriReference },
})
add("Moment", {
    { "Anamorphic 1,33×", "1.33", "M-Series und T-Series · einschließlich T-Series II",
        "https://www.shopmoment.com/pages/anamorphic", "Smartphone" },
    { "Anamorphic 1,55×", "1.55", "Smartphone-Vorsatz · einschließlich T-Series II",
        "https://www.shopmoment.com/pages/anamorphic", "Smartphone" },
})
add("Old Fast Glass", {
    { "OFG Anamorphic Probe", "1.5", "24 mm · T14", "https://www.oldfastglass.com/15x-anamorphic-probe-lens" },
    { "Statera", "1.5", "Vollformat · Frontanamorphot", "https://www.oldfastglass.com/statera" },
})
add("Optica Elite", {
    { "Elite MK I / MK V", "2", "Historische 35-mm-Objektive laut ARRI-Dokumentation", arriReference },
})
add("P+S Technik", {
    { "Evolution", "2", "40, 50, 75 und 100 mm · Kowa-inspirierte Optik",
        "https://www.pstechnik.de/lenses/evolution-2x/" },
    { "Technovision Primes", "1.5", "40, 50, 75, 100, 135, 150 und 200 mm",
        "https://www.pstechnik.de/lenses/technovision-lenses" },
    { "Technovision Zooms", "1.5", "40–70 und 70–200 mm",
        "https://www.pstechnik.de/lenses/technovision-zooms" },
})
add("Panavision", {
    { "Anamorphic Zooms", "2", "Panavision 2×-Zooms · Bereich 37–550 mm",
        "https://www.panavision.com/camera-and-optics/optics/product-detail/anaz-anamorphic-zooms" },
    { "C / E / G / Primo", "2", "35-mm-Modellreihen laut ARRI-Dokumentation", arriReference },
    { "T Series", "2", "35-mm-Reihe", "https://en-gb.panavision.com/camera-and-optics/optical-innovation" },
    { "B / D Series (historisch)", "2", "35-mm-Modelle laut ARRI-Dokumentation", arriReferenceContinuation },
    { "Ultra Panatar II", "1.3", "Herstellerwert 1,3×",
        "https://www.panavision.com/camera-and-optics/optics/product-detail/ultra-panatar-ii" },
    { "Ultra Panavision 70 (historisch)", "1.25", "Historische Optik · 1,25× laut ARRI-Dokumentation", arriReference },
    { "Ultra Vista", "1.6", "Panavision nennt 1,6× · in ARRI-Dokumentation auch 1,65×",
        "https://www.panavision.com/camera-and-optics/optics/product-detail/uv-ultra-vista" },
})
add("SANDMARC", {
    { "Anamorphic 1,33×", "1.33", "Smartphone-Vorsatz",
        "https://www.sandmarc.com/pages/shop-anamorphic-lens", "Smartphone" },
    { "Anamorphic 1,55×", "1.55", "Smartphone-Vorsatz",
        "https://www.sandmarc.com/products/anamorphic-1-55x-lens", "Smartphone" },
})
add("ServiceVision", {
    { "Scorpiolens FFA", "2", "Festbrennweiten · technische Produktliste",
        "https://www.servicevision.es/en/product/cameras-en/lenses-en/objetivos-anamorphic-pl-35mm-en/scorpiolens-anamorphics-2x/" },
    { "Scorpiozoom FFA", "2", "138–405 mm · T4,3",
        "https://scorpio.servicevision.es/en/sales/lenses/" },
    { "Scorpiorama 70’", "1.65", "Vollformat · 1,65× laut ServiceVision",
        "https://www.servicevision.es/en/rental/cameras/" },
})
add("ShiftCam", {
    { "LensUltra 1,33×", "1.33", "Smartphone-Vorsatz",
        "https://www.shiftcam.com/products/lensultra-1-33x-anamorphic-lens", "Smartphone" },
    { "LensUltra 1,55×", "1.55", "Smartphone-Vorsatz",
        "https://www.shiftcam.com/products/lensultra-1-55x-anamorphic-lens", "Smartphone" },
})
add("SIRUI", {
    { "Astra AF", "1.33", "50, 75 und 100 mm · Vollformat", siruiGuide },
    { "APS-C / MFT F-Serie", "1.33", "24, 35, 50 und 75 mm · Foto-Baureihe", siruiSpecs },
    { "APS-C SR", "1.33", "SR-Baureihe · Herstellerübersicht", siruiTable },
    { "S35 AF", "1.33", "20 und 40 mm · Autofokus", siruiTable },
    { "IronStar", "1.5", "35, 45, 60, 75, 100 und 135 mm", siruiTable },
    { "MARS", "1.33", "24, 35, 50 und 75 mm · MFT", siruiSpecs },
    { "Saturn / Saturn V2", "1.6", "35, 50 und 75 mm · bei V2 Sensorachse prüfen", siruiGuide },
    { "Venus 35–150 mm außer 135 mm", "1.6", "35, 50, 75, 100 und 150 mm", siruiGuide },
    { "Venus 135 mm", "1.8", "135 mm · höherer Squeeze als die übrigen Venus-Modelle", siruiGuide },
    { "Venus 1,6× + 1,25×-Vorsatz", "2", "Herstellerkombination · nur mit 1,6×-Grundobjektiv", siruiGuide, "Kombination" },
    { "1,25×-Frontvorsatz", "1.25", "Faktor bei sphärischem Grundobjektiv", siruiGuide, "Adapter" },
})
add("SLR Magic", {
    { "Anamorphot Frontvorsatz", "1.33", "Varianten 40, 50 und 65 laut SLR Magic",
        "https://www.slrmagic.com/rentalservice", "Vorsatz" },
    { "Anamorphot-CINE 1,33×", "1.33", "35, 50 und 70 mm", "https://www.slrmagic.com/133xanamorphotcine" },
    { "Anamorphot-CINE 2×", "2", "35, 50 und 70 mm", "https://www.slrmagic.com/2x-anamorphotcine" },
})
add("SmallRig", {
    { "T-Mount Anamorphic 1,33×", "1.33", "Smartphone-Vorsatz",
        "https://www.smallrig.com/1-33x-Anamorphic-Lens-for-Mobile-Phone-T-mount.html", "Smartphone" },
    { "Anamorphic 1,55×", "1.55", "Smartphone-Vorsatz · auch T-Mount",
        "https://www.smallrig.com/smallrig-1-55x-anamorphic-lens-for-cellphone-3578.html", "Smartphone" },
})
add("Vantage / Hawk", {
    { "C-Series", "2", "Klassische Hawk-Objektivreihe",
        "https://www.vantagefilm.com/en/news/hawk-announces-new-c-series-sets-12351" },
    { "class-X Primes / Zooms", "2", "Festbrennweiten und Frontanamorphoten-Zooms", hawkTwo },
    { "Hawk65 / Hawk65 Vintage ’74", "1.3", "Large Format · beide Serien laut technischer Tabelle",
        "https://www.vantagefilm.com/file/edee/downloads/rentals/vantage-lens-table-2.pdf#page=4" },
    { "V-Lite / V-Lite Vintage ’74 (1,3×)", "1.3", "Diese Varianten tragen den 1,3×-Faktor", hawkOne },
    { "V-Lite / V-Lite Vintage ’74 (2×)", "2", "Diese Varianten tragen den 2×-Faktor", hawkTwo },
    { "V-Lite16", "1.3", "16-mm-Ausführung",
        "https://www.vantagefilm.com/file/edee/2024/08/0780_vantagerentalequipmentbook_digital4.pdf#page=40" },
    { "V-Plus / V-Plus Vintage ’74 (1,3×)", "1.3", "Die 1,3×-Zoomvarianten", arriReferenceContinuation },
    { "V-Plus / V-Plus Vintage ’74 (2×)", "2", "Die 2×-Zoomvarianten", arriReferenceContinuation },
    { "V-Series", "2", "35-mm-Modellreihe", arriReferenceContinuation },
})
add("Vazen", {
    { "VZ Anamorphic", "1.8", "28, 40 und 65 mm · MFT-Reihe",
        "https://store.sirui.com/blogs/guides/sirui-vs-vazen-anamorphic-lens-comparison" },
    { "Full Frame Anamorphic", "1.8", "50, 85 und 135 mm · PL / EF",
        "https://www.dpreview.com/press-releases/vazen-launches-the-50mm-t2-1-1-8x-anamorphic-lens-in-pl-ef-mount-for-full-frame-cameras/" },
})
add("Viltrox", {
    { "EPIC", "1.33", "25, 35, 50, 65, 75, 100 und 135 mm",
        "https://viltrox.com/products/epic-1-33x-pl-set" },
})
add("Whitepoint Optics", {
    { "Lomocron", "2", "Leica-R-Grundoptik mit anamorphotischen LOMO-Frontoptiken",
        "https://www.whitepointoptics.com/lomocron/" },
})
add("Xelmus", {
    { "Apollo", "2", "Anamorphotische Festbrennweiten · ARRI führt Xelmus unter 35 mm / 2×",
        arriReferenceContinuation },
    { "Aura", "2", "Super 35 · 16, 20, 30, 40, 50, 60, 75, 100 und 135 mm", "https://xelmus.com/aura/" },
})
add("Weitere historische Reihen", {
    { "Agascope", "2", "Historische 35-mm-Aufnahmeoptik", arriReference },
    { "Cineovision / CineSel", "2", "Historische 35-mm-Aufnahmeoptik", arriReference },
    { "Clairmont Anamorphic", "2", "Canon-, Kowa-, Nikkor-, Cooke- und Angénieux-Basisvarianten", arriReference },
    { "Moviecam / Canon", "2", "Historische 35-mm-Aufnahmeoptik", arriReference },
    { "NAC / Nippon Scope", "2", "Historische 35-mm-Aufnahmeoptik", arriReference },
    { "Scanoscope / Toyo Eiki / Ultrascopes", "2", "Historische 35-mm-Aufnahmeoptik", arriReferenceContinuation },
    { "Technovision Classic Vintage 2×", "2", "Historische Cooke-, T2,1- und T1,3-Reihen", arriReferenceContinuation },
    { "Todd-AO Powerscope", "2", "Historische 35-mm-Ausführung laut ARRI-Dokumentation", arriReferenceContinuation },
})

return presets
