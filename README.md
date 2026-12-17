# Team-Würfel 🎲

Eine kleine Web-App für Meetings: Ein animierter 3D-Würfel wählt zufällig eine Person aus dem Team aus – zum Beispiel, wer als Nächstes spricht oder ein Thema übernimmt.

Gebaut mit **React**, **Vite**, JavaScript und CSS. Kein Backend, keine Datenbank, keine Anmeldung.

## Funktionen

- 3D-Würfel mit sechs Seiten und flüssiger Würfelanimation
- Zufällige, gleichverteilte Auswahl aus allen zehn Teammitgliedern
- Große Ergebnisanzeige (der Name erscheint zusätzlich auf der oben liegenden Würfelseite)
- Keine direkte Wiederholung derselben Person hintereinander
- Buttons „Würfeln!“ / „Nochmal würfeln“ und „Zurücksetzen“
- Liste aller Teammitglieder mit Hervorhebung der aktuellen Auswahl
- Anzeige der letzten fünf Ziehungen
- Während der Animation sind weitere Würfe gesperrt
- Responsiv für Desktop, Tablet und Smartphone; berücksichtigt „reduzierte Bewegung“ im Betriebssystem

## Wie die Zufallsauswahl funktioniert

Ein Würfel hat nur sechs Seiten, das Team aber zehn Personen. Deshalb ist die Auswahl **unabhängig von der Animation**:

1. Aus allen Teammitgliedern wird die zuletzt gezogene Person entfernt (sofern es noch andere gibt).
2. Aus den verbleibenden Personen wird mit `crypto.getRandomValues` (ohne Modulo-Verzerrung) gleichverteilt eine Person gezogen.
3. Erst danach dreht sich der Würfel auf eine zufällige Seite, auf der der Name angezeigt wird.

Damit hat jede Person bei jedem Wurf dieselbe Chance wie alle anderen wählbaren Personen, und über viele Würfe hinweg wird jede Person in 10 % der Fälle gezogen. Die Logik liegt in `src/teamPicker.js`.

**Team ändern:** Namen in der Liste `TEAM` in `src/teamPicker.js` anpassen.

## Lokal starten

Voraussetzung: [Node.js](https://nodejs.org/) ab Version 18.

```bash
npm install      # Abhängigkeiten installieren
npm run dev      # Entwicklungsserver starten (http://localhost:5173)
npm run build    # Produktionsbuild nach dist/ erzeugen
npm run preview  # Produktionsbuild lokal ansehen
```

## Projektstruktur

```
index.html          Einstiegsseite
vite.config.js      Vite-Konfiguration (React-Plugin)
src/main.jsx        Startet die React-App
src/App.jsx         Oberfläche, Würfel und Animation
src/teamPicker.js   Teamliste und Zufallslogik
src/styles.css      Gestaltung und Animationen
```

## Veröffentlichung mit Vercel (kostenlos)

Für dieses Projekt reicht der kostenlose **Hobby-Plan** von Vercel vollständig aus.

### Einmalig einrichten

1. Auf [vercel.com](https://vercel.com) mit **„Continue with GitHub“** anmelden (Hobby-Plan wählen).
2. **„Add New…“ → „Project“** klicken.
3. Bei „Import Git Repository“ das Repository **`team-wuerfel`** auswählen.
   Wird es nicht angezeigt: „Adjust GitHub App Permissions“ anklicken und Vercel den Zugriff auf das Repository erlauben.
4. Vercel erkennt **Vite** automatisch. Die Einstellungen passen bereits:
   - Framework Preset: `Vite`
   - Build Command: `npm run build`
   - Output Directory: `dist`
   - Install Command: `npm install`
5. **„Deploy“** klicken. Nach ca. einer Minute ist die App unter einer Adresse wie `https://team-wuerfel.vercel.app` erreichbar. Diesen Link kann man mit dem Team teilen.

Eine `vercel.json` ist nicht nötig, da die App nur aus einer einzigen Seite besteht.

### Spätere Änderungen veröffentlichen

Vercel ist danach mit GitHub verbunden:

- Jeder Push auf den Branch **`main`** löst automatisch ein neues **Produktions-Deployment** aus.
- Pushes auf andere Branches oder Pull Requests erzeugen eine **Vorschau-URL** zum Testen, ohne die Live-Version zu verändern.
- Unter „Deployments“ im Vercel-Projekt kann man jederzeit zu einer früheren Version zurückkehren („Promote to Production“ / „Instant Rollback“).

### Wichtig: Sichtbarkeit

Ein **privates GitHub-Repository bedeutet nicht, dass die Website privat ist.** Die auf Vercel veröffentlichte Seite ist für jede Person erreichbar, die den Link kennt. Die App enthält nur Vornamen und speichert keine Daten. Soll der Zugriff dennoch eingeschränkt werden:

- Vercel bietet unter *Settings → Deployment Protection* einen Schutz („Vercel Authentication“), der im Hobby-Plan allerdings vor allem Vorschau-Deployments abdeckt. Ein Passwortschutz für die Produktionsseite ist kostenpflichtig.
- Alternativ den Link nur intern teilen und nicht öffentlich posten.
