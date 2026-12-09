// ============================================================================
//  Retro-PC-Gehaeuse im Stil eines IBM PC/XT (5160) mit Monitor (5151)
//  fuer ein 2.4" TFT 320x240 (z.B. ILI9341 SPI-Modul) + ESP32 im Rechner.
//
//  Teile (Variable "part" setzen oder per Kommandozeile -D part=\"...\"):
//    "assembly"        - Gesamtansicht (nicht drucken)
//    "monitor_bezel"   - Monitor-Front (Display-Rahmen), Front nach unten drucken
//    "monitor_housing" - Monitor-Rueckteil, Rueckseite nach unten drucken
//    "case_body"       - Rechnergehaeuse, Deckel nach unten drucken
//    "case_bottom"     - Bodenplatte
//    "keyboard"        - Tastatur (Deko)
//
//  Alle Masse in mm. Display-Masse VOR dem Druck am eigenen Modul nachmessen!
// ============================================================================

part = "assembly";

// ---------------------------------------------------------------- Display ---
// Standardwerte: 2.4" SPI-Modul MSP2402 (ILI9341), Landscape.
lcd_pcb_w      = 77.2;   // Platinenlaenge (lange Seite)
lcd_pcb_h      = 42.7;   // Platinenbreite (kurze Seite)
lcd_aa_w       = 48.96;  // sichtbare Flaeche (Active Area) Breite
lcd_aa_h       = 36.72;  // sichtbare Flaeche Hoehe
lcd_aa_dx      = 0;      // Versatz Mitte Active Area zu Mitte Platine (X, + = rechts von vorn gesehen)
lcd_aa_dy      = 0;      // Versatz Mitte Active Area zu Mitte Platine (Z, + = oben)
lcd_front_th   = 4.2;    // Glas + Platine: Vorderkante Glas bis Rueckseite Platine
lcd_clear      = 0.3;    // Spiel rund um die Platine
win_extra      = 0.4;    // Fenster etwas groesser als Active Area

// ---------------------------------------------------------------- Monitor ---
mon_w      = 92;     // Breite Front
mon_h      = 82;     // Hoehe Front
mon_d      = 75;     // Gesamttiefe
bez_d      = 12;     // Tiefe Frontrahmen
mon_back_w = 66;     // Breite Rueckseite (Verjuengung Roehrengehaeuse)
mon_back_h = 60;     // Hoehe Rueckseite
wall       = 2.4;    // Wandstaerke
front_th   = 3;      // Staerke Frontplatte
mon_r      = 4;      // Eckenradius Front
scr_z      = 46;     // Hoehe Bildmitte ueber Unterkante Monitor
lip_d      = 4;      // Tiefe Steckrand
lip_th     = 1.6;    // Staerke Steckrand
fit        = 0.15;   // Passungsspiel Steckrand (pro Seite)
cable_d    = 10;     // Kabeldurchfuehrung Monitor -> Rechner
cable_y    = 50;     // Position Kabelloch ab Monitorfront

// ------------------------------------------------------------------ Case ----
case_w     = 120;
case_d     = 100;
case_h     = 34;
case_wall  = 2;
case_r     = 1.5;
mon_pos_y  = 12;     // Abstand Monitorfront zu Gehaeusefront
bottom_th  = 2;
screw_d    = 2.0;    // Kernloch fuer M2.5 Blechschraube / M2 selbstschneidend
screw_clear= 2.8;    // Durchgang in Bodenplatte
boss_d     = 6.5;
usb_w      = 13;     // USB-Ausschnitt hinten (Stromversorgung ESP32)
usb_h      = 8;
usb_x      = -30;    // Position USB-Ausschnitt (X, von vorn gesehen)
usb_z      = 8;      // Mitte USB-Ausschnitt ueber Unterkante

// ------------------------------------------------------------- Keyboard ----
kb_u       = 4.4;    // Tastenraster
kb_key     = 3.6;    // Tastenkappe
kb_front_h = 4;
kb_back_h  = 8;

$fn = 48;
e = 0.01;

// ============================================================== Helpers =====
// 2D-Rechteck mit runden Ecken, X zentriert, Y von 0..h
module rrect(w, h, r) {
    translate([-w/2, 0]) offset(r) offset(-r) square([w, h]);
}
// Platte in XZ-Ebene, von y0 nach y0+d
module slab(w, h, d, r, y0 = 0, z0 = 0) {
    translate([0, y0 + d, z0]) rotate([90, 0, 0])
        linear_extrude(d) rrect(w, h, max(r, e));
}
// zentrierter Quader in XZ (Fenster etc.)
module xz_box(w, h, d, x, z, y0) {
    translate([x - w/2, y0, z - h/2]) cube([w, d, h]);
}

// Position der Platinenmitte (Monitor-Koordinaten)
pcb_x = -lcd_aa_dx;
pcb_z = scr_z - lcd_aa_dy;
win_w = lcd_aa_w + win_extra;
win_h = lcd_aa_h + win_extra;

// ======================================================= Monitor bezel ======
module monitor_bezel() {
    pw = lcd_pcb_w + 2*lcd_clear;
    ph = lcd_pcb_h + 2*lcd_clear;
    difference() {
        union() {
            difference() {
                slab(mon_w, mon_h, bez_d, mon_r);
                // Innenraum
                slab(mon_w - 2*wall, mon_h - 2*wall, bez_d, mon_r - wall/2,
                     y0 = front_th, z0 = wall);
            }
            // Positionierrippen (Ecken) fuer die Platine
            rib_h = lcd_front_th;
            for (sx = [-1, 1], sz = [-1, 1]) {
                cx = pcb_x + sx * (pw/2 + 0.6);
                cz = pcb_z + sz * (ph/2 + 0.6);
                // Schenkel horizontal
                translate([sx > 0 ? cx - 8 : cx - 0.6, front_th - e, cz - 0.6])
                    cube([8.6, rib_h, 1.2]);
                // Schenkel vertikal
                translate([cx - 0.6, front_th - e, sz > 0 ? cz - 8 : cz - 0.6])
                    cube([1.2, rib_h, 8.6]);
            }
        }
        // Bildfenster mit Fase (45 Grad, druckbar mit Front nach unten)
        hull() {
            xz_box(win_w + 2*front_th, win_h + 2*front_th, e, 0, scr_z, -e);
            xz_box(win_w, win_h, e, 0, scr_z, front_th - 1);
        }
        xz_box(win_w, win_h, front_th + 2, 0, scr_z, -1);
        // Platinentasche: Rippen duerfen nicht in die Platine ragen
        xz_box(pw, ph, bez_d, pcb_x, pcb_z, front_th);
        // Bedienknoepfe (vertieft) unten rechts
        for (x = [mon_w/2 - 12, mon_w/2 - 22])
            translate([x, -e, 11]) rotate([-90, 0, 0])
                difference() {
                    cylinder(d = 6.5, h = 0.8);
                    cylinder(d = 4.5, h = 2);
                }
        // Typenschild-Vertiefung unten links
        xz_box(16, 4, 0.6, -mon_w/2 + 16, 11, -e);
    }
}

// ===================================================== Monitor housing ======
module housing_outer() {
    hull() {
        slab(mon_w, mon_h, e, mon_r, y0 = bez_d);
        slab(mon_back_w, mon_back_h, e, mon_r, y0 = mon_d - e);
    }
}
module housing_inner() {
    hull() {
        slab(mon_w - 2*wall, mon_h - 2*wall, e, mon_r - wall/2,
             y0 = bez_d - e, z0 = wall);
        slab(mon_back_w - 2*wall, mon_back_h - 2*wall, e, mon_r - wall/2,
             y0 = mon_d - wall, z0 = wall);
    }
}

module monitor_housing() {
    lw = mon_w - 2*wall - 2*fit;
    lh = mon_h - 2*wall - 2*fit;
    li_w = lw - 2*lip_th;
    li_h = lh - 2*lip_th;
    pw = lcd_pcb_w + 2*lcd_clear;
    ph = lcd_pcb_h + 2*lcd_clear;
    tab_y0 = front_th + lcd_front_th;   // Andruckflaeche auf Platinenrueckseite
    difference() {
        union() {
            difference() { housing_outer(); housing_inner(); }
            // Verbindungsring
            intersection() {
                housing_outer();
                difference() {
                    slab(mon_w, mon_h, 1.5, mon_r, y0 = bez_d);
                    slab(li_w, li_h, 3, 1, y0 = bez_d - 1, z0 = (mon_h - li_h)/2);
                }
            }
            // Steckrand (greift in den Frontrahmen)
            difference() {
                slab(lw, lh, lip_d + e, 1.5, y0 = bez_d - lip_d, z0 = (mon_h - lh)/2);
                slab(li_w, li_h, lip_d + 1, 1, y0 = bez_d - lip_d - 0.5,
                     z0 = (mon_h - li_h)/2);
            }
            // Andrucklaschen oben und unten: halten die Platine in der Tasche
            for (sz = [-1, 1]) {
                z_edge = (sz > 0) ? (mon_h + li_h)/2 : (mon_h - li_h)/2;
                z_pcb  = pcb_z + sz * (ph/2 - 3);
                translate([pcb_x - 12, tab_y0, min(z_edge, z_pcb) - (sz > 0 ? 0 : 0)])
                    cube([24, bez_d + 1.5 - tab_y0, abs(z_edge - z_pcb) + (sz > 0 ? 0.8 : 0.8)]);
            }
        }
        // Kabeldurchfuehrung unten
        translate([0, cable_y, -1]) cylinder(d = cable_d, h = wall + 2);
        // Lueftungsschlitze Rueckseite
        for (i = [0:5])
            xz_box(mon_back_w - 24, 2, wall + 2, 0, 18 + i*5, mon_d - wall - 1);
        // seitliche Lueftungsschlitze
        for (sx = [-1, 1], i = [0:4])
            translate([sx * (mon_w/2 - 6), bez_d + 18 + i*6, 30])
                cube([30, 2.5, 30], center = true);
    }
}

// ============================================================= Case body ====
boss_pos = [for (sx = [-1, 1], sy = [0, 1])
            [sx * (case_w/2 - case_wall - boss_d/2 + 0.5),
             sy ? case_d - case_wall - boss_d/2 + 0.5 : case_wall + boss_d/2 - 0.5]];

module case_shell() {
    translate([-case_w/2, 0, 0])
        hull() for (x = [case_r, case_w - case_r], y = [case_r, case_d - case_r])
            translate([x, y, 0]) cylinder(r = case_r, h = case_h);
}

module case_body() {
    difference() {
        union() {
            difference() {
                case_shell();
                translate([-case_w/2 + case_wall, case_wall, -1])
                    cube([case_w - 2*case_wall, case_d - 2*case_wall, case_h - case_wall + 1]);
            }
            // Schraubdome
            for (p = boss_pos) translate([p[0], p[1], bottom_th]) cylinder(d = boss_d, h = case_h - bottom_th);
        }
        for (p = boss_pos) translate([p[0], p[1], -1]) cylinder(d = screw_d, h = case_h - 2);
        // Kabeldurchfuehrung oben (unter dem Monitor)
        translate([0, mon_pos_y + cable_y, case_h - case_wall - 1])
            cylinder(d = cable_d, h = case_wall + 2);
        // USB hinten
        translate([usb_x - usb_w/2, case_d - case_wall - 1, usb_z - usb_h/2])
            cube([usb_w, case_wall + 2, usb_h]);

        // ---- Frontdetails ----
        // links: Typenschild + Lueftungsschlitze
        translate([-case_w/2 + 8, -e, case_h - 12]) cube([22, 0.8, 6]);
        for (i = [0:11])
            translate([-case_w/2 + 8 + i*4, -e, 5]) cube([1.6, 0.8, 14]);
        // rechts: zwei Laufwerksschaechte
        for (i = [0, 1]) {
            bx = 4 + i * 27;
            translate([bx, -e, 3]) cube([25, 1, case_h - 6]);
            // Diskettenschlitz
            translate([bx + 3, -e, case_h/2 - 0.8]) cube([19, 2, 1.6]);
            // Verriegelungshebel
            translate([bx + 10.5, -e, case_h/2 + 2]) cube([4, 1.8, 6]);
        }
    }
}

module case_bottom() {
    difference() {
        translate([-case_w/2 + case_wall + 0.2, case_wall + 0.2, 0])
            cube([case_w - 2*case_wall - 0.4, case_d - 2*case_wall - 0.4, bottom_th]);
        for (p = boss_pos) translate([p[0], p[1], -1]) {
            cylinder(d = screw_clear, h = bottom_th + 2);
            cylinder(d1 = 5.5, d2 = screw_clear, h = 1.4);  // Senkung
        }
    }
}

// ============================================================== Keyboard ====
kb_rows_main = [
    concat([for (i = [0:12]) 1], [2]),
    concat([1.5], [for (i = [0:11]) 1], [1.5]),
    concat([1.75], [for (i = [0:10]) 1], [2.25]),
    concat([2.25], [for (i = [0:9]) 1], [1.75, 1]),
    [2, 11, 2]
];
kb_rows_num = [[1,1,1,1],[1,1,1,1],[1,1,1,1],[1,1,1,1],[2,2]];

function sumv(v, n) = n <= 0 ? 0 : v[n-1] + sumv(v, n-1);

kb_w = (2 + 15 + 4) * kb_u + 2 * 0.6 * kb_u + 8;
kb_dpt = 5 * kb_u + 10;

module key_row(widths, x0, y0, z0) {
    for (i = [0:len(widths)-1])
        translate([x0 + sumv(widths, i) * kb_u + (kb_u - kb_key)/2, y0, z0])
            cube([widths[i] * kb_u - (kb_u - kb_key), kb_key, 1.6]);
}

module keyboard() {
    slope = atan((kb_back_h - kb_front_h) / kb_dpt);
    // Grundkoerper (Keil)
    rotate([90, 0, 90]) translate([0, 0, -kb_w/2])
        linear_extrude(kb_w)
            polygon([[0,0],[kb_dpt,0],[kb_dpt,kb_back_h],[0,kb_front_h]]);
    // Tasten auf der geneigten Flaeche
    translate([0, 0, kb_front_h]) rotate([slope, 0, 0]) {
        x0 = -kb_w/2 + 4;
        for (r = [0:4]) {
            y = 5 + (4 - r) * kb_u;
            // Funktionstasten-Block (2 Spalten)
            key_row([1, 1], x0, y, -0.4);
            key_row(kb_rows_main[r], x0 + 2.6 * kb_u, y, -0.4);
            key_row(kb_rows_num[r],  x0 + 18.2 * kb_u, y, -0.4);
        }
    }
}

// ============================================================ Assembly ======
module monitor_assembly() {
    color("Ivory") monitor_bezel();
    color("Beige") monitor_housing();
    // Display-Platzhalter
    color("DimGray") xz_box(lcd_pcb_w, lcd_pcb_h, 1.6, pcb_x, pcb_z, front_th + 2.6);
    color("Black") xz_box(lcd_aa_w, lcd_aa_h, 2.4, 0, scr_z, front_th + 0.1);
}

module assembly() {
    color("Beige") case_body();
    color("Tan") case_bottom();
    translate([0, mon_pos_y, case_h + 0.01]) monitor_assembly();
    color("Ivory") translate([0, -kb_dpt - 15, 0]) keyboard();
}

// ============================================================ Ausgabe =======
if (part == "assembly")            assembly();
else if (part == "monitor_bezel")  rotate([90, 0, 0]) monitor_bezel();
else if (part == "monitor_housing")translate([0, 0, mon_d]) rotate([-90, 0, 0]) monitor_housing();
else if (part == "case_body")      translate([0, 0, case_h]) rotate([180, 0, 0]) case_body();
else if (part == "case_bottom")    case_bottom();
else if (part == "keyboard")       keyboard();
