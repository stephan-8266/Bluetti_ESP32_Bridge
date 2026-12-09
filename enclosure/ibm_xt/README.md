# Retro-PC-Gehäuse (Stil IBM PC/XT + Monitor) für 2.4" TFT 320×240

![Vorschau](preview.png)

Parametrisches OpenSCAD-Modell (`ibm_xt.scad`), fertige STLs in `stl/`.

## Teile

| Datei | Druckausrichtung | Hinweis |
|---|---|---|
| `monitor_bezel.stl` | Front auf dem Druckbett | Displayrahmen mit Platinentasche |
| `monitor_housing.stl` | Rückseite auf dem Druckbett | Steckrand + Andrucklaschen halten das Display |
| `case_body.stl` | Deckel auf dem Druckbett | Platz für ESP32, USB-Ausschnitt hinten |
| `case_bottom.stl` | flach | 4× Schraube M2.5 (Blechschraube) bzw. M2 selbstschneidend |
| `keyboard.stl` | flach | nur Deko |

Keine Stützstrukturen nötig. 0,2 mm Schicht, 3 Wände.

## Maße

- Monitor: 92 × 82 × 75 mm, Rechner: 120 × 100 × 34 mm
- Display-Standard: Modul MSP2402 (ILI9341), Platine 77,2 × 42,7 mm, Active Area 48,96 × 36,72 mm

## Vor dem Druck am eigenen Display messen

In `ibm_xt.scad` oben anpassen:

- `lcd_pcb_w`, `lcd_pcb_h` – Platinenmaße
- `lcd_aa_dx`, `lcd_aa_dy` – Versatz der sichtbaren Fläche zur Platinenmitte (Standard 0 = mittig; bei vielen Modulen sitzt das Glas nicht mittig)
- `lcd_front_th` – Glasvorderseite bis Platinenrückseite (Standard 4,2 mm)

## Montage

1. Display mit dem Glas nach vorn in die Tasche des Frontrahmens legen.
2. Rückteil einstecken – die Laschen drücken die Platine an. Bei Bedarf mit etwas Kleber fixieren.
3. Kabel durch das Loch unten im Monitor und oben im Rechner führen (Ø 10 mm).
4. ESP32 im Rechner mit doppelseitigem Klebeband befestigen, Bodenplatte verschrauben.

## STLs neu erzeugen

```sh
for p in monitor_bezel monitor_housing case_body case_bottom keyboard; do
  openscad -o stl/$p.stl -D "part=\"$p\"" ibm_xt.scad
done
```
