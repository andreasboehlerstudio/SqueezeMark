SqueezeMark 2.3.0 for Lightroom Classic on macOS and Windows
Windows preview build

Installation and updates
1. Unzip AnamorphicDesqueeze.lrplugin and move it to a permanent folder.
2. In Lightroom Classic, choose File → Plug-in Manager → Add and select
   the plug-in folder. For updates, replace your existing plug-in folder.
   Restart Lightroom Classic so it can load the translation dictionary.
   Keep the entire plug-in folder together.
3. Install ExifTool from https://exiftool.org/
   macOS: run brew install exiftool or use the official macOS package.
   SqueezeMark checks /usr/local/bin, /opt/homebrew/bin, /opt/local/bin
   and /usr/bin.
   Windows: download and unzip the Windows ExifTool package. Rename
   exiftool(-k).exe to exiftool.exe, and place the executable together with
   its exiftool_files folder in an ExifTool subfolder of
   AnamorphicDesqueeze.lrplugin. An existing exiftool.exe on PATH also
   works. SqueezeMark uses the Windows PowerShell that ships with Windows.

Language
SqueezeMark follows the Lightroom Classic language setting. Its interface
and local guide are in German for German Lightroom and English otherwise.

Selection and preview
1. In Library Grid view, select one photo or several taken with the same
   squeeze factor. Before editing a DNG in place, use Metadata →
   Save Metadata to File if you have catalog-only edits you want to keep
   when reading the updated metadata back in.
2. Choose Library → Plug-in Extras → Open SqueezeMark…
3. Choose the lens brand and model. Source opens the reference for that
   preset. You can also enter a factor and select the sensor axis manually.
   The axis follows the sensor at capture, before Lightroom rotates the image.
   Choose horizontal for a standard anamorphic lens turned with the camera.
   Use Save custom preset to name and reuse your own settings.
4. Choose Before / After to preview the geometry using a JPEG Lightroom
   renders locally from the selected photo and its edits. If Lightroom
   still displays the squeezed image for a previously corrected DNG,
   select “Lightroom preview is still squeezed” before opening the preview.
5. Choose an editing mode and apply. After an in-place edit, use
   Metadata → Read Metadata from File to refresh the image geometry.

Editing modes
• Edit DNG in place (default) writes the factor into the existing DNG.
  The file path and catalog entry stay the same.
• Edit DNG in place and keep a backup also saves the previous file beside
  it, for example Photo-Vor-Desqueeze.dng. The backup stays outside the catalog.
• Create and import a desqueezed DNG copy leaves the source untouched,
  applies the factor to a new DNG and imports it into the catalog. If the
  import fails, the new DNG remains on disk.

SqueezeMark adds a number if a copy or backup name already exists.
Sony ARW, Canon CR3, Nikon NEF, Fujifilm RAF and other proprietary RAWs
use copy mode. This works for camera RAWs your version of Lightroom can
read and export as DNG. Virtual copies and non-RAW files are skipped.

Undo
Undo SqueezeMark… restores the last saved scale directly in the DNG.
SqueezeMark stores the previous scale for both axes as small XMP fields
in each file. If the original scale tag was absent, Undo removes it again.
The undo data travels with the DNG when you rename or move it. Each new
SqueezeMark write to the file replaces the saved step. SqueezeMark skips a
conflicting edit if the factor changed externally. Undo needs the custom
XMP fields to remain in the DNG. After undoing, use Metadata →
Read Metadata from File to refresh the display.

Palette and keyboard shortcuts
Library → Plug-in Extras → Open SqueezeMark Palette opens a floating
window. Its buttons act on the current Lightroom selection.
To assign a shortcut, open macOS System Settings → Keyboard →
Keyboard Shortcuts → App Shortcuts. Choose Lightroom Classic and enter
the exact localized menu title, such as “Open SqueezeMark…”. One possible
shortcut is ⌃⌥⌘D. You can assign separate shortcuts to Undo and the palette.
https://support.apple.com/guide/mac-help/mchlp2271/mac

Compatibility
Other RAW editors display the corrected geometry if they honor the DNG
DefaultScale tag. In Lightroom Classic, Metadata → Update DNG Preview &
Metadata refreshes the embedded JPEG preview when needed.

Developer and support
The Info button leads to the developer profile, GitHub Sponsors, this
guide, the lens catalog, ExifTool and the Adobe camera list.
https://github.com/sponsors/andreasboehlerstudio

Lens catalog
https://github.com/andreasboehlerstudio/SqueezeMark/blob/main/LENSES.md

Adobe camera list
https://helpx.adobe.com/camera-raw/desktop/dng-and-file-formats/camera-raw-plug-supported-cameras.html
