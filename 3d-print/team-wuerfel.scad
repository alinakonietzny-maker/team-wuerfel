// =====================================================================
//  Team-Würfel – regelmäßiger Dodekaeder (W12) mit Namen
//  Datei:   team-wuerfel.scad   (OpenSCAD 2021.01 oder neuer)
//  Export:  openscad -o team-wuerfel.stl team-wuerfel.scad
// =====================================================================
//
//  Aufbau
//  - Regelmäßiger Dodekaeder, 12 gleich große Fünfeckflächen.
//  - Alle 20 Ecken sind gleichmäßig minimal abgeflacht (truncation),
//    damit der Würfel besser rollt und die Spitzen nicht abbrechen.
//    Das ist symmetrisch und bevorzugt keine Fläche.
//  - Beschriftung "flush" (Standard): Die Buchstaben sind erhaben in einem
//    vertieften Schriftfeld und schließen bündig mit der Fläche ab.
//    Vorteile: jede Fläche bleibt eben (faires Abrollen, Buchstaben
//    nutzen sich nicht ab) und der Würfel lässt sich auf jeder Fläche
//    ohne Stützstrukturen drucken.
//  - Beschriftung "raised": Buchstaben stehen über die Fläche hinaus.
//    Achtung: Die Druckfläche liegt dann auf ihren Buchstaben auf und
//    braucht Stützen; außerdem rollt der Würfel weniger eben.
// ---------------------------------------------------------------------

/* [Größe] */
// Abstand Spitze zu Spitze (über die abgeflachten Ecken), in mm
tip_to_tip = 60;
// Anteil der Eckenhöhe, der erhalten bleibt (1 = spitze Ecken)
corner_trunc = 0.97;

/* [Beschriftung] */
// "flush" = erhaben im vertieften Feld (bündig), "raised" = aufgesetzt
label_mode = "flush"; // [flush, raised]
// Tiefe des Schriftfelds bzw. Höhe der Buchstaben in mm
label_depth = 0.8;
// Rand des Schriftfelds um die Buchstaben in mm
label_pad = 1.0;
// Schriftart (frei: Liberation Sans, https://github.com/liberationfonts)
font = "Liberation Sans:style=Bold";
// Horizontale Stauchung der Schrift, damit lange Namen größer bleiben
condense = 0.85;
// Zusätzlicher Buchstabenabstand (1 = normal)
letter_spacing = 1.0;

// Beschriftungen: [Text, Schriftgröße in mm]
// Die Reihenfolge entspricht der Flächenliste FACE_NORMALS unten.
// Flächen i und i+1 (i gerade) liegen sich gegenüber, d. h.
// JOKER und NOCHMAL liegen auf gegenüberliegenden Seiten.
// Faustregel für neue Namen: Textbreite ≈ Zeichen × 0,55 × Größe × condense
// sollte ≤ 24 mm sein (bei tip_to_tip = 60). Im Zweifel Vorschau (F5) prüfen.
LABELS = [
    ["JOKER",     6.0],   // Fläche  0
    ["NOCHMAL",   4.2],   // Fläche  1 (gegenüber JOKER)
    ["Francesco", 4.3],   // Fläche  2
    ["Wanja",     6.0],   // Fläche  3
    ["Alina",     6.0],   // Fläche  4
    ["Ben",       6.0],   // Fläche  5
    ["Alex",      6.0],   // Fläche  6
    ["Marcel",    6.0],   // Fläche  7
    ["Hai",       6.0],   // Fläche  8
    ["Matthias",  5.3],   // Fläche  9
    ["Oliver",    6.0],   // Fläche 10
    ["Rolf",      6.0],   // Fläche 11
];

/* [Hidden] */
$fn = 48;
phi = (1 + sqrt(5)) / 2;

// Geometrie des (nicht abgeflachten) Dodekaeders
R0     = tip_to_tip / 2 / corner_trunc;              // Umkugelradius
edge   = R0 * 4 / (sqrt(3) * (1 + sqrt(5)));          // Kantenlänge
inrad  = edge / 2 * sqrt((25 + 11 * sqrt(5)) / 10);  // Inkugelradius (Mitte → Fläche)

function unit(v) = v / norm(v);

// 12 Flächennormalen (= Ecken eines Ikosaeders), als Gegenpaare sortiert
FACE_NORMALS = [ for (n = [
    [ 0,  1,  phi], [ 0, -1, -phi],
    [ 0, -1,  phi], [ 0,  1, -phi],
    [ 1,  phi,  0], [-1, -phi,  0],
    [-1,  phi,  0], [ 1, -phi,  0],
    [ phi, 0,  1], [-phi, 0, -1],
    [-phi, 0,  1], [ phi, 0, -1],
]) unit(n) ];

// 20 Ecken des Dodekaeders (Richtungen)
VERTEX_DIRS = [ for (v = concat(
    [ for (x = [-1, 1], y = [-1, 1], z = [-1, 1]) [x, y, z] ],
    [ for (s = [-1, 1], t = [-1, 1]) [0, s / phi, t * phi] ],
    [ for (s = [-1, 1], t = [-1, 1]) [s / phi, t * phi, 0] ],
    [ for (s = [-1, 1], t = [-1, 1]) [s * phi, 0, t / phi] ]
)) unit(v) ];

// Halbraum {p : p·n <= d}
module halfspace(n, d) {
    big = 4 * R0;
    rotate([0, acos(n[2]), atan2(n[1], n[0])])
        translate([-big / 2, -big / 2, d - big]) cube(big);
}

module dodecahedron_body() {
    intersection() {
        // intersection_for: ein normales for würde hier zuerst vereinigen
        intersection_for (n = FACE_NORMALS) halfspace(n, inrad);
        intersection_for (v = VERTEX_DIRS)  halfspace(v, R0 * corner_trunc);
    }
}

// Lokales Koordinatensystem einer Fläche: z = nach außen, y = zu einer Ecke
function face_frame(n) =
    let(
        v  = [ for (d = VERTEX_DIRS) if (d * n > 0.75) d ][0],
        w  = unit(v - (v * n) * n),
        u  = cross(w, n)
    )
    [[u[0], w[0], n[0], n[0] * inrad],
     [u[1], w[1], n[1], n[1] * inrad],
     [u[2], w[2], n[2], n[2] * inrad],
     [0, 0, 0, 1]];

// Text: Großbuchstaben-Höhe mittig auf der Fläche
module label_text(txt, size) {
    translate([0, -0.4845 * size])
        scale([condense, 1])
            text(txt, size = size, font = font, halign = "center",
                 valign = "baseline", spacing = letter_spacing);
}

// Abgerundetes Rechteck um die Textgrenzen (Bounding Box per Minkowski)
module label_field(txt, size) {
    offset(r = label_pad)
        minkowski() {
            hull() scale([1, 0.001]) label_text(txt, size);
            hull() scale([0.001, 1]) label_text(txt, size);
        }
}

module team_wuerfel() {
    if (label_mode == "raised") {
        union() {
            dodecahedron_body();
            for (i = [0 : 11])
                multmatrix(face_frame(FACE_NORMALS[i]))
                    translate([0, 0, -0.01])
                        linear_extrude(label_depth + 0.01)
                            label_text(LABELS[i][0], LABELS[i][1]);
        }
    } else {
        difference() {
            dodecahedron_body();
            for (i = [0 : 11])
                multmatrix(face_frame(FACE_NORMALS[i]))
                    translate([0, 0, -label_depth])
                        linear_extrude(label_depth + 1)
                            difference() {
                                label_field(LABELS[i][0], LABELS[i][1]);
                                label_text(LABELS[i][0], LABELS[i][1]);
                            }
        }
    }
}

// Druckausrichtung: Fläche 1 (NOCHMAL) liegt flach auf dem Druckbett (z = 0).
// Die Normale von Fläche 1 wird auf -Z gedreht, danach auf z = 0 verschoben.
module print_orientation() {
    n = FACE_NORMALS[1];
    translate([0, 0, inrad])
        rotate([0, 180 - acos(n[2]), 0])
            rotate([0, 0, -atan2(n[1], n[0])])
                children();
}

print_orientation() team_wuerfel();
