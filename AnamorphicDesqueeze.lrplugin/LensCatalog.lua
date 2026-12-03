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

local function add(brand, entries, label)
    for _, entry in ipairs(entries) do
        presets[#presets + 1] = {
            brand = brand,
            brandLabel = label or brand,
            model = entry[1],
            factor = entry[2],
            details = entry[3],
            source = entry[4],
            type = entry[5] or "Lens",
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
    { "ARRISCOPE", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Historic35MmLensSeries=Historic 35 mm lens series", arriReference },
    { "Anamorphic Ultra Wide Zoom", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/1936MmT42=19–36 mm · T4.2",
        "https://www.arri.com/resource/blob/31070/f971a9c71bc3af8ace542e0f6fee77a2/anamorphic-ultra-wide-zoom-product-leaflet-2016-data.pdf#page=1" },
    { "Master Anamorphic", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/28180MmAlsoAvailableWithFlareSets=28–180 mm · also available with flare sets",
        arriReference },
    { "Horizon Anamorphic", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/FullFrameAnnouncedRange35200Mm=Full frame · announced range 35–200 mm",
        "https://www.zeiss.com/photonics-and-optics/en/home/content/newsroom/news-overview/2026/horizon-anamorphic.html" },
})
add("ARRI Rental", {
    { "ALFA", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/LargeFormatRentalSeries=Large format · rental series", "https://www.arrirental.com/en/lenses/anamorphic-lenses/alfa" },
})
add("Atlas Lens Co.", {
    { "Mercury", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/FullFrameBothFocalLengthGroups=Full frame · both focal-length groups",
        "https://atlaslensco.com/products/mercury-series-anamorphic-lenses" },
    { "Orion", "2", "Super 35 · 18–200 mm", "https://atlaslensco.com/products/orion-series-anamorphic-lenses" },
    { "Orion Silver Edition", "2", "Super 35 · 18–200 mm",
        "https://atlaslensco.com/products/orion-silver-edition-anamorphic-lenses" },
    { "Sirius", "1", LOC "$$$/SqueezeMark/LensCatalog/Details/AnamorphicLookAt10NoGeometricStretch=Anamorphic look at 1.0× · no geometric stretch", "https://atlaslensco.com/" },
})
add("Bausch & Lomb", {
    { "CinemaScope", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Classic35MmTakingLens=Classic 35 mm taking lens", arriReference },
})
add("Beastgrip", {
    { LOC "$$$/SqueezeMark/LensCatalog/Model/ProSeriesAnamorphicMK2133=Pro Series Anamorphic MK2 1.33×", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/PhoneAdapter=Phone adapter", "https://beastgrip.com/collections/anamorphic-lenses", "Smartphone" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/ProSeriesAnamorphicMK2155=Pro Series Anamorphic MK2 1.55×", "1.55", LOC "$$$/SqueezeMark/LensCatalog/Details/PhoneAdapter=Phone adapter", "https://beastgrip.com/collections/anamorphic-lenses", "Smartphone" },
})
add("BLAZAR", {
    { "Apex AF", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/AutofocusSeries=Autofocus series", "https://blazarlens.com/apex/" },
    { "Beetle", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/3245And65Mm=32, 45 and 65 mm", blazar },
    { "Cato", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/405585And125Mm=40, 55, 85 and 125 mm", "https://store.blazarlens.com/collections/cato-2x-anamorphic" },
    { "Mantis", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/25355075100And135Mm=25, 35, 50, 75, 100 and 135 mm", "https://store.blazarlens.com/collections/mantis-1-33x" },
    { "Remus", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/OriginalRemusSeries=Original Remus series", "https://blazarlens.com/remus/" },
    { "Remus II / Remus-M", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/MechanicalVariantsWithTheSameSqueeze=Mechanical variants with the same squeeze",
        "https://store.blazarlens.com/collections/remus-1-5x-anamorphic" },
    { "Sentinel Zoom", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/3560MmT2228=35–60 mm · T2.2–2.8",
        "https://store.blazarlens.com/collections/sentinel-1-33x-anamorphic-zoom" },
    { "Talon AF", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/3550And75Mm=35, 50 and 75 mm", blazar },
    { "Viper", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/3550And75Mm=35, 50 and 75 mm", blazar },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/NeroFrontAdapter=Nero front adapter", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/FactorWithASphericalTakingLens=Factor with a spherical taking lens",
        "https://store.blazarlens.com/products/nero-1-5x-anamorphic-adapter", "Adapter" },
})
add("Caldwell Optics", {
    { "Chameleon", "1.79", LOC "$$$/SqueezeMark/LensCatalog/Details/Super35AndFullFrameManufacturerRatingOf179=Super 35 and full frame · manufacturer rating of 1.79×",
        "https://www.caldwelloptics.com/" },
    { "Chameleon XLC", "1.79", LOC "$$$/SqueezeMark/LensCatalog/Details/XLCSeriesIncludes56Mm=XLC series · includes 56 mm",
        "https://www.caldwelloptics.com/product/56mm-chameleon-xlc" },
})
add("Cooke", {
    { "AP3", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/3550And85MmFullFrameMirrorless=35, 50 and 85 mm · full-frame mirrorless", "https://cookeoptics.com/lens/ap3/" },
    { "Anamorphic/i FF", "1.8", LOC "$$$/SqueezeMark/LensCatalog/Details/32180MmIncludesMacroAndSpecialFlair=32–180 mm · includes Macro and Special Flair",
        "https://cookeoptics.com/lens/anamorphic-i-ff/" },
    { "Anamorphic/i S35", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Super35Primes=Super 35 · Primes",
        "https://cookeoptics.com/lens/anamorphic-i-s35/" },
    { "Anamorphic/i Zoom", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/35140MmT31=35–140 mm · T3.1",
        "https://www.cookeoptics.com/wp-content/uploads/2021/11/Cooke-Lens-Specs-Brochure.pdf#page=6" },
})
add("DZOFILM", {
    { "Arcana", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/FullFrameThe2BokehRatingRefersToApertureShape=Full frame · the 2× bokeh rating refers to aperture shape",
        "https://dzofilm.com/en/lens/anamorphic/arcana-1.5x" },
    { "Pavo", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/2832405565Macro75100135And180Mm=28, 32, 40, 55, 65 Macro, 75, 100, 135 and 180 mm",
        "https://dzofilm.com/en/lens/anamorphic/pavo" },
})
add("Freewell", {
    { LOC "$$$/SqueezeMark/LensCatalog/Model/SmartphoneAnamorphic133=Smartphone Anamorphic 1.33×", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/PhoneAdapter133Version=Phone adapter · 1.33× version",
        "https://freewellgear.com/products/best-anamorphic-lens-1-33", "Smartphone" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/SmartphoneAnamorphic155=Smartphone Anamorphic 1.55×", "1.55", LOC "$$$/SqueezeMark/LensCatalog/Details/PhoneAdapter155Version=Phone adapter · 1.55× version",
        "https://freewellgear.com/products/best-anamorphic-lens-1-33", "Smartphone" },
})
add("Glaswerk", {
    { "ONE / ONE+", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/VistaVisionPrimes=VistaVision · Primes",
        "https://glaswerk-optics.de/2019/05/31/press-release-glaswerk-one/" },
})
add("Great Joy", {
    { "Full Frame", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/OriginalGreatJoySeriesWithoutAnAdapter=Original Great Joy series without an adapter",
        "https://store.blazarlens.com/pages/about" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/T29Anamorphic=T2.9 Anamorphic", "1.8", LOC "$$$/SqueezeMark/LensCatalog/Details/3550And85Mm=35, 50 and 85 mm",
        "https://greatjoylens.com/1-8x-anamorphic-dual-lens-3-lens-bundle/" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/FullFrame135Adapter=Full Frame + 1.35× adapter", "1.8", LOC "$$$/SqueezeMark/LensCatalog/Details/Approximately18ForTheManufacturerSCombination=Approximately 1.8× for the manufacturer's combination",
        "https://store.blazarlens.com/pages/about", "Combination" },
})
add("ISCO / Schneider-Kreuznach", {
    { "ISCORAMA 54 CU / ISCO4all A+", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/TheISCORAMAFrontAdapterProvidesTheSqueeze=The ISCORAMA front adapter provides the squeeze",
        "https://schneiderkreuznach.com/application/files/8616/8570/0180/Factsheet_ISCO4all_A__Schneider-Kreuznach.pdf#page=3", "Adapter" },
})
add("JDC", {
    { "Cooke Xtal / Crystal Express", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Historic35MmLensSeries=Historic 35 mm lens series", arriReference },
    { "Cinevision", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Historic35MmLensSeries=Historic 35 mm lens series", arriReference },
})
add("Kowa", {
    { "Cine Prominar / MirrorScope", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/HistoricTakingLensIncludesCommonRehousings=Historic taking lens · includes common rehousings", arriReference },
})
add("Laowa", {
    { "Nanomorph S35", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/27355065And80MmPLEFAndMirrorless=27, 35, 50, 65 and 80 mm · PL/EF and mirrorless",
        "https://laowacine.com/product/laowa-1-5x-nanomorph-27mm-t2-8-35mm-t2-4-50mm-t2-4-pl-ef/" },
    { "Nanomorph 20 mm MFT", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/20MmT22MFTPL=20 mm · T2.2 · MFT / PL",
        "https://laowacine.com/product/nanomorph-20mm-t2-2-mft/" },
    { "Nanomorph 60 mm Macro", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/Super35T29MacroUpTo12=Super 35 · T2.9 · macro up to 1:2",
        "https://laowacine.com/product/nanomorph-1-5x-anamorphic-60mm-t2-9-0-5x-macro/" },
    { "Nanomorph LF", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/324255And85MmLargeFormat=32, 42, 55 and 85 mm · Large Format",
        "https://laowacine.com/product/nanomorph-lf-1-5x-anamorphic-series/" },
    { "Nanomorph Zoom", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/2855And50100MmSuper35=28–55 and 50–100 mm · Super 35",
        "https://laowacine.com/product/laowa-nanomorph-1-5x-anamorphic-zoom-series/" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/NanomorphFrontAdapter=Nanomorph + front adapter", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/ManufacturerConfigurationPairingNanomorphWithA133FrontAdapter=Manufacturer configuration pairing Nanomorph with a 1.33× front adapter",
        "https://laowacine.com/product/1-33x-front-anamorphic-adapter/", "Combination" },
    { "Proteus", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/202835456085100And135Mm=20, 28, 35, 45, 60, 85, 100 and 135 mm",
        "https://laowacine.com/product/laowa-proteus-2x-anamorphic-series/" },
    { "Proteus Flex", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/VersionWithInterchangeableFlareModules=Version with interchangeable flare modules",
        "https://laowacine.com/product/laowa-proteus-2x-anamorphic-flex-series/" },
    { "Proteus Zoom", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/2645And4585MmSuper35=26–45 and 45–85 mm · Super 35",
        "https://laowacine.com/product/laowa-proteus-2x-anamorphic-zoom-lens-series/" },
    { "Sunlight FF Zoom", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/4080And70135MmFullFrame=40–80 and 70–135 mm · full frame",
        "https://laowacine.com/product/laowa-sunlight-2x-ff-anamorphic-zoom-series/" },
})
add("LOMO", {
    { "Round Front / Square Front", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Historic35MmTakingLens=Historic 35 mm taking lens", arriReference },
})
add("Moment", {
    { LOC "$$$/SqueezeMark/LensCatalog/Model/Anamorphic133=Anamorphic 1.33×", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/MSeriesAndTSeriesIncludesTSeriesII=M-Series and T-Series · includes T-Series II",
        "https://www.shopmoment.com/pages/anamorphic", "Smartphone" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/Anamorphic155=Anamorphic 1.55×", "1.55", LOC "$$$/SqueezeMark/LensCatalog/Details/PhoneAdapterIncludesTSeriesII=Phone adapter · includes T-Series II",
        "https://www.shopmoment.com/pages/anamorphic", "Smartphone" },
})
add("Old Fast Glass", {
    { "OFG Anamorphic Probe", "1.5", "24 mm · T14", "https://www.oldfastglass.com/15x-anamorphic-probe-lens" },
    { "Statera", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/FullFrameFrontAnamorphic=Full frame · front anamorphic", "https://www.oldfastglass.com/statera" },
})
add("Optica Elite", {
    { "Elite MK I / MK V", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Historic35MmLensesPerARRIDocumentation=Historic 35 mm lenses per ARRI documentation", arriReference },
})
add("P+S Technik", {
    { "Evolution", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/405075And100MmKowaInspiredOptics=40, 50, 75 and 100 mm · Kowa-inspired optics",
        "https://www.pstechnik.de/lenses/evolution-2x/" },
    { "Technovision Primes", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/405075100135150And200Mm=40, 50, 75, 100, 135, 150 and 200 mm",
        "https://www.pstechnik.de/lenses/technovision-lenses" },
    { "Technovision Zooms", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/4070And70200Mm=40–70 and 70–200 mm",
        "https://www.pstechnik.de/lenses/technovision-zooms" },
})
add("Panavision", {
    { "Anamorphic Zooms", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Panavision2Zooms37550MmRange=Panavision 2× zooms · 37–550 mm range",
        "https://www.panavision.com/camera-and-optics/optics/product-detail/anaz-anamorphic-zooms" },
    { "C / E / G / Primo", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/35MmSeriesPerARRIDocumentation=35 mm series per ARRI documentation", arriReference },
    { "T Series", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/35MmSeries=35 mm series", "https://en-gb.panavision.com/camera-and-optics/optical-innovation" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/BDSeriesHistoric=B / D Series (historic)", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/35MmModelsPerARRIDocumentation=35 mm models per ARRI documentation", arriReferenceContinuation },
    { "Ultra Panatar II", "1.3", LOC "$$$/SqueezeMark/LensCatalog/Details/ManufacturerRatingOf13=Manufacturer rating of 1.3×",
        "https://www.panavision.com/camera-and-optics/optics/product-detail/ultra-panatar-ii" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/UltraPanavision70Historic=Ultra Panavision 70 (historic)", "1.25", LOC "$$$/SqueezeMark/LensCatalog/Details/HistoricLens125PerARRIDocumentation=Historic lens · 1.25× per ARRI documentation", arriReference },
    { "Ultra Vista", "1.6", LOC "$$$/SqueezeMark/LensCatalog/Details/PanavisionLists16ARRIDocumentationAlsoLists165=Panavision lists 1.6× · ARRI documentation also lists 1.65×",
        "https://www.panavision.com/camera-and-optics/optics/product-detail/uv-ultra-vista" },
})
add("SANDMARC", {
    { LOC "$$$/SqueezeMark/LensCatalog/Model/Anamorphic133=Anamorphic 1.33×", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/PhoneAdapter=Phone adapter",
        "https://www.sandmarc.com/pages/shop-anamorphic-lens", "Smartphone" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/Anamorphic155=Anamorphic 1.55×", "1.55", LOC "$$$/SqueezeMark/LensCatalog/Details/PhoneAdapter=Phone adapter",
        "https://www.sandmarc.com/products/anamorphic-1-55x-lens", "Smartphone" },
})
add("ServiceVision", {
    { "Scorpiolens FFA", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/PrimesTechnicalProductListing=Primes · technical product listing",
        "https://www.servicevision.es/en/product/cameras-en/lenses-en/objetivos-anamorphic-pl-35mm-en/scorpiolens-anamorphics-2x/" },
    { "Scorpiozoom FFA", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/138405MmT43=138–405 mm · T4.3",
        "https://scorpio.servicevision.es/en/sales/lenses/" },
    { "Scorpiorama 70’", "1.65", LOC "$$$/SqueezeMark/LensCatalog/Details/FullFrame165PerServiceVision=Full frame · 1.65× per ServiceVision",
        "https://www.servicevision.es/en/rental/cameras/" },
})
add("ShiftCam", {
    { LOC "$$$/SqueezeMark/LensCatalog/Model/LensUltra133=LensUltra 1.33×", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/PhoneAdapter=Phone adapter",
        "https://www.shiftcam.com/products/lensultra-1-33x-anamorphic-lens", "Smartphone" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/LensUltra155=LensUltra 1.55×", "1.55", LOC "$$$/SqueezeMark/LensCatalog/Details/PhoneAdapter=Phone adapter",
        "https://www.shiftcam.com/products/lensultra-1-55x-anamorphic-lens", "Smartphone" },
})
add("SIRUI", {
    { "Astra AF", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/5075And100MmFullFrame=50, 75 and 100 mm · full frame", siruiGuide },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/APSCMFTFSeries=APS-C / MFT F series", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/243550And75MmStillPhotographySeries=24, 35, 50 and 75 mm · still photography series", siruiSpecs },
    { "APS-C SR", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/SRSeriesManufacturerSOverview=SR series · manufacturer's overview", siruiTable },
    { "S35 AF", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/20And40MmAutofocus=20 and 40 mm · autofocus", siruiTable },
    { "IronStar", "1.5", LOC "$$$/SqueezeMark/LensCatalog/Details/35456075100And135Mm=35, 45, 60, 75, 100 and 135 mm", siruiTable },
    { "MARS", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/243550And75MmMFT=24, 35, 50 and 75 mm · MFT", siruiSpecs },
    { "Saturn / Saturn V2", "1.6", LOC "$$$/SqueezeMark/LensCatalog/Details/3550And75MmCheckTheSensorAxisOnV2=35, 50 and 75 mm · check the sensor axis on V2", siruiGuide },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/Venus35150MmExcept135Mm=Venus 35–150 mm except 135 mm", "1.6", LOC "$$$/SqueezeMark/LensCatalog/Details/355075100And150Mm=35, 50, 75, 100 and 150 mm", siruiGuide },
    { "Venus 135 mm", "1.8", LOC "$$$/SqueezeMark/LensCatalog/Details/135MmHigherSqueezeThanTheOtherVenusModels=135 mm · higher squeeze than the other Venus models", siruiGuide },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/Venus16125Adapter=Venus 1.6× + 1.25× adapter", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/ManufacturerConfigurationForThe16TakingLensOnly=Manufacturer configuration · for the 1.6× taking lens only", siruiGuide, "Combination" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/125FrontAdapter=1.25× front adapter", "1.25", LOC "$$$/SqueezeMark/LensCatalog/Details/FactorWithASphericalTakingLens=Factor with a spherical taking lens", siruiGuide, "Adapter" },
})
add("SLR Magic", {
    { LOC "$$$/SqueezeMark/LensCatalog/Model/AnamorphotFrontAdapter=Anamorphot front adapter", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/4050And65VersionsPerSLRMagic=40, 50 and 65 versions per SLR Magic",
        "https://www.slrmagic.com/rentalservice", "Adapter" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/AnamorphotCINE133=Anamorphot-CINE 1.33×", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/3550And70Mm=35, 50 and 70 mm", "https://www.slrmagic.com/133xanamorphotcine" },
    { "Anamorphot-CINE 2×", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/3550And70Mm=35, 50 and 70 mm", "https://www.slrmagic.com/2x-anamorphotcine" },
})
add("SmallRig", {
    { LOC "$$$/SqueezeMark/LensCatalog/Model/TMountAnamorphic133=T-Mount Anamorphic 1.33×", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/PhoneAdapter=Phone adapter",
        "https://www.smallrig.com/1-33x-Anamorphic-Lens-for-Mobile-Phone-T-mount.html", "Smartphone" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/Anamorphic155=Anamorphic 1.55×", "1.55", LOC "$$$/SqueezeMark/LensCatalog/Details/PhoneAdapterAlsoAvailableInTMount=Phone adapter · also available in T-Mount",
        "https://www.smallrig.com/smallrig-1-55x-anamorphic-lens-for-cellphone-3578.html", "Smartphone" },
})
add("Vantage / Hawk", {
    { "C-Series", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/ClassicHawkLensSeries=Classic Hawk lens series",
        "https://www.vantagefilm.com/en/news/hawk-announces-new-c-series-sets-12351" },
    { "class-X Primes / Zooms", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/PrimesAndFrontAnamorphicZooms=Primes and front anamorphic zooms", hawkTwo },
    { "Hawk65 / Hawk65 Vintage ’74", "1.3", LOC "$$$/SqueezeMark/LensCatalog/Details/LargeFormatBothSeriesPerTheSpecificationTable=Large format · both series per the specification table",
        "https://www.vantagefilm.com/file/edee/downloads/rentals/vantage-lens-table-2.pdf#page=4" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/VLiteVLiteVintage7413=V-Lite / V-Lite Vintage ’74 (1.3×)", "1.3", LOC "$$$/SqueezeMark/LensCatalog/Details/TheseVariantsUseA13Factor=These variants use a 1.3× factor", hawkOne },
    { "V-Lite / V-Lite Vintage ’74 (2×)", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/TheseVariantsUseA2Factor=These variants use a 2× factor", hawkTwo },
    { "V-Lite16", "1.3", LOC "$$$/SqueezeMark/LensCatalog/Details/16MmVersion=16 mm version",
        "https://www.vantagefilm.com/file/edee/2024/08/0780_vantagerentalequipmentbook_digital4.pdf#page=40" },
    { LOC "$$$/SqueezeMark/LensCatalog/Model/VPlusVPlusVintage7413=V-Plus / V-Plus Vintage ’74 (1.3×)", "1.3", LOC "$$$/SqueezeMark/LensCatalog/Details/The13ZoomVariants=The 1.3× zoom variants", arriReferenceContinuation },
    { "V-Plus / V-Plus Vintage ’74 (2×)", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/The2ZoomVariants=The 2× zoom variants", arriReferenceContinuation },
    { "V-Series", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/35MmLensSeries=35 mm lens series", arriReferenceContinuation },
})
add("Vazen", {
    { "VZ Anamorphic", "1.8", LOC "$$$/SqueezeMark/LensCatalog/Details/2840And65MmMFTSeries=28, 40 and 65 mm · MFT series",
        "https://store.sirui.com/blogs/guides/sirui-vs-vazen-anamorphic-lens-comparison" },
    { "Full Frame Anamorphic", "1.8", LOC "$$$/SqueezeMark/LensCatalog/Details/5085And135MmPLEF=50, 85 and 135 mm · PL / EF",
        "https://www.dpreview.com/press-releases/vazen-launches-the-50mm-t2-1-1-8x-anamorphic-lens-in-pl-ef-mount-for-full-frame-cameras/" },
})
add("Viltrox", {
    { "EPIC", "1.33", LOC "$$$/SqueezeMark/LensCatalog/Details/2535506575100And135Mm=25, 35, 50, 65, 75, 100 and 135 mm",
        "https://viltrox.com/products/epic-1-33x-pl-set" },
})
add("Whitepoint Optics", {
    { "Lomocron", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/LeicaRTakingLensWithLOMOAnamorphicFrontOptics=Leica R taking lens with LOMO anamorphic front optics",
        "https://www.whitepointoptics.com/lomocron/" },
})
add("Xelmus", {
    { "Apollo", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/AnamorphicPrimesARRIListsXelmusUnder35Mm2=Anamorphic primes · ARRI lists Xelmus under 35 mm / 2×",
        arriReferenceContinuation },
    { "Aura", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Super3516203040506075100And135Mm=Super 35 · 16, 20, 30, 40, 50, 60, 75, 100 and 135 mm", "https://xelmus.com/aura/" },
})
add("Weitere historische Reihen", {
    { "Agascope", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Historic35MmTakingLens=Historic 35 mm taking lens", arriReference },
    { "Cineovision / CineSel", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Historic35MmTakingLens=Historic 35 mm taking lens", arriReference },
    { "Clairmont Anamorphic", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/CanonKowaNikkorCookeAndAngNieuxBasedVersions=Canon, Kowa, Nikkor, Cooke and Angénieux-based versions", arriReference },
    { "Moviecam / Canon", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Historic35MmTakingLens=Historic 35 mm taking lens", arriReference },
    { "NAC / Nippon Scope", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Historic35MmTakingLens=Historic 35 mm taking lens", arriReference },
    { "Scanoscope / Toyo Eiki / Ultrascopes", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Historic35MmTakingLens=Historic 35 mm taking lens", arriReferenceContinuation },
    { "Technovision Classic Vintage 2×", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/HistoricCookeT21AndT13Series=Historic Cooke, T2.1 and T1.3 series", arriReferenceContinuation },
    { "Todd-AO Powerscope", "2", LOC "$$$/SqueezeMark/LensCatalog/Details/Historic35MmVersionPerARRIDocumentation=Historic 35 mm version per ARRI documentation", arriReferenceContinuation },
}, LOC "$$$/SqueezeMark/LensCatalog/Brand/OtherHistoricSeries=Other historic series")

return presets
