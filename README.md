![SqueezeMark · Anamorphic RAW desqueeze](assets/squeezemark-teaser.jpg)

# SqueezeMark

Desqueeze anamorphic RAW photos in **Lightroom Classic on Windows and macOS**. Edit an existing DNG in place, or convert a Sony ARW or another supported camera RAW to DNG, desqueeze it and import the result in one pass.

[Visit the SqueezeMark website](https://andreasboehlerstudio.github.io/SqueezeMark/)

[![Donate · GitHub Sponsors](https://img.shields.io/badge/Donate-GitHub%20Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white)](https://github.com/sponsors/andreasboehlerstudio)

## Installation

1. [Download SqueezeMark 2.3.0](SqueezeMark-2.3.0.zip) and unzip it.
2. Install [ExifTool](https://exiftool.org/install.html).
   - **Windows** — Extract the Windows ZIP, rename `exiftool(-k).exe` to `exiftool.exe`, and place it and `exiftool_files` together in an `ExifTool` folder inside `AnamorphicDesqueeze.lrplugin`. An existing `exiftool.exe` on PATH also works. The plug-in uses Windows PowerShell.
   - **macOS** — Run `brew install exiftool` or use the official macOS package.
3. Move `AnamorphicDesqueeze.lrplugin` to a permanent folder. In Lightroom Classic choose **File → Plug-in Manager → Add** and select that folder. To update an existing installation, replace its plug-in folder and restart Lightroom Classic so it loads the translations.

The Windows smoke test covers ExifTool, editing and undo, output copies, and JPEG preview rendering. Testing in Lightroom Classic on Windows is still pending.

SqueezeMark follows the Lightroom Classic language setting. Its interface and bundled guide are in German for German Lightroom and English otherwise.

## Desqueeze Sony ARW in one pass

1. In Library, select the ARW files shot with the same squeeze factor.
2. Choose **Library → Plug-in Extras → Open SqueezeMark…**. Select a lens such as **Laowa → Nanomorph S35 · 1.5×**, or enter the factor manually.
3. Choose **Create and import a desqueezed DNG copy** and click **Apply**.

SqueezeMark writes the factor before importing. The corrected DNG appears in the catalog and the original ARW stays untouched. This workflow also works for other camera RAWs your version of Lightroom Classic can export as DNG. [Adobe camera list](https://helpx.adobe.com/camera-raw/desktop/dng-and-file-formats/camera-raw-plug-supported-cameras.html)

## Edit and restore an existing DNG

1. Select the DNG. To preserve any Lightroom adjustments stored only in the catalog, use **Metadata → Save Metadata to File** before applying the correction.
2. Choose **Edit DNG in place** in SqueezeMark. Use the backup mode if you want to keep a copy of the previous file.
3. After applying, choose **Metadata → Read Metadata from File** to refresh the image geometry.

**Undo SqueezeMark…** restores the last saved factor from XMP data inside each DNG. Read the metadata from the file again to refresh the view. In-place editing keeps the original catalog entry and leaves a second RAW file only if you choose to keep a backup.

## Lens presets, preview and palette

Under **Lens**, choose a brand and model. SqueezeMark fills in the nominal factor, and **Source** opens the preset reference. [Full lens catalog with sources](LENSES.md)

**Before / After** previews the geometry for the selected image. You can enter a custom factor and sensor axis, then save them as a preset.

The axis follows the sensor at capture, before Lightroom rotates the image. If you turn the camera and a standard anamorphic lens together to shoot in portrait orientation, choose **Horizontal on the sensor**.

**Open SqueezeMark Palette** opens a floating window with actions for the current selection. The **ⓘ Info** button in the main dialog opens the developer links, GitHub Sponsors, lens catalog and local guide.

Other RAW editors display the corrected geometry if they honor the DNG `DefaultScale` tag. To refresh the DNG's embedded JPEG preview in Lightroom Classic, choose **Metadata → Update DNG Preview & Metadata**.

## Screenshots

![Main dialog with banner, Info button and 1.5× factor](assets/lightroom-settings.jpg)
![Before and after preview showing aspect ratios of 1.50:1 and 2.25:1](assets/lightroom-preview.jpg)
![Info dialog with links to the developer profile, GitHub Sponsors and documentation](assets/lightroom-about.jpg)

These screenshots show the German interface in SqueezeMark 2.0.1 with a [CC0 test DNG from RevelRaw](https://github.com/tellodaniel/revelraw-sample-raw-files). The teaser and dialog banner were created with ImageGen.
