# PhotoSlop 0.3.0

Kleiner lokaler Fotoeditor in [Blood 0.0.23](https://github.com/anomalyco/blood/releases/tag/v0.0.23).
Compiler und Pakete sind über `package.blood` und `package.lock` festgelegt.
Die App bearbeitet einzelne Fotos oder Serien und speichert nur neue Kopien.

## macOS (Apple Silicon)

Mit Xcode, Blood im PATH und Homebrew (Apple Silicon). Der Build bindet WebP und SharpYUV statisch ein:

```sh
brew install webp
export BLOOD_TOOLCHAIN=0.0.23
blood pkg fetch
make check
make app
open PhotoSlop.app
```

Neuere Blood-Versionen lehnen den Pin auf 0.0.23 ohne `BLOOD_TOOLCHAIN` ab. Die Variable
gilt auf allen Plattformen und bestätigt, dass du diesem Checkout vertraust.

Das Makefile wählt das zum aktiven Xcode passende SDK. Bei direkten Blood-Aufrufen
gegebenenfalls vorher `export SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"` setzen.
Das lokal signierte App-Bundle ist für die Entwicklung, nicht für die Verteilung gedacht.

## Bedienung

JPEG, PNG, WebP oder HEIC/HEIF auswählen. HEIC ist ein Eingabeformat und wird standardmäßig als JPEG exportiert. Unter macOS auch Dateien direkt
ins Fenster ziehen, **⌘V** für ein Bild oder kopierte Dateien verwenden und mit
**⌘C** das bearbeitete Bild in der eingestellten Ausgabegröße als PNG kopieren.
Die Bildzwischenablage unterstützt PNG-Daten bis 64 MiB. Bei aktiver Texteingabe
gelten die Befehle für den Text.

Mit Mausrad oder Trackpad über dem Foto zoomen. **1** zeigt einen Bildpixel pro
Bildschirmpixel, **0** passt das Bild ins Fenster ein. Im vergrößerten Bild mit
gedrückter Leertaste ziehen. In „Bild“ und „Ausgabe“ genügt Ziehen ohne Leertaste.
Der Zoom beeinflusst weder die Ausgabegröße noch den Rückgängig-Verlauf.

Die rechte Leiste bietet fünf Bereiche:

- **Bild:** Mit **A** automatisch optimieren oder Licht, Weißabgleich, Farbe
  und Schärfe anpassen. Die Pipette neben „Weißabgleich“ bestimmt Wärme und
  Tönung per Klick auf neutrales Grau. Das Symbol neben „Farbe“ schaltet
  Schwarzweiß ein und aus. Unter „Erweitert“ findest du Weißpunkt, Schwarzpunkt
  und Farbton. Ein gelber Punkt zeigt an, dass dort Werte geändert wurden.
  Ein Klick auf den geänderten Zahlenwert rechts über einer Skala setzt nur
  diesen Regler zurück.
- **Schnitt:** Mit **C** öffnen. Bei „Original“ direkt im Bild ein Rechteck aufziehen.
  Bei „Frei“ an den Ecken und Kanten ziehen, innen verschieben oder außerhalb
  einen neuen Rahmen aufziehen. Am runden Griff den Rahmen frei drehen oder
  „Rahmen drehen“ von −180° bis +180° einstellen. Falls eine Ecke über den Bildrand
  ragen würde, verkleinert sich der Rahmen proportional. Anders als „Gerade richten“
  dreht das nur den Ausschnitt. Mit **Fertig** oder **Enter** wechselst du zu
  „Bild“ und siehst den eingepassten Ausschnitt. **Esc** verwirft die Änderungen
  seit dem Öffnen von „Schnitt“ und kehrt zu „Bild“ zurück. Ein vorher bestätigter
  Zuschnitt bleibt erhalten. Mit **C** kannst du ihn jederzeit nachjustieren.
  Alternativ 1:1, 4:5, 16:9 oder 9:16 wählen und am Foto
  ziehen. **R** dreht um 90° nach rechts, **M** spiegelt horizontal.
  „Gerade richten“ korrigiert bis ±45°. Das Raster hilft beim Ausrichten.
  Das Bild wird automatisch so weit vergrößert, dass keine leeren Ecken bleiben.
- **Retusche:** Die fünf Werkzeuge stehen als Symbole in einer Reihe.
  Der Zauberradierer füllt kleine übermalte Stellen aus den Rändern
  des Strichs. Das ist keine generative KI. Für Muster und komplexe Hintergründe
  den Kopierstempel wählen: Erst die Quelle anklicken, dann am Ziel malen.
  Das Quellkreuz wandert mit dem Pinsel. Der Abstand bleibt über mehrere
  Striche hinweg gleich. **⌥-Klick** (Windows/Linux: **Alt-Klick**) oder
  „Neue Quelle wählen“ setzt die Quelle neu. Der Mosaikpinsel verpixelt Bildbereiche.
  Die Pinselgröße bezieht sich auf die kürzere Bildkante. Jeder Strich lässt sich
  einzeln rückgängig machen. Weichzeichnen glättet den bemalten Bereich. Für
  vertrauliche Informationen **Schwärzen** wählen und die ganze Stelle samt Rand
  übermalen: Die Kopie enthält dort ersetzte Pixel, keine ausblendbare Ebene.
  Das Original und die lokale Bearbeitung bleiben unverändert bzw. wiederherstellbar.
- **Markieren (T):** Die Werkzeugleiste zeigt beim Darüberfahren den Namen des Werkzeugs.
  Mit dem Textwerkzeug ins Foto klicken und direkt schreiben. Einen vorhandenen
  Text anklicken (mit dem Auswahlpfeil doppelklicken), um ihn zu bearbeiten.
  **Shift + Enter** fügt am Cursor eine neue Zeile ein. Am Griff mit den vier
  Pfeilen lässt sich der ganze Textblock schon beim Schreiben verschieben.
  **Enter** oder ein Klick daneben im Bild übernimmt den Text, **Esc** verwirft
  die Änderung. Danach kann man den Text direkt ziehen. Schriftfamilie (Sans, Serif oder Mono),
  Größe, Farbe und Hintergrund lassen sich rechts einstellen. Pfeile,
  Linien, Rechtecke, Ellipsen und Textmarker aufziehen. Mit **Shift** beim
  Ziehen werden Rechtecke zu Quadraten und Ellipsen zu Kreisen. Mit dem **Stift**
  unten rechts frei zeichnen. Farbe und Stärke lassen sich auch nachträglich
  ändern, jeder Strich einzeln rückgängig machen. Rechtecke und Ellipsen
  haben zunächst nur eine Kontur. Unter „Füllung“ lassen sich die Innenfarbe
  und ihre Deckkraft unabhängig von der Kontur einstellen. Mit dem Auswahlpfeil
  ein Element anklicken, um es zu ändern, oder ziehen, um es zu verschieben.
  Esc hebt die Auswahl auf, Entf oder „Element löschen“ entfernt sie. Alle Markierungen werden erst für die Ausgabe ins Bild gerendert.
- **Ausgabe:** „Originalgröße“ behält die Auflösung nach dem Zuschnitt und das
  Eingabeformat bei (JPEG-Qualität 95, kein Größenlimit). „Website“ begrenzt die
  lange Kante auf 1.920 px, „Social Media“ auf 1.080 px und „E-Mail“ auf 1.600 px
  bei höchstens 500 KB (JPEG). Diese Vorgaben vergrößern kleine Fotos nicht.
  Für exakte Pixelmaße Breite oder Höhe eingeben. Die andere Seite folgt dem
  Seitenverhältnis des Ausschnitts. Bei gelöster Sperre sind unterschiedliche
  Proportionen möglich. Direkte Eingaben können auch vergrößern (max. 32 MP).
  Manuelle Anpassungen wechseln zu „Benutzerdefiniert“. Bei JPEG zwischen
  **Qualität** und **Zielgröße** (200 KB, 500 KB, 1 MB oder 2 MB)
  wechseln. Bei „Zielgröße“ passt die App die Qualität automatisch an.
  Ist das Limit selbst bei minimaler Qualität nicht erreichbar, die Kantenlänge reduzieren.
  WebP bietet einen eigenen Qualitätsregler und unterstützt Transparenz.
  Unter „Benutzerdefiniert“ skaliert „Skalierung“ jeden Ausschnitt proportional
  auf 1–200 %. „Größe merken“ speichert bis zu zwölf eigene Größenvorgaben lokal.
  Die Exportvorschau startet bei 1:1 und dekodiert genau die berechneten Bytes.
  Bis zum nächsten Ergebnis bleibt beim Ändern der Qualität das letzte Bild stehen.

Die Leiste unten vergleicht **Original → Ergebnis** anhand der Pixelmaße und der
tatsächlich berechneten Dateigröße (1 KB = 1.000 Bytes). Bei gleicher Auflösung
kann ein JPEG durch die neue Kodierung größer oder kleiner werden. **V** wechselt zwischen Original und Bearbeitung.
**⌘Z** macht rückgängig, **⇧⌘Z** wiederholt und **⌘0** setzt alle Einstellungen zurück.
**⌘1/2/3/4/5** öffnet Bild, Schnitt, Ausgabe, Retusche bzw. Markieren. **⌘O** öffnet die Dateiauswahl,
**Exportieren (⌘S)** schreibt das aktuelle Foto als neue Datei.
Außerhalb von macOS Strg statt ⌘ verwenden. Unter Linux siehe unten.

Auch nach einer Systemrückfrage zum Ersetzen werden bestehende Dateien nicht überschrieben.

## Sitzung und Wiederherstellung

Vor dem Schließen oder Ersetzen einer bearbeiteten Serie fragt die App nach,
wenn Änderungen nicht exportiert wurden. Beim Beenden kann man die Sitzung
behalten. Beim nächsten Start lässt sie sich samt Auswahl, Bearbeitungen und
Verlauf wiederherstellen. Dafür müssen die Originale am selben Ort liegen.
Dateibasierte Änderungen werden nach einer kurzen Pause automatisch lokal
gesichert. Ein eingefügtes Bild wird nur über „Sitzung behalten“ auf die
Festplatte geschrieben. Die Sicherung enthält dann auch das unbearbeitete PNG.
Bei mehreren Instanzen hat nur die erste Zugriff auf die Sitzung.

Ablage: unter macOS `~/Library/Application Support/PhotoSlop`, unter Windows
`%LOCALAPPDATA%/PhotoSlop`, unter Linux `~/.local/state/photoslop`.

## Übersicht und Vollbild

Mehrere Fotos starten in der Übersicht mit bis zu zwölf Vorschaubildern pro Seite.
Im Editor und im Vollbild öffnet **G** oder das Raster-Symbol die Übersicht.

- **Pfeiltasten** bewegen die Auswahl. **Bild auf/ab** wechselt die Seite,
  **Pos1/Ende** springt zum ersten oder letzten Bild.
- **⌘-Klick** (Strg-Klick) oder **Leertaste** markiert einzelne Bilder,
  **Shift-Klick** einen Bereich, **⌘A** alle. **Esc** hebt die Auswahl auf.
  Auch im Vollbild markiert die Leertaste das aktuelle Foto. Eine vorhandene
  Auswahl begrenzt Serienoptimierung, Look-Übertragung und Serienexport.
  Ohne Auswahl betreffen Serienaktionen alle Fotos. Der normale Exportbutton
  bleibt immer für das geöffnete Foto zuständig.
- Ein Klick auf eine Kachel oder **Eingabe** öffnet das Foto zum Bearbeiten.
  **← / →** wechseln direkt zwischen den Fotos, auch im Vollbild.
- **F** oder **F11** öffnet das ausgewählte Foto im Vollbild. **Esc** kehrt
  zur vorherigen Ansicht zurück, **Eingabe** direkt in die Bearbeitung.
  In der Übersicht führt **Esc** zurück zum zuletzt geöffneten Foto.

## Zehn Fotos auf einmal

1. Im Öffnen-Dialog alle zehn Dateien auswählen oder mehrere Pfade im Terminal übergeben.
   Ein Foto öffnen. Die Bearbeitungen und der Rückgängig-Verlauf bleiben pro Foto erhalten.
2. Unter dem Foto **Serie** öffnen und eine Aktion auswählen:
   - **Jedes Foto optimieren** berechnet Belichtung und Kontrast für jedes Foto
     separat und setzt die Dynamik auf +12.
   - **Look auf alle übertragen** übernimmt die Regler unter „Bild“ vom aktuellen
     Foto für die anderen Fotos. Bildinhalt, Zuschnitt, Drehung, Retusche
     und Markierungen bleiben pro Foto erhalten. Beide Aktionen ändern nur die Bearbeitung, nicht die Dateien.
3. Am aktuell angezeigten Foto unter **Ausgabe** Format, Größe, Qualität oder Limit wählen.
   **Exportieren** speichert nur dieses Foto. Für die gesamte Serie den Pfeil rechts
   im Button und **Alle exportieren** wählen. Dann gelten diese Vorgaben für alle. Mit dem
   Dateiformat „Original“ bleiben JPEG, PNG und WebP erhalten; HEIC wird zu JPEG. Zielordner
   wählen (Linux: neben den Originalen). Bei Namenskollisionen werden Kopien nummeriert.
   Nicht lesbare Bilder und unerreichbare Größenlimits zählen als Fehler; die Serie läuft weiter.
   **Anhalten** stoppt nach dem laufenden Foto. Fertige Kopien bleiben erhalten.

Die Serie lädt die Originale bei Bedarf neu. Dateien während der Bearbeitung
nicht verschieben oder ersetzen.

## Terminal

```sh
./photoslop foto.png bild2.jpg bild3.jpg
./photoslop --export foto.png kopie.jpg 0.4
```

Der zweite Aufruf exportiert ohne Fenster in voller Auflösung und protokolliert
die Zeiten in Mikrosekunden. Die Zielendung (.jpg, .jpeg, .webp oder .png) bestimmt das Format. Der letzte Parameter ist die Belichtung
in EV (−2 bis +2, Standard 0). Für jeden Lauf einen neuen Zielpfad wählen.

## Grenzen

- JPEG, PNG, WebP und HEIC bis 32 Megapixel und 128 MB. JPEG-EXIF-Ausrichtung wird beim Öffnen angewendet. Keine ICC-Konvertierung.
  Die Kopie enthält keine ursprünglichen Metadaten. PNG und WebP erhalten Transparenz,
  JPEG verwendet einen weißen Hintergrund und 4:2:0-Farbunterabtastung.
- Die schnelle Vorschau nutzt maximal 1.280 Pixel an der langen Kante. Beim
  Zoomen lädt die App die volle Auflösung im Hintergrund nach. Nur die Exportvorschau
  zeigt die tatsächlichen Kompressionsartefakte. Die Kopie wird im Hintergrund aus dem Original berechnet,
  nicht aus der Vorschau. Öffnen und Schreiben laufen synchron.

## Linux (vor 0.3.0 getestet: Ubuntu 24.04 ARM64)

`make build` verwendet Bloods IR-Bootstrap und LLD: Der direkte Build mit 0.0.23
weist die Inline-Assembly für die Bibliotheksliste von `pkg/ui` zurück.
Neu für 0.3.0: libwebp-dev, libheif-dev mit HEVC-Decoder und libcairo2-dev.
Für den zuvor getesteten Aufbau: Make, Clang 19, LLD 19, Vulkan-Treiber, Fontconfig,
FreeType, HarfBuzz, Wayland, XCB und xkbcommon inklusive Entwicklungsdateien.
Die Header und die dynamische Bibliothek von
[wgpu-native 29.0.1.1](https://github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1)
liegen unter `/usr/local/include/webgpu` und `/usr/local/lib` (danach `ldconfig`).

Mit `./photoslop foto.jpg` starten. Native Dateidialoge, Datei-Drop und Bildzwischenablage sind unter Linux in dieser
Version nicht angebunden:
Die GUI speichert neben dem Original als `foto-photoslop.jpg`. Für freie Zielpfade
den CLI-Export verwenden. Getestet wurden der Export und der Fensterstart unter Xvfb,
nicht die interaktive Bedienung auf einem Linux-Desktop.

## Windows x64 (noch nicht ausgeführt)

Die Windows-Anbindung für Datei-Drop und die Bildzwischenablage ist noch
nicht auf Windows getestet. Der native Build braucht das Windows SDK und eine
MSVC-Linkumgebung, außerdem die Entwicklungsdateien von libwebp und libheif (inkl. HEVC-Decoder).
Mit der [Windows-Toolchain](https://github.com/anomalyco/blood/blob/v0.0.23/docs/windows-bootstrap.md)
dann `blood pkg fetch`, `blood test` und `blood build --release -o photoslop.exe`
ausführen und Fenster, Dateidialoge und Export prüfen.

## Lizenz

[MIT](LICENSE)
