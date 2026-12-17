export const TEAM = [
  'Francesco',
  'Wanja',
  'Alina',
  'Ben',
  'Alex',
  'Marcel',
  'Hai',
  'Matthias',
  'Oliver',
  'Rolf',
];

/**
 * Gleichverteilte Zufallszahl in [0, max).
 * Nutzt crypto.getRandomValues mit Rejection Sampling (kein Modulo-Bias).
 */
export function randomInt(max) {
  const cryptoObj = globalThis.crypto;
  if (!cryptoObj?.getRandomValues) {
    return Math.floor(Math.random() * max);
  }
  const limit = Math.floor(0x100000000 / max) * max;
  const buf = new Uint32Array(1);
  do {
    cryptoObj.getRandomValues(buf);
  } while (buf[0] >= limit);
  return buf[0] % max;
}

/**
 * Wählt eine Person gleichverteilt aus.
 * Die zuletzt gezogene Person wird ausgeschlossen, solange andere verfügbar sind –
 * alle übrigen Personen haben dann exakt dieselbe Wahrscheinlichkeit.
 */
export function pickMember(members, lastPick) {
  const pool =
    members.length > 1 ? members.filter((name) => name !== lastPick) : members;
  return pool[randomInt(pool.length)];
}
