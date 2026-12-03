![SqueezeMark · Anamorphic RAW desqueeze](assets/squeezemark-teaser.jpg)

# SqueezeMark

Entzerre anamorphotische RAW-Fotos in **Lightroom Classic auf macOS**. Vorhandene DNGs kannst du direkt bearbeiten. Sony ARW und andere unterstützte Kamera-RAWs werden in einem Durchlauf konvertiert, entzerrt und als DNG in den Katalog importiert.

[![Donate · GitHub Sponsors](https://img.shields.io/badge/Donate-GitHub%20Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white)](https://github.com/sponsors/andreasboehlerstudio)

## SqueezeMark in Lightroom Classic

![SqueezeMark-Hauptdialog mit Banner, Info-Button und 1,5×-Faktor](assets/lightroom-settings.jpg)

## Installation

1. [SqueezeMark 2.1.0 herunterladen](SqueezeMark-2.1.0.zip) und entpacken.
2. ExifTool installieren. Auf einem Mac mit Homebrew geht das mit `brew install exiftool`. [ExifTool](https://exiftool.org/)
3. Den Ordner `AnamorphicDesqueeze.lrplugin` dauerhaft ablegen und in Lightroom Classic über **Datei → Zusatzmodul-Manager → Hinzufügen** auswählen. Beim Update den bisherigen Plug-in-Ordner ersetzen und im Manager neu laden.

## Sony ARW in einem Durchlauf entzerren

1. In der Bibliothek die ARWs markieren, die mit demselben Faktor aufgenommen wurden.
2. **Bibliothek → Plug-in-Extras → SqueezeMark öffnen …** wählen und **Laowa → Nanomorph S35 · 1,5×** wählen oder einen eigenen Faktor einstellen.
3. **Entzerrte DNG-Kopie erstellen und importieren** wählen und auf **Anwenden** klicken.

SqueezeMark schreibt den Faktor vor dem Import. Das neue DNG erscheint fertig korrigiert im Katalog, und das ARW bleibt erhalten. Der gleiche Ablauf gilt für andere Kamera-RAWs, die Lightroom Classic als DNG exportieren kann. [Adobe-Kameraliste](https://helpx.adobe.com/camera-raw/desktop/dng-and-file-formats/camera-raw-plug-supported-cameras.html)

## Ein vorhandenes DNG bearbeiten und wiederherstellen

1. Das DNG markieren. Falls aktuelle Lightroom-Bearbeitungen nur im Katalog stehen, zuerst **Metadaten → Metadaten in Datei speichern** wählen.
2. In SqueezeMark **DNG direkt bearbeiten** wählen. Optional kann SqueezeMark die vorherige Datei als Backup behalten.
3. Nach dem Anwenden **Metadaten → Metadaten aus Datei lesen** wählen, damit Lightroom die neue Geometrie anzeigt.

**SqueezeMark rückgängig …** stellt den zuletzt gespeicherten Faktor aus den XMP-Daten im jeweiligen DNG wieder her. Aktualisiere danach die Anzeige ebenfalls über **Metadaten aus Datei lesen**. Dieser Modus behält den vorhandenen Katalogeintrag bei und hinterlässt ohne Backup keine zweite RAW-Datei.

## Vorschau, Presets und Palette

![Lightroom-Vorschau des Test-DNGs im Vergleich von 1,50:1 zu 2,25:1](assets/lightroom-preview.jpg)

Unter **Objektiv** wählst du erst die Marke und dann das Modell. SqueezeMark trägt den nominellen Faktor ein. **Quelle** öffnet den Beleg für das gewählte Preset. [Vollständiger Objektivkatalog mit Quellen](LENSES.md)

**Vorher / Nachher** zeigt eine Geometrievorschau des ausgewählten Bildes. Du kannst einen eigenen Faktor und die Sensorachse einstellen oder als Preset speichern.

**SqueezeMark-Palette öffnen** öffnet ein schwebendes Fenster zum Entzerren und Wiederherstellen der aktuellen Auswahl. Unter **ⓘ Info** findest du die Entwicklerlinks, GitHub Sponsors, den Objektivkatalog und die lokale Anleitung.

![Entwicklerdialog mit GitHub-Profil, Sponsor-Link, Anleitung, ExifTool und Adobe-Kameraliste](assets/lightroom-about.jpg)

Andere RAW-Programme übernehmen die Geometrie, wenn sie den DNG-Tag `DefaultScale` beim Entwickeln auswerten. Die in einem DNG eingebettete JPEG-Vorschau kannst du in Lightroom Classic über **Metadaten → DNG-Vorschauen und Metadaten aktualisieren** erneuern.

Die Screenshots zeigen SqueezeMark 2.0.1 in Lightroom Classic mit einem [CC0-Test-DNG von RevelRaw](https://github.com/tellodaniel/revelraw-sample-raw-files). Das Teaserbild und das Dialogbanner wurden mit ImageGen erstellt.
