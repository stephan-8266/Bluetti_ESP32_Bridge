# Maßstabsmodell IBM PC/XT 5160 + Monitor 5151 (1:4,5) für 2.4" TFT 320×240

![Vorschau](preview.png)

Parametrisches OpenSCAD-Modell (`ibm_xt.scad`), STLs in `stl/`.

## Maßstab

| | Original | Modell 1:4,5 |
|---|---|---|
| Case IBM 5160 | 500 × 140 × 410 mm | 111,1 × 31,1 × 91,1 mm |
| Monitor IBM 5151 | 380 × 280 × 350 mm | 84,4 × 62,2 × 77,8 mm |
| Bildfläche (11,5" 4:3) | 234 × 175 mm | 52,0 × 38,9 mm |

1:4,5 ist der größte Maßstab, bei dem die Displayplatine (77,2 mm) in den Monitor passt.
Die Active Area des Displays (48,96 × 36,72 mm) füllt das Bildfenster fast vollständig.
Der Maßstab ist über `scale_div` änderbar.

Außenmaße und Schachtmaße (5,25" volle Höhe: 146 × 82,5 mm) entsprechen dem Original.
Verjüngung der Monitor-Rückseite, Bildhöhe und Lage der Frontdetails sind nach Fotos angenähert.

## Teile

| Datei | Druckausrichtung |
|---|---|
| `monitor_front.stl` | Front auf dem Druckbett |
| `monitor_housing.stl` | Rückseite auf dem Druckbett |
| `case_body.stl` | Deckel auf dem Druckbett |
| `case_bottom.stl` | flach, 4× Blechschraube M2,5 |

Keine Stützstrukturen nötig.

## Vor dem Druck am Display messen

Standardwerte: Modul MSP2402 (ILI9341), Platine 77,2 × 42,7 mm.
In `ibm_xt.scad` anpassen:

- `lcd_pcb_w`, `lcd_pcb_h` – Platinenmaße
- `lcd_aa_dx`, `lcd_aa_dy` – Versatz der sichtbaren Fläche zur Platinenmitte (Standard 0)
- `lcd_front_th` – Glasvorderseite bis Platinenrückseite (Standard 4,2 mm)

Passt die Platine nicht, bricht OpenSCAD mit einer Meldung ab.

## Montage

1. Display mit dem Glas nach vorn in die Frontplatte legen.
2. Frontplatte in das Monitorgehäuse drücken (Klemmsitz). Die Auflagen im Gehäuse halten die Platine von hinten.
3. Kabel durch die Löcher (Ø 8 mm) im Monitorboden und im Case-Deckel führen.
4. ESP32 im Case befestigen, USB-Ausschnitt hinten, Bodenplatte verschrauben.

## STLs neu erzeugen

```sh
for p in monitor_front monitor_housing case_body case_bottom; do
  openscad -o stl/$p.stl -D "part=\"$p\"" ibm_xt.scad
done
```
