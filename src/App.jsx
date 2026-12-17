import { useEffect, useRef, useState } from 'react';
import { TEAM, pickMember, randomInt } from './teamPicker.js';

const ROLL_DURATION = 1800; // ms, muss zur CSS-Transition passen
const HISTORY_LENGTH = 5;
const INITIAL_ROTATION = { x: -22, y: 32 };
// Leichte Schräglage beim Liegenbleiben, damit der Würfel räumlich wirkt
const REST_TILT = { x: -16, y: 22 };

// Sechs Würfelseiten: Augenzahl, CSS-Klasse und die Würfel-Rotation,
// bei der genau diese Seite nach vorne zeigt.
const FACES = [
  { value: 1, side: 'front', x: 0, y: 0 },
  { value: 6, side: 'back', x: 0, y: 180 },
  { value: 3, side: 'right', x: 0, y: -90 },
  { value: 4, side: 'left', x: 0, y: 90 },
  { value: 2, side: 'top', x: -90, y: 0 },
  { value: 5, side: 'bottom', x: 90, y: 0 },
];

// Position der Augen im 3×3-Raster (1–9) je Augenzahl
const PIPS = {
  1: [5],
  2: [3, 7],
  3: [3, 5, 7],
  4: [1, 3, 7, 9],
  5: [1, 3, 5, 7, 9],
  6: [1, 3, 4, 6, 7, 9],
};

const prefersReducedMotion = () =>
  typeof window !== 'undefined' &&
  window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;

// Nächstes Vielfaches von 360 oberhalb von `current` plus Zielwinkel und Extra-Drehungen
function spinTo(current, target, extraTurns) {
  const base = Math.ceil(current / 360) * 360;
  return base + extraTurns * 360 + target;
}

function initials(name) {
  return name.slice(0, 2).toUpperCase();
}

export default function App() {
  const [rotation, setRotation] = useState(INITIAL_ROTATION);
  const [isRolling, setIsRolling] = useState(false);
  const [winner, setWinner] = useState(null);
  const [landedFace, setLandedFace] = useState(null);
  const [history, setHistory] = useState([]);
  const timeoutRef = useRef(null);
  const drawCounterRef = useRef(0);

  useEffect(() => () => clearTimeout(timeoutRef.current), []);

  const lastPick = history[0]?.name ?? null;
  const [drawCount, setDrawCount] = useState(0);

  function roll() {
    if (isRolling) return; // keine Mehrfachwürfe während der Animation

    // Die Auswahl ist unabhängig von der Würfelseite: zehn Personen, sechs Seiten.
    const picked = pickMember(TEAM, lastPick);
    const faceIndex = randomInt(FACES.length);
    const face = FACES[faceIndex];

    setIsRolling(true);
    setWinner(null);
    setLandedFace(null);
    setRotation((prev) => ({
      x: spinTo(prev.x, face.x, 2 + randomInt(2)) + REST_TILT.x,
      y: spinTo(prev.y, face.y, 2 + randomInt(2)) + REST_TILT.y,
    }));

    timeoutRef.current = setTimeout(
      () => {
        setWinner(picked);
        setLandedFace(faceIndex);
        const id = ++drawCounterRef.current;
        setDrawCount(id);
        setHistory((prev) => [{ id, name: picked }, ...prev].slice(0, HISTORY_LENGTH));
        setIsRolling(false);
      },
      prefersReducedMotion() ? 50 : ROLL_DURATION
    );
  }

  function reset() {
    clearTimeout(timeoutRef.current);
    setIsRolling(false);
    setWinner(null);
    setLandedFace(null);
    setHistory([]);
    setDrawCount(0);
    drawCounterRef.current = 0;
    setRotation(INITIAL_ROTATION);
  }

  return (
    <div className="app">
      <header className="header">
        <span className="badge">Team-Tool</span>
        <h1>Team-Würfel</h1>
        <p className="subtitle">Wer ist als Nächstes dran? Der Würfel entscheidet.</p>
      </header>

      <main className="layout">
        <section className="stage" aria-label="Würfel">
          <div className="scene">
            <div
              className={`cube${isRolling ? ' rolling' : ''}`}
              style={{
                transform: `rotateX(${rotation.x}deg) rotateY(${rotation.y}deg)`,
              }}
            >
              {FACES.map((face, index) => (
                <div key={face.side} className={`face face-${face.side}`}>
                  {winner && landedFace === index ? (
                    <span className="face-name">{winner}</span>
                  ) : (
                    <div className="pips">
                      {Array.from({ length: 9 }, (_, i) => (
                        <span
                          key={i}
                          className={PIPS[face.value].includes(i + 1) ? 'pip' : 'pip empty'}
                        />
                      ))}
                    </div>
                  )}
                </div>
              ))}
            </div>
            <div className={`shadow${isRolling ? ' rolling' : ''}`} />
          </div>

          <div className="result" aria-live="polite">
            {isRolling ? (
              <p className="result-label">Der Würfel rollt …</p>
            ) : winner ? (
              <>
                <p className="result-label">Ausgewählt</p>
                <p className="result-name" key={drawCount}>
                  {winner}
                </p>
              </>
            ) : (
              <p className="result-label">Klicke auf „Würfeln!“, um zu starten.</p>
            )}
          </div>

          <div className="actions">
            <button className="btn btn-primary" onClick={roll} disabled={isRolling}>
              {winner ? 'Nochmal würfeln' : 'Würfeln!'}
            </button>
            <button
              className="btn btn-ghost"
              onClick={reset}
              disabled={!winner && history.length === 0 && !isRolling}
            >
              Zurücksetzen
            </button>
          </div>
        </section>

        <aside className="sidebar">
          <div className="card">
            <h2>
              Team <span className="count">{TEAM.length}</span>
            </h2>
            <ul className="team-list">
              {TEAM.map((name) => (
                <li
                  key={name}
                  className={`member${!isRolling && name === winner ? ' active' : ''}`}
                >
                  <span className="avatar">{initials(name)}</span>
                  {name}
                </li>
              ))}
            </ul>
            <p className="hint">
              Alle haben dieselbe Chance. Die zuletzt gezogene Person wird beim nächsten
              Wurf übersprungen.
            </p>
          </div>

          <div className="card">
            <h2>Letzte Ziehungen</h2>
            {history.length === 0 ? (
              <p className="empty-state">Noch keine Ziehungen.</p>
            ) : (
              <ol className="history">
                {history.map((entry, i) => (
                  <li key={entry.id} className={i === 0 ? 'latest' : ''}>
                    <span className="history-index">#{entry.id}</span>
                    {entry.name}
                  </li>
                ))}
              </ol>
            )}
          </div>
        </aside>
      </main>
    </div>
  );
}
