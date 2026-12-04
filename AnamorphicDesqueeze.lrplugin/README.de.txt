SqueezeMark 2.3.0 für Lightroom Classic (macOS und Windows)
Windows-Vorabversion

Installation und Update
1. AnamorphicDesqueeze.lrplugin entpacken und dauerhaft ablegen.
2. Lightroom Classic → Datei → Zusatzmodul-Manager → Hinzufügen.
   Beim Update den bisherigen Plug-in-Ordner ersetzen. Danach Lightroom
   Classic neu starten, damit das Wörterbuch geladen wird.
   Der gesamte Plug-in-Ordner wird benötigt.
   Die Oberfläche übernimmt die Sprache von Lightroom Classic. Für
   Deutsch stehen deutsche Texte bereit, sonst wird Englisch angezeigt.
3. ExifTool von https://exiftool.org/ installieren.
   macOS: brew install exiftool oder das offizielle macOS-Paket nutzen.
   SqueezeMark sucht in /usr/local/bin, /opt/homebrew/bin, /opt/local/bin
   und /usr/bin.
   Windows: das Windows-Paket entpacken und exiftool(-k).exe in
   exiftool.exe umbenennen. Die EXE und ihren Ordner exiftool_files
   gemeinsam im Unterordner ExifTool von AnamorphicDesqueeze.lrplugin
   ablegen. Alternativ funktioniert ein vorhandenes exiftool.exe im PATH.
   SqueezeMark verwendet das in Windows enthaltene Windows PowerShell.

Auswahl und Vorschau
1. In der Rasteransicht ein Foto oder mehrere Fotos mit demselben Faktor
   auswählen. Vor der direkten Bearbeitung gegebenenfalls aktuelle
   Katalogänderungen über Metadaten → Metadaten in Datei speichern ablegen,
   damit sie beim anschließenden Einlesen erhalten bleiben.
2. Bibliothek → Plug-in-Extras → SqueezeMark öffnen … wählen.
3. Marke und Objektiv wählen. „Quelle“ öffnet den Beleg zum Faktor.
   Faktor und Sensorachse lassen sich auch von Hand einstellen.
   Die Achse bezieht sich auf den Sensor vor der Drehung in Lightroom.
   Bei einem normalen Anamorphoten, den du mit der Kamera ins Hochformat
   drehst, bleibt die Achse horizontal auf dem Sensor.
   Eigene Presets lassen sich mit einem Namen speichern und löschen.
   Die Schaubilder der gängigen Faktoren zeigen die optische Korrektur.
4. Über Vorher / Nachher ein Bild aus der Auswahl ansehen. Die Vorschau
   nutzt einen lokal gerenderten Lightroom-JPEG und simuliert die
   Geometrie, einschließlich der Drehung im Katalog. Wenn Lightroom bei
   einem bereits korrigierten DNG noch das unentzerrte Bild anzeigt,
   wähle vor der Vorschau „Lightroom-Vorschau ist noch unentzerrt“.
5. Schreibmodus wählen und anwenden. Nach einer direkten Änderung
   Metadaten → Metadaten aus Datei lesen, um die Geometrie zu übernehmen.

Entwickler und Unterstützung
Der Info-Button im Hauptdialog öffnet das Entwicklerprofil, GitHub Sponsors,
den Objektivkatalog, die lokale Anleitung, ExifTool und die Adobe-Kameraliste.
https://github.com/andreasboehlerstudio/SqueezeMark/blob/main/LENSES.md
https://github.com/sponsors/andreasboehlerstudio

Schwebende Palette und Tastenkürzel
Bibliothek → Plug-in-Extras → SqueezeMark-Palette öffnen zeigt
ein separates Fenster. Seine Schaltflächen arbeiten jeweils mit der
aktuellen Lightroom-Auswahl. Das Fenster kann bei der Arbeit offen bleiben.
Für den direkten Aufruf per Tastatur unter macOS Systemeinstellungen →
Tastatur → Tastaturkurzbefehle → App-Tastaturkurzbefehle einen Eintrag
für Lightroom Classic anlegen. Den Menütitel exakt übernehmen, etwa
„SqueezeMark öffnen …“. Als freie Kombination kommt z. B. ⌃⌥⌘D infrage.
Für Rückgängig oder die Palette kann ein eigener Kurzbefehl gesetzt werden.
https://support.apple.com/de-de/guide/mac-help/mchlp2271/mac

Rückgängig
Die zuletzt ersetzte Skalierung wird pro DNG als kleine XMP-Angabe in
derselben Datei gespeichert. Beide Achsen werden als Brüche aufbewahrt.
Fehlte der Tag davor, wird er beim Rückgängig-Schritt wieder entfernt.
Rückgängig funktioniert für nach dem Update verarbeitete DNGs, auch wenn
sie umbenannt oder verschoben wurden. Jeder spätere tatsächliche
SqueezeMark-Schreibvorgang ersetzt den gespeicherten Schritt. Bei einem
extern geänderten Faktor meldet das Plug-in einen Konflikt.
Wenn eine Anwendung die benutzerdefinierten XMP-Daten entfernt, fehlt
der Schritt. Ein Foto-Backup wird nur auf Wunsch dauerhaft gespeichert.

Bearbeitungsmodi
• DNG direkt bearbeiten (Standard) speichert den Faktor in der
  vorhandenen Datei. Pfad und Katalogeintrag bleiben erhalten.
• DNG direkt bearbeiten und Backup behalten sichert die vorherige
  Datei neben dem Original, etwa Foto-Vor-Desqueeze.dng. Das Backup
  erscheint nicht als neuer Katalogeintrag.
• Entzerrte DNG-Kopie erstellen und importieren erzeugt einen neuen
  Katalogeintrag, etwa Foto-Desqueeze-1.5x.dng. Das Kamera-RAW bleibt
  unverändert. Bei einem Importfehler bleibt die Kopie auf der Platte.

Bei Namensgleichheit nummeriert das Plug-in Kopien und Backups.
ARW, CR3, NEF, RAF und andere proprietäre Kamera-RAWs benötigen den
DNG-Kopiermodus. Lightroom Classic übernimmt die Konvertierung aller
Kamera-RAWs, die diese Version lesen und in DNG exportieren kann.
Virtuelle Kopien und Dateien wie JPEG, TIFF oder Video werden übersprungen.
Andere Programme müssen DefaultScale auswerten, um die korrigierte
Geometrie anzuzeigen. Metadaten → DNG-Vorschauen und Metadaten
aktualisieren erneuert bei Bedarf die eingebettete JPEG-Vorschau.

Adobe-Kameraliste:
https://helpx.adobe.com/camera-raw/desktop/dng-and-file-formats/camera-raw-plug-supported-cameras.html
