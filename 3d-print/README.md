# Team-Würfel – 3D-Druck (W12 / Dodekaeder)

Ein regelmäßiger Dodekaeder mit zwölf gleich großen Fünfeckflächen. Jede Fläche trägt genau eine Beschriftung:

| Fläche | Beschriftung | gegenüber |
|---|---|---|
| 0 | JOKER | NOCHMAL |
| 1 | NOCHMAL (liegt beim Druck auf dem Bett) | JOKER |
| 2–11 | Francesco, Wanja, Alina, Ben, Alex, Marcel, Hai, Matthias, Oliver, Rolf | – |

## Dateien

| Datei | Zweck |
|---|---|
| `team-wuerfel.stl` | Fertige, druckbare Datei (binäres STL, in mm) |
| `team-wuerfel.scad` | Editierbare OpenSCAD-Quelle (Namen, Größe, Schrift usw.) |

## Maße und Eigenschaften

- **60 mm** von Spitze zu Spitze (über die minimal abgeflachten Ecken), 49,2 mm von Fläche zu Fläche, Kantenlänge ca. 22 mm
- Volumen ca. 81 cm³ (massiv). Mit PLA wiegt er bei 100 % Infill etwa 100 g.
- Beschriftung: Liberation Sans Bold, Großbuchstaben 4,1–5,8 mm hoch
- **Erhabene Schrift im vertieften Feld:** Die Buchstaben stehen 0,8 mm aus einem vertieften Schriftfeld heraus und schließen bündig mit der Fläche ab. Dadurch bleibt jede Fläche eben, der Würfel rollt gleichmäßig, die Schrift nutzt sich nicht ab, und man braucht **keine Stützstrukturen**. (Variante mit aufgesetzter Schrift: `label_mode = "raised"` in der SCAD-Datei, braucht dann aber Stützen unter der Druckfläche.)
- Geprüftes Mesh: geschlossen (watertight), manifold, ein einziger zusammenhängender Körper, keine degenerierten Dreiecke. Die Buchstaben sind fest mit dem Körper verbunden.

## Drucken

1. `team-wuerfel.stl` in Bambu Studio, PrusaSlicer, OrcaSlicer oder Cura öffnen (Einheit: mm). Das Modell liegt bereits richtig: Die NOCHMAL-Fläche liegt flach auf dem Bett.
2. **Nicht drehen oder skalieren.** Wenn der Slicer fragt, ob die Einheit in Zoll umgerechnet werden soll, mit **Nein** antworten.
3. Empfohlene Einstellungen (PLA, 0,4-mm-Düse):
   - Schichthöhe **0,12–0,16 mm** für schärfere Schrift (0,2 mm geht auch)
   - **Stützstrukturen: aus**
   - Wände: 4 · obere/untere Schichten: 5
   - Infill: **100 %** oder mindestens 25 % Gyroid/Cubic (siehe Fairness)
   - Brim: nicht nötig (über 700 mm² Auflagefläche)
4. Die NOCHMAL-Fläche auf dem Bett hat ein flaches, 0,8 mm tiefes Schriftfeld. Der Slicer überbrückt es automatisch (Bridging, Spannweite unter 8 mm). Diese Fläche kann etwas rauer ausfallen.

**Tipp für bessere Lesbarkeit:** Die Fläche mit Acrylfarbe oder einem Lackstift übermalen und direkt danach mit einem leicht feuchten Tuch abwischen. Die Farbe bleibt im vertieften Feld, die bündigen Buchstaben werden wieder sauber. Alternativ in dunklem Filament drucken und die Felder hell ausmalen.

## Fairness

Alle zwölf Flächen sind geometrisch gleich groß, und alle Ecken sind gleich stark abgeflacht. Die Schriftfelder unterscheiden sich leicht in der Größe. Der berechnete Schwerpunkt weicht dadurch nur um etwa 0,01 mm von der Mitte ab, das ist vernachlässigbar.

Trotzdem garantiert gleiche Geometrie **keine exakt gleichen Wahrscheinlichkeiten** im echten Würfelwurf. Infill-Muster, Nähte, Druckfehler, Verzug der Bettseite und die Wurfunterlage beeinflussen das Ergebnis. Am gleichmäßigsten wird der Würfel mit **100 % Infill**. Für Meetings ist er mehr als fair genug; für exakt gleiche Chancen ist die Web-App die bessere Wahl.

## Anpassen und neu exportieren

1. [OpenSCAD](https://openscad.org) installieren (2021.01 oder neuer). Die Schrift **Liberation Sans** muss installiert sein (frei erhältlich, unter Linux meist vorinstalliert). Fehlt sie, ersetzt OpenSCAD sie durch eine andere Schrift, und die Textbreiten stimmen nicht mehr.
2. `team-wuerfel.scad` öffnen und die Liste `LABELS` bearbeiten: `["Name", Schriftgröße]`. Lange Namen brauchen eine kleinere Schriftgröße. Mit F5 (Vorschau) prüfen, ob das Feld mit Abstand in die Fläche passt.
3. Weitere Parameter oben in der Datei: `tip_to_tip` (Größe), `label_mode`, `label_depth`, `condense`, `font`.
4. F6 (Rendern, ca. 1 Minute), dann **Datei → Exportieren → STL**. Oder über die Kommandozeile:

   ```bash
   openscad -o team-wuerfel.stl team-wuerfel.scad
   ```

Der direkte OpenSCAD-Export ist bereits druckbar. Die mitgelieferte STL wurde zusätzlich mit [manifold3d](https://github.com/elalish/manifold) von winzigen Splitter-Dreiecken aus der Textberechnung bereinigt (Toleranz 0,02 mm, also unsichtbar). Die Druckfläche liegt exakt auf z = 0. Das ist optional:

```bash
pip install trimesh manifold3d
python3 -c "
import trimesh, numpy as np, manifold3d as m3
t = trimesh.load('team-wuerfel.stl')
m = m3.Manifold(m3.Mesh(vert_properties=t.vertices.astype(np.float32), tri_verts=t.faces.astype(np.uint32))).simplify(0.02).to_mesh()
o = trimesh.Trimesh(m.vert_properties[:, :3].astype(float), m.tri_verts)
o.vertices[:, 2] -= o.bounds[0][2]; o.vertices[o.vertices[:, 2] < 0.05, 2] = 0
o.export('team-wuerfel.stl')"
```
