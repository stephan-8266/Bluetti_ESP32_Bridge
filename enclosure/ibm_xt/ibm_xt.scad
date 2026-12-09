// ============================================================================
//  Massstabsmodell IBM PC/XT 5160 (Case) + IBM 5151 (Monitor), 1:4
//  fuer ein 2.4" TFT 320x240 (z.B. ILI9341 SPI-Modul MSP2402) + ESP32 im Case.
//  Zweifarbig: weiss (Gehaeuse) + schwarz (Bildroehre, Regler, Laufwerke).
//
//  Originalmasse (mm), Quellen siehe README:
//    IBM 5160 System Unit : 500 B x 140 H x 410 T
//    IBM 5151 Monitor     : 380 B x 280 H x 350 T
//  Frontaufteilung Monitor/Case: aus Foto vermessen (Rahmenbreite und -hoehe
//  380 x 280 mm als Referenz), Werte unten in Originalmillimetern.
//
//  part = "assembly" | "monitor_bezel" | "monitor_panel" | "monitor_housing"
//       | "monitor_crt" | "monitor_knobs" | "case_body" | "case_bottom"
//       | "case_drives" | "mc_panel_white" | "mc_panel_black"
//       | "mc_case_white" | "mc_case_black"
// ============================================================================

part = "assembly";

scale_div = 4;
function S(mm) = mm / scale_div;

// ---------------------------------------------------------------- Display ---
lcd_pcb_w    = 77.2;   // Platine lange Seite
lcd_pcb_h    = 42.7;   // Platine kurze Seite
lcd_aa_w     = 48.96;  // Active Area
lcd_aa_h     = 36.72;
lcd_aa_dx    = 0;      // Versatz Active-Area-Mitte zu Platinenmitte, X (+ = rechts, von vorn)
lcd_aa_dy    = 0;      // dto. Z (+ = oben)
lcd_front_th = 4.2;    // Glasvorderseite bis Platinenrueckseite
lcd_clear    = 0.3;

// ------------------------------------------------- Monitor (Original-mm) ----
R_MW = 380; R_MH = 280; R_MD = 350;
R_side   = 33;    // Rahmenbreite links/rechts
R_top    = 29;    // Rahmen oben
R_bot    = 20;    // Rahmen unten
R_crt_w  = 254;   // dunkle Bildroehrenflaeche
R_crt_h  = 187;
R_crt_dx = -21.5; // Mitte Bildroehre zu Mitte Rahmenausschnitt (X)
R_crt_dz = 7;     // dto. (Z, + = oben)
R_crt_r  = 20;
R_strip  = 37.5;  // Bedienstreifen rechts
R_knob_d = 14.6;
R_knob_z = [-7.3, -34.6, -59.8]; // Regler, Z zur Ausschnittmitte
R_led_z  = 9.4;
R_badge_z = 72;
R_corner = 30;    // Eckradius Rahmen
R_FD     = 120;   // gerader Teil des Gehaeuses (Verjuengung nach Foto angenaehert)

M_W = S(R_MW); M_H = S(R_MH); M_D = S(R_MD);
op_w = S(R_MW - 2*R_side);
op_h = S(R_MH - R_top - R_bot);
op_z = S(R_bot) + op_h/2;
crt_w = S(R_crt_w); crt_h = S(R_crt_h);
crt_x = S(R_crt_dx); crt_z = op_z + S(R_crt_dz);
M_BW = M_W * 0.72;
M_BH = M_H * 0.80;

wall    = 1.6;
bevel   = 2.5;          // Fase am Rahmenausschnitt
rec_d   = 5;            // Tiefe Ausschnitt bis Panel
panel_t = 2;
ledge   = 1.5;          // Panel-Auflage im Rahmen
fit     = 0.15;
lip_d   = 4;
lip_th  = 1.2;
cable_d = 8;
cable_y = M_D * 0.6;
bez_d   = rec_d + panel_t + lcd_front_th;   // Rahmen endet an Platinenrueckseite

// ---------------------------------------------------- Case (Original-mm) ----
C_W = S(500); C_H = S(140); C_D = S(410);
c_wall = 1.8; c_r = 1; bottom_th = 2;
mon_y  = S(10);
bay_w = S(146); bay_h = S(82.5);   // 5.25" volle Hoehe
bay_right = S(25); bay_top = S(22);
ins_t = 1.0;                       // Tiefe schwarze Laufwerkseinsaetze
screw_d = 2.0; screw_clear = 2.8; boss_d = 6;
usb_w = 12; usb_h = 7; usb_x = -30; usb_z = 7;

$fn = 48;
e = 0.01;

// -------------------------------------------------------------- Checks ------
aa_x  = crt_x;                     // Bild mittig in der Bildroehre
pcb_x = aa_x - lcd_aa_dx;
pcb_z = crt_z - lcd_aa_dy;
pw = lcd_pcb_w + 2*lcd_clear;
ph = lcd_pcb_h + 2*lcd_clear;
lip_in_w = M_W - 2*wall - 2*fit - 2*lip_th;
lip_in_h = M_H - 2*wall - 2*fit - 2*lip_th;
assert(abs(pcb_x) + pw/2 <= lip_in_w/2, str("Platine passt seitlich nicht: |", pcb_x, "| + ", pw/2, " > ", lip_in_w/2));
assert(pcb_z + ph/2 <= M_H/2 + lip_in_h/2 && pcb_z - ph/2 >= M_H/2 - lip_in_h/2, "Platine passt vertikal nicht");
assert(lcd_aa_w < crt_w && lcd_aa_h < crt_h, "Active Area groesser als Bildroehre");

// ============================================================= Helpers ======
module rrect(w, h, r) { translate([-w/2, 0]) offset(r) offset(-r) square([w, h]); }
module slab(w, h, d, r, y0 = 0, z0 = 0) {
    translate([0, y0 + d, z0]) rotate([90, 0, 0]) linear_extrude(d) rrect(w, h, max(r, e));
}
module cbox(w, h, d, x, z, y0, r = e) { translate([x, 0, 0]) slab(w, h, d, r, y0, z - h/2); }

// ============================================================ Monitor =======
module monitor_bezel() {
    pnl_w = op_w + 2*ledge + 2*fit;
    pnl_h = op_h + 2*ledge + 2*fit;
    difference() {
        slab(M_W, M_H, bez_d, S(R_corner));
        // Fase + Ausschnitt
        hull() {
            cbox(op_w + 2*bevel, op_h + 2*bevel, e, 0, op_z, -e, 3);
            cbox(op_w, op_h, e, 0, op_z, bevel, 1.5);
        }
        cbox(op_w, op_h, rec_d + 1, 0, op_z, 0, 1.5);
        // Panel-Tasche
        cbox(pnl_w, pnl_h, panel_t + 1, 0, op_z, rec_d, 1);
        // Innenraum hinter dem Panel
        slab(M_W - 2*wall, M_H - 2*wall, bez_d, S(R_corner) - wall, y0 = rec_d + panel_t, z0 = wall);
    }
}

module crt_shape(grow, d, y0) {
    cbox(crt_w + 2*grow, crt_h + 2*grow, d, crt_x, crt_z, y0, S(R_crt_r) + grow);
}
crt_step = 1.2;   // vorderer Teil Bildroehre, dahinter 1 mm breiter Kragen

module monitor_panel() {
    kx = op_w/2 - S(R_strip)/2;
    difference() {
        cbox(op_w + 2*ledge, op_h + 2*ledge, panel_t, 0, op_z, rec_d, 1);
        // Aufnahme Bildroehre (gestuft)
        crt_shape(0, crt_step + e, rec_d - e);
        crt_shape(1, panel_t, rec_d + crt_step);
        // Trennfuge Bedienstreifen
        cbox(0.6, op_h + 2*ledge + 1, 0.5, op_w/2 - S(R_strip), op_z, rec_d - e);
        // Reglerbohrungen
        for (z = R_knob_z)
            translate([kx, rec_d - 1, op_z + S(z)]) rotate([-90, 0, 0]) cylinder(d = S(R_knob_d) + 0.2, h = panel_t + 2);
        // Typenschild + Kontrollleuchte (vertieft)
        cbox(3.5, 4, 0.5, kx, op_z + S(R_badge_z), rec_d - e);
        translate([kx, rec_d - e, op_z + S(R_led_z)]) rotate([-90, 0, 0]) cylinder(d = 1.2, h = 0.4);
    }
}

module monitor_crt() {      // schwarz
    difference() {
        union() {
            crt_shape(-0.1, crt_step, rec_d);
            crt_shape(0.9, panel_t - crt_step, rec_d + crt_step);
        }
        // Bildfenster mit Fase
        hull() {
            cbox(lcd_aa_w + 0.4 + 1.2, lcd_aa_h + 0.4 + 1.2, e, aa_x, crt_z, rec_d - e, 1);
            cbox(lcd_aa_w + 0.4, lcd_aa_h + 0.4, e, aa_x, crt_z, rec_d + 0.6, 0.5);
        }
        cbox(lcd_aa_w + 0.4, lcd_aa_h + 0.4, panel_t + 1, aa_x, crt_z, rec_d, 0.5);
    }
}

knob_len = panel_t + 1.2;
module knob() {                       // schwarz, Achse entlang Z
    cylinder(d = S(R_knob_d) - 0.05, h = knob_len);
    translate([0, 0, knob_len - 0.4]) cylinder(d1 = S(R_knob_d) - 0.05, d2 = S(R_knob_d) - 0.8, h = 0.4);
}
module monitor_knobs_inplace() {
    kx = op_w/2 - S(R_strip)/2;
    for (z = R_knob_z)
        translate([kx, rec_d + panel_t, op_z + S(z)]) rotate([90, 0, 0]) knob();
}

module mon_outer() {
    hull() {
        slab(M_W, M_H, S(R_FD), S(R_corner), y0 = bez_d);
        slab(M_BW, M_BH, e, S(R_corner) * 0.6, y0 = M_D - e);
    }
}
module mon_inner() {
    hull() {
        slab(M_W - 2*wall, M_H - 2*wall, S(R_FD), S(R_corner) - wall, y0 = bez_d - 1, z0 = wall);
        slab(M_BW - 2*wall, M_BH - 2*wall, e, S(R_corner) * 0.6 - wall, y0 = M_D - wall, z0 = wall);
    }
}

module monitor_housing() {
    top_in = M_H - wall;
    t_lo = pcb_z + ph/2 - 2.5;
    b_hi = pcb_z - ph/2 + 2.5;
    difference() {
        union() {
            difference() { mon_outer(); mon_inner(); }
            // Steckrand in den Rahmen
            difference() {
                slab(M_W - 2*wall - 2*fit, M_H - 2*wall - 2*fit, lip_d + e, S(R_corner) - wall,
                     y0 = bez_d - lip_d, z0 = wall + fit);
                slab(lip_in_w, lip_in_h, lip_d + 1, S(R_corner) - wall - lip_th,
                     y0 = bez_d - lip_d - 0.5, z0 = wall + fit + lip_th);
            }
            // Andruckrampen auf die Platinenrueckseite (45 Grad, stuetzfrei)
            intersection() {
                mon_outer();
                union() {
                    hull() {
                        cbox(30, top_in - t_lo, e, pcb_x, (top_in + t_lo)/2, bez_d);
                        cbox(30, 0.5, e, pcb_x, top_in - 0.25, bez_d + top_in - t_lo);
                    }
                    hull() {
                        cbox(30, b_hi - wall, e, pcb_x, (b_hi + wall)/2, bez_d);
                        cbox(30, 0.5, e, pcb_x, wall + 0.25, bez_d + b_hi - wall);
                    }
                }
            }
        }
        translate([0, cable_y, -1]) cylinder(d = cable_d, h = wall + 2);
        for (i = [0:5])
            translate([-M_BW/3, bez_d + S(R_FD) + 6 + i*4.5, wall + 5]) cube([2*M_BW/3, 1.6, M_H]);
    }
}

// =============================================================== Case =======
boss_pos = [for (sx = [-1, 1], sy = [0, 1])
            [sx * (C_W/2 - c_wall - boss_d/2 + 0.5),
             sy ? C_D - c_wall - boss_d/2 + 0.5 : c_wall + boss_d/2 - 0.5]];

function bay_x(i) = C_W/2 - bay_right - bay_w - i*(bay_w + 0.6);
bay_z = C_H - bay_top - bay_h;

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
            for (p = boss_pos) translate([p[0], p[1], bottom_th]) cylinder(d = boss_d, h = C_H - bottom_th);
        }
        for (p = boss_pos) translate([p[0], p[1], -1]) cylinder(d = screw_d, h = C_H - 1.5);
        translate([0, mon_y + cable_y, C_H - c_wall - 1]) cylinder(d = cable_d, h = c_wall + 2);
        translate([usb_x - usb_w/2, C_D - c_wall - 1, usb_z - usb_h/2]) cube([usb_w, c_wall + 2, usb_h]);
        // Fuge Deckel / Frontblende
        translate([-C_W/2 + 1.2, -e, C_H - S(12)]) cube([C_W - 2.4, 0.4, 0.4]);
        // Taschen fuer schwarze Laufwerkseinsaetze
        for (i = [0, 1]) translate([bay_x(i) - 0.1, -e, bay_z - 0.1]) cube([bay_w + 0.2, ins_t + e, bay_h + 0.2]);
        // Typenschild links unten
        translate([-C_W/2 + S(49), -e, S(15)]) cube([S(33), 0.4, S(15)]);
        // Lueftungsschlitze (durchgehend)
        for (x = [S(147) : 2 : S(193)])
            translate([-C_W/2 + x, -1, S(20)]) cube([1, c_wall + 2, S(30)]);
        // Netzschalter rechte Seite hinten
        translate([C_W/2 - 0.5, C_D - S(60), C_H/2 - 3]) cube([1, 4, 6]);
    }
}

module case_drives_inplace() {   // schwarz
    for (i = [0, 1]) translate([bay_x(i), 0, bay_z]) difference() {
        union() {
            translate([0, 0, 0]) cube([bay_w, ins_t, bay_h]);
            // Verriegelungshebel (erhaben)
            translate([bay_w/2 - S(6), -0.6, bay_h*0.5]) cube([S(12), 0.6 + e, S(30)]);
        }
        // Diskettenschlitz
        translate([(bay_w - S(110))/2, -e, bay_h*0.5 - S(5)/2 - 1.5]) cube([S(110), 0.6, S(5)]);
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

// =========================================================== Ausgabe ========
WHITE = "WhiteSmoke"; BLACK = [0.12, 0.12, 0.12];

module assembly() {
    color(WHITE) case_body();
    color(WHITE) case_bottom();
    color(BLACK) case_drives_inplace();
    translate([0, mon_y, C_H + e]) {
        color(WHITE) monitor_housing();
        color(WHITE) monitor_bezel();
        color(WHITE) monitor_panel();
        color(BLACK) monitor_crt();
        color(BLACK) monitor_knobs_inplace();
        color([0.2, 0.25, 0.3]) cbox(lcd_aa_w, lcd_aa_h, 0.5, aa_x, crt_z, rec_d + panel_t);
    }
}

module face_down(y0) { translate([0, 0, -y0]) rotate([90, 0, 0]) children(); }
module lid_down()    { translate([0, 0, C_H]) rotate([180, 0, 0]) children(); }

if      (part == "assembly")        assembly();
// einzeln druckbare Teile
else if (part == "monitor_bezel")   face_down(0) monitor_bezel();
else if (part == "monitor_panel")   face_down(rec_d) monitor_panel();
else if (part == "monitor_crt")     face_down(rec_d) monitor_crt();
else if (part == "monitor_housing") translate([0, 0, M_D]) rotate([-90, 0, 0]) monitor_housing();
else if (part == "monitor_knobs")   for (i = [0:2]) translate([i*6, 0, 0]) knob();
else if (part == "case_body")       lid_down() case_body();
else if (part == "case_bottom")     case_bottom();
else if (part == "case_drives")     translate([0, 0, ins_t]) rotate([-90, 0, 0]) case_drives_inplace();
// Mehrfarbdruck: Paare mit identischen Koordinaten
else if (part == "mc_panel_white")  face_down(rec_d) monitor_panel();
else if (part == "mc_panel_black")  face_down(rec_d) monitor_crt();
else if (part == "mc_case_white")   lid_down() case_body();
else if (part == "mc_case_black")   lid_down() case_drives_inplace();
