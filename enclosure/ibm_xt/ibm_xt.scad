// ============================================================================
//  Massstabsmodell IBM PC/XT 5160 (Case) + IBM 5151 (Monitor)
//  fuer ein 2.4" TFT 320x240 (z.B. ILI9341 SPI-Modul MSP2402) + ESP32 im Case.
//
//  Originalmasse (mm):
//    IBM 5160 System Unit : 500 B x 140 H x 410 T
//    IBM 5151 Monitor     : 380 B x 280 H x 350 T, Bildroehre 11.5" (4:3)
//  Massstab 1:4.5 = groesster Massstab, bei dem die Displayplatine (77.2 mm)
//  noch in den Monitor passt.
//
//  Teile (Variable "part" setzen oder -D part=\"...\"):
//    "assembly"        - Gesamtansicht (nicht drucken)
//    "monitor_front"   - Frontplatte mit Bildfenster, Front nach unten drucken
//    "monitor_housing" - Monitorgehaeuse, Rueckseite nach unten drucken
//    "case_body"       - Case, Deckel nach unten drucken
//    "case_bottom"     - Bodenplatte
// ============================================================================

part = "assembly";

scale_div = 4.5;                 // Massstab 1:scale_div
function S(mm) = mm / scale_div; // Originalmass -> Modellmass

// ---------------------------------------------------------------- Display ---
lcd_pcb_w    = 77.2;   // Platine lange Seite
lcd_pcb_h    = 42.7;   // Platine kurze Seite
lcd_aa_dx    = 0;      // Versatz Active-Area-Mitte zu Platinenmitte, X (+ = rechts, von vorn)
lcd_aa_dy    = 0;      // Versatz Active-Area-Mitte zu Platinenmitte, Z (+ = oben)
lcd_front_th = 4.2;    // Glasvorderseite bis Platinenrueckseite
lcd_clear    = 0.3;    // Spiel um die Platine

// ---------------------------------------------------------------- Monitor ---
M_W   = S(380);
M_H   = S(280);
M_D   = S(350);
// Verjuengung nach hinten: an Fotos angenaehert (keine Originalzeichnung)
M_FD  = S(120);        // gerader vorderer Teil
M_BW  = M_W * 0.72;    // Breite hinten
M_BH  = M_H * 0.80;    // Hoehe hinten
// Bildfenster = sichtbare Flaeche einer 11.5"-Roehre 4:3 (234 x 175 mm)
win_w = S(234);
win_h = S(175);
scr_z = M_H * 0.60;    // Hoehe Bildmitte (nach Foto)

wall    = 1.6;
hood    = 1.5;         // Gehaeuserand steht vor der Frontplatte
plate   = 2.0;         // Frontplattenstaerke
skirt   = 1.2;
fit     = 0.15;
m_r     = 2.5;
cable_d = 8;
cable_y = M_D * 0.6;

// ------------------------------------------------------------------ Case ----
C_W  = S(500);
C_H  = S(140);
C_D  = S(410);
c_wall    = 1.8;
c_r       = 1.0;
bottom_th = 2;
mon_y     = S(10);     // Monitorfront hinter Casefront
bay_w     = S(146);    // 5.25"-Schacht volle Hoehe
bay_h     = S(82.5);
screw_d     = 2.0;     // Kernloch M2.5 Blechschraube
screw_clear = 2.8;
boss_d      = 6;
usb_w = 12; usb_h = 7; usb_x = -30; usb_z = 7;   // USB-Ausschnitt hinten

$fn = 48;
e = 0.01;

// --------------------------------------------------------------- Checks -----
function win_x() = lcd_aa_dx;   // Platine mittig, Fenster folgt der Active Area
pcb_x = 0;
pcb_z = scr_z - lcd_aa_dy;
pw = lcd_pcb_w + 2*lcd_clear;
ph = lcd_pcb_h + 2*lcd_clear;
in_w = M_W - 2*wall - 2*fit - 2*skirt;
assert(pw <= in_w, str("Platine zu breit fuer Monitor: ", pw, " > ", in_w));
assert(pcb_z + ph/2 <= M_H - wall - fit - skirt, "Platine stoesst oben an Frontplatte");

// ============================================================== Helpers =====
module rrect(w, h, r) { translate([-w/2, 0]) offset(r) offset(-r) square([w, h]); }
module slab(w, h, d, r, y0 = 0, z0 = 0) {
    translate([0, y0 + d, z0]) rotate([90, 0, 0]) linear_extrude(d) rrect(w, h, max(r, e));
}
module xz_box(w, h, d, x, z, y0) { translate([x - w/2, y0, z - h/2]) cube([w, d, h]); }
module xz_rbox(w, h, d, x, z, y0, r) { translate([x, 0, 0]) slab(w, h, d, r, y0, z - h/2); }

// =================================================== Monitor housing ========
module mon_outer() {
    hull() {
        slab(M_W, M_H, M_FD, m_r);
        slab(M_BW, M_BH, e, m_r, y0 = M_D - e);
    }
}
module mon_inner() {
    hull() {
        slab(M_W - 2*wall, M_H - 2*wall, M_FD + 1, m_r/2, y0 = -1, z0 = wall);
        slab(M_BW - 2*wall, M_BH - 2*wall, e, m_r/2, y0 = M_D - wall, z0 = wall);
    }
}

ledge_y = hood + plate + lcd_front_th;   // Auflage Platinenrueckseite

module monitor_housing() {
    top_in = M_H - wall;
    t_lo = pcb_z + ph/2 - 2.5;           // Auflage oben ueberdeckt 2.5 mm Platine
    b_hi = pcb_z - ph/2 + 2.5;           // Auflage unten
    difference() {
        union() {
            difference() { mon_outer(); mon_inner(); }
            // Auflagen fuer die Platinenrueckseite (45-Grad-Rampen, stuetzfrei)
            intersection() {
                mon_outer();
                union() {
                    hull() {
                        xz_box(30, top_in - t_lo, e, pcb_x, (top_in + t_lo)/2, ledge_y);
                        xz_box(30, 0.5, e, pcb_x, top_in - 0.25, ledge_y + top_in - t_lo);
                    }
                    hull() {
                        xz_box(30, b_hi - wall, e, pcb_x, (b_hi + wall)/2, ledge_y);
                        xz_box(30, 0.5, e, pcb_x, wall + 0.25, ledge_y + b_hi - wall);
                    }
                }
            }
        }
        // Kabeldurchfuehrung unten
        translate([0, cable_y, -1]) cylinder(d = cable_d, h = wall + 2);
        // Lueftungsschlitze oben hinten
        for (i = [0:5])
            translate([-M_BW/3, M_FD + 6 + i*4.5, wall + 5]) cube([2*M_BW/3, 1.6, M_H]);
    }
}

// ===================================================== Monitor front ========
module monitor_front() {
    fw = M_W - 2*wall - 2*fit;
    fh = M_H - 2*wall - 2*fit;
    fz = wall + fit;
    kx = (win_x() + win_w/2 + fw/2) / 2;   // Mitte rechter Bedienstreifen
    difference() {
        union() {
            slab(fw, fh, plate, m_r/2, y0 = hood, z0 = fz);
            // Schuerze: Klemmsitz im Gehaeuse, fuehrt die Platine seitlich
            difference() {
                slab(fw, fh, plate + lcd_front_th, m_r/2, y0 = hood, z0 = fz);
                slab(fw - 2*skirt, fh - 2*skirt, 20, m_r/4, y0 = hood + 1, z0 = fz + skirt);
            }
            // Fuehrungsleisten ober-/unterhalb der Platine
            for (sz = [-1, 1])
                xz_box(30, 1.2, lcd_front_th, pcb_x, pcb_z + sz*(ph/2 + 0.6), hood + plate - e);
        }
        // Bildfenster mit 45-Grad-Fase
        hull() {
            xz_rbox(win_w + 3, win_h + 3, e, win_x(), scr_z, hood - e, 2.5);
            xz_rbox(win_w, win_h, e, win_x(), scr_z, hood + 1.5, 1);
        }
        xz_rbox(win_w, win_h, plate + 1, win_x(), scr_z, hood, 1);
        // Typenschild + 3 Regler im rechten Bedienstreifen (vertieft)
        xz_box(6, 3.5, 0.6, kx, scr_z + win_h/2 - 3, hood - e);
        for (i = [0:2])
            translate([kx, hood - e, scr_z + 4 - i*7]) rotate([-90, 0, 0])
                difference() { cylinder(d = 5, h = 0.7); cylinder(d = 3.4, h = 2); }
    }
}

// ============================================================= Case body ====
boss_pos = [for (sx = [-1, 1], sy = [0, 1])
            [sx * (C_W/2 - c_wall - boss_d/2 + 0.5),
             sy ? C_D - c_wall - boss_d/2 + 0.5 : c_wall + boss_d/2 - 0.5]];

module case_shell() {
    translate([-C_W/2, 0, 0])
        hull() for (x = [c_r, C_W - c_r], y = [c_r, C_D - c_r])
            translate([x, y, 0]) cylinder(r = c_r, h = C_H);
}

module case_body() {
    difference() {
        union() {
            difference() {
                case_shell();
                translate([-C_W/2 + c_wall, c_wall, -1])
                    cube([C_W - 2*c_wall, C_D - 2*c_wall, C_H - c_wall + 1]);
            }
            for (p = boss_pos)
                translate([p[0], p[1], bottom_th]) cylinder(d = boss_d, h = C_H - bottom_th);
        }
        for (p = boss_pos) translate([p[0], p[1], -1]) cylinder(d = screw_d, h = C_H - 1.5);
        // Kabel zum Monitor
        translate([0, mon_y + cable_y, C_H - c_wall - 1]) cylinder(d = cable_d, h = c_wall + 2);
        // USB hinten
        translate([usb_x - usb_w/2, C_D - c_wall - 1, usb_z - usb_h/2]) cube([usb_w, c_wall + 2, usb_h]);

        // ---- Front ----
        // Fuge Deckel / Frontblende
        translate([-C_W/2 + 1.2, -e, C_H - 1.7]) cube([C_W - 2.4, 0.5, 0.5]);
        // zwei 5.25"-Schaechte rechts
        for (i = [0, 1]) {
            bx = C_W/2 - S(20) - bay_w - i*(bay_w + 1);
            bz = C_H - S(22) - bay_h;
            translate([bx, -e, bz]) cube([bay_w, 1, bay_h]);
            translate([bx + (bay_w - S(110))/2, -e, bz + bay_h*0.55 - 0.45]) cube([S(110), 1.8, 0.9]);
            translate([bx + bay_w/2 - 1.5, -e, bz + bay_h*0.55 + 1]) cube([3, 1.6, 5]);
        }
        // Typenschild links oben
        translate([-C_W/2 + S(60), -e, C_H - S(22) - S(25)]) cube([S(60), 0.5, S(25)]);
        // Lueftungsgitter links unten (durchgehend)
        for (i = [0:9])
            translate([-C_W/2 + S(40) + i*2.2, -1, S(15)]) cube([1.2, c_wall + 2, S(45)]);
        // Netzschalter rechte Seite hinten
        translate([C_W/2 - 0.6, C_D - S(60), C_H/2 - 3]) cube([1, 4, 6]);
    }
}

module case_bottom() {
    difference() {
        translate([-C_W/2 + c_wall + 0.2, c_wall + 0.2, 0])
            cube([C_W - 2*c_wall - 0.4, C_D - 2*c_wall - 0.4, bottom_th]);
        for (p = boss_pos) translate([p[0], p[1], -1]) {
            cylinder(d = screw_clear, h = bottom_th + 2);
            cylinder(d1 = 5.5, d2 = screw_clear, h = 1.4);
        }
    }
}

// ============================================================ Assembly ======
module assembly() {
    color("Beige") case_body();
    color("Tan") case_bottom();
    translate([0, mon_y, C_H + e]) {
        color("Beige") monitor_housing();
        color("Ivory") monitor_front();
        color("Black") xz_box(win_w + 2, win_h + 2, 2, win_x(), scr_z, hood + plate);
    }
}

if (part == "assembly")             assembly();
else if (part == "monitor_front")   translate([0, 0, -hood]) rotate([90, 0, 0]) monitor_front();
else if (part == "monitor_housing") translate([0, 0, M_D]) rotate([-90, 0, 0]) monitor_housing();
else if (part == "case_body")       translate([0, 0, C_H]) rotate([180, 0, 0]) case_body();
else if (part == "case_bottom")     case_bottom();
