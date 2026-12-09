# Maßstabsmodell IBM PC/XT 5160 + Monitor 5151 (1:4), zweifarbig, für 2.4" TFT 320×240

![Vorschau](preview.png)

Parametrisches OpenSCAD-Modell (`ibm_xt.scad`), STLs in `stl/`.

## Maße

| | Original | Modell 1:4 |
|---|---|---|
| Case IBM 5160 | 500 × 140 × 410 mm | 125 × 35 × 102,5 mm |
| Monitor IBM 5151 | 380 × 280 × 350 mm | 95 × 70 × 87,5 mm |
| Rahmen links/rechts, oben, unten | 33, 29, 20 mm | 8,3, 7,3, 5 mm |
| Rahmenausschnitt Monitor | 314 × 231 mm | 78,5 × 57,8 mm |
| Bildröhre (dunkle Fläche) | 254 × 187 mm | 63,5 × 46,8 mm |
| Laufwerksschacht 5,25" | 146 × 82,5 mm | 36,5 × 20,6 mm |

Außenmaße: Herstellerangaben (Quellen unten).
Rahmenbreiten, Bildröhre, Bedienstreifen, Regler sowie Lage von Typenschild und Lüftung am Case:
aus Foto vermessen, mit der Gehäusebreite als Referenz.
Verjüngung der Monitor-Rückseite: nach Foto angenähert.

Das Display (Active Area 48,96 × 36,72 mm) sitzt mittig in der schwarzen Bildröhre.

## Teile

**Weiß** (`stl/weiss/`)

| Datei | Druckausrichtung |
|---|---|
| `monitor_bezel.stl` | Front unten |
| `monitor_panel.stl` | Front unten |
| `monitor_housing.stl` | Rückseite unten |
| `case_body.stl` | Deckel unten |
| `case_bottom.stl` | flach |

**Schwarz** (`stl/schwarz/`) – einzeln drucken und einkleben

| Datei | Inhalt |
|---|---|
| `monitor_crt.stl` | Bildröhre mit Displayfenster, wird von hinten ins Panel gesetzt |
| `monitor_knobs.stl` | 3 Regler, in die Bohrungen im Panel stecken |
| `case_drives.stl` | 2 Laufwerksblenden, in die Taschen der Case-Front kleben |

**Mehrfarbdruck** (`stl/mehrfarbig/`, z. B. AMS/MMU): Paare mit identischen Koordinaten.
Beide Dateien eines Paares als ein Objekt mit zwei Teilen laden.

- `panel_white.stl` + `panel_black.stl`
- `case_white.stl` + `case_black.stl`

Keine Stützstrukturen nötig.

## Vor dem Druck am Display messen

Standardwerte: Modul MSP2402 (ILI9341), Platine 77,2 × 42,7 mm.

- `lcd_pcb_w`, `lcd_pcb_h` – Platinenmaße
- `lcd_aa_dx`, `lcd_aa_dy` – Versatz der Active Area zur Platinenmitte (Standard 0)
- `lcd_front_th` – Glasvorderseite bis Platinenrückseite (Standard 4,2 mm)

Passt die Platine nicht, bricht OpenSCAD mit einer Meldung ab.

## Montage

1. Schwarze Bildröhre von hinten in das Panel setzen, Regler einstecken.
2. Panel von hinten in den Rahmen legen.
3. Display mit dem Glas nach vorn auf die Bildröhre legen.
4. Monitorgehäuse aufstecken. Die Rampen innen drücken die Platine an.
5. Kabel durch die Löcher (Ø 8 mm) in Monitorboden und Case-Deckel.
6. Laufwerksblenden einkleben, ESP32 einbauen, Bodenplatte mit 4× M2,5 verschrauben.

## STLs neu erzeugen

```sh
for p in monitor_bezel monitor_panel monitor_housing case_body case_bottom; do
  openscad -o stl/weiss/$p.stl -D "part=\"$p\"" ibm_xt.scad; done
for p in monitor_crt monitor_knobs case_drives; do
  openscad -o stl/schwarz/$p.stl -D "part=\"$p\"" ibm_xt.scad; done
for p in panel_white panel_black case_white case_black; do
  openscad -o stl/mehrfarbig/$p.stl -D "part=\"mc_$p\"" ibm_xt.scad; done
```

## Quellen

- IBM 5151: https://en.wikipedia.org/wiki/IBM_5151, https://radiomuseum.org/r/ibm_monochrome_monitor_5151.html
- IBM 5160: https://en.wikipedia.org/wiki/IBM_Personal_Computer_XT
- MSP2402: https://www.lcdwiki.com/res/MSP2402/2.4inch_SPI_Module_MSP2402_User_Manual_EN.pdf
