// Run: node --test web/test/
const test = require('node:test');
const assert = require('node:assert');
const L = require('../logic.js');
const SEEDS = Array.from({ length: 300 }, (_, i) => i * 7919 + 13);

test('patterns: answer fits the repeating unit and options are distinct', () => {
  for (const lvl of [0, 1, 2, 3]) for (const s of SEEDS) {
    const p = L.makePattern(lvl, L.rng(s));
    const ans = p.options[p.answer];
    assert.ok(ans, 'answer present');
    const keys = p.options.map(L.tokenKey);
    assert.strictEqual(new Set(keys).size, keys.length);
    assert.strictEqual(p.options.length, [3, 4, 4, 5][lvl]);
    const u = p.unit.length;
    const full = p.seq.slice(); full[p.blank] = ans;
    for (let i = u; i < full.length; i++) assert.strictEqual(L.tokenKey(full[i]), L.tokenKey(full[i - u]));
    // only one option completes the pattern
    const fits = p.options.filter((o) => { const f = full.slice(); f[p.blank] = o; return f.every((t, i) => i < u || L.tokenKey(t) === L.tokenKey(f[i - u])); });
    assert.strictEqual(fits.length, 1);
    assert.ok(p.seq.length >= 4 && p.seq.length <= 10);
  }
});

test('numbers: one right answer, no negatives', () => {
  for (const lvl of [0, 1, 2, 3]) for (const s of SEEDS) {
    const p = L.makeNumber(lvl, L.rng(s));
    const full = p.seq.slice(); full[p.blank] = p.options[p.answer];
    for (let i = 1; i < 5; i++) assert.strictEqual(p.mul ? full[i] / full[i - 1] : full[i] - full[i - 1], p.step);
    assert.ok(full.every((v) => v >= 0));
    assert.ok(p.options.every((v) => v >= 0));
    assert.strictEqual(new Set(p.options).size, p.options.length);
    if (lvl === 0) assert.ok(Math.max(...full) <= 10);
  }
});

test('odd one out: exactly one item from another category', () => {
  const catOf = (item) => L.CATEGORIES.filter((c) => c.items.some((i) => i.e === item.e));
  for (const lvl of [0, 1, 2, 3]) for (const s of SEEDS) {
    const p = L.makeOdd(lvl, L.rng(s));
    assert.strictEqual(p.items.length, [4, 5, 5, 6][lvl]);
    const inGroup = p.items.filter((it) => catOf(it).some((c) => c.id === p.groupCat.id));
    assert.strictEqual(inGroup.length, p.items.length - 1);
    assert.ok(!inGroup.includes(p.items[p.answer]));
    const fam = (id) => L.CATEGORIES.find((c) => c.id === id).family;
    if (lvl >= 2) assert.strictEqual(fam(p.groupCat.id), fam(p.oddCat.id));
    else assert.notStrictEqual(fam(p.groupCat.id), fam(p.oddCat.id));
  }
});

test('every emoji belongs to one category only', () => {
  const all = L.CATEGORIES.flatMap((c) => c.items.map((i) => i.e));
  assert.strictEqual(new Set(all).size, all.length);
});

test('size order: answer sorts sizes, display is shuffled', () => {
  for (const lvl of [0, 1, 2, 3]) for (const s of SEEDS) {
    const p = L.makeSize(lvl, L.rng(s));
    const tapped = p.answer.map((i) => p.items[i]);
    for (let i = 1; i < tapped.length; i++) assert.ok(p.ascending ? tapped[i] > tapped[i - 1] : tapped[i] < tapped[i - 1]);
    const sorted = p.items.slice().sort((a, b) => a - b);
    assert.notDeepStrictEqual(p.items, sorted);
  }
});

test('maze: perfect maze, goal reachable, walls consistent', () => {
  for (const lvl of [0, 1, 2, 3]) for (const s of SEEDS.slice(0, 100)) {
    const m = L.makeMaze(lvl, L.rng(s));
    assert.ok(L.solveMaze(m) >= m.n - 1 + m.n - 1);
    let open = 0;
    for (let y = 0; y < m.n; y++) for (let x = 0; x < m.n; x++) {
      if (L.canMove(m, x, y, 'E')) { open++; assert.ok(L.canMove(m, x + 1, y, 'W')); }
      if (L.canMove(m, x, y, 'S')) { open++; assert.ok(L.canMove(m, x, y + 1, 'N')); }
    }
    assert.strictEqual(open, m.n * m.n - 1); // tree: one path only
    assert.ok(!L.canMove(m, 0, 0, 'N') && !L.canMove(m, 0, 0, 'W'));
  }
});

test('grid: valid solution, unique, right number of blanks', () => {
  const want = [3, 6, 9, 11];
  for (const lvl of [0, 1, 2, 3]) for (const s of SEEDS.slice(0, 120)) {
    const g = L.makeGrid(lvl, L.rng(s));
    assert.ok(L.isValidGrid(g.solution, g.n, g.boxes));
    assert.strictEqual(L.countSolutions(g.puzzle, g.n, g.boxes, 2), 1);
    const blanks = g.puzzle.filter((v) => v === null).length;
    assert.ok(blanks >= want[lvl] - 3 && blanks <= want[lvl], `blanks ${blanks} at level ${lvl}`);
    g.puzzle.forEach((v, i) => { if (v !== null) assert.strictEqual(v, g.solution[i]); });
  }
});

test('rounds: right length, same seed gives same round, no repeats', () => {
  for (const w of L.WORLDS) for (const lvl of [0, 1, 2, 3]) {
    const a = L.makeRound(w, lvl, 42), b = L.makeRound(w, lvl, 42);
    assert.strictEqual(a.length, L.ROUND_LENGTH[w]);
    assert.deepStrictEqual(a, b);
    assert.strictEqual(new Set(a.map((p) => JSON.stringify(p))).size, a.length);
  }
});

test('stars', () => {
  assert.strictEqual(L.starsFor(0), 3);
  assert.strictEqual(L.starsFor(2), 2);
  assert.strictEqual(L.starsFor(5), 1);
});

test('rewards: stickers unique, ranks climb, daily mix repeatable', () => {
  assert.strictEqual(L.STICKERS.length, 24);
  assert.strictEqual(new Set(L.STICKERS.map((s) => s.e)).size, 24);
  assert.strictEqual(L.rankFor(0).index, 0);
  assert.strictEqual(L.rankFor(20).index, 1);
  assert.strictEqual(L.rankFor(108).index, L.RANKS.length - 1);
  assert.strictEqual(L.rankFor(108).next, null);
  assert.strictEqual(L.MAX_STARS, 120);
  assert.strictEqual(L.rankFor(5).toNext, 15);
  assert.strictEqual(L.nextSticker([]).id, 0);
  assert.strictEqual(L.nextSticker([0, 1]).id, 2);
  assert.strictEqual(L.nextSticker(L.STICKERS.map((s) => s.id)), null);
  for (const lvl of [0, 1, 2, 3]) {
    const a = L.makeDaily('2026-12-19', lvl), b = L.makeDaily('2026-12-19', lvl);
    assert.strictEqual(a.length, 5);
    assert.deepStrictEqual(a, b);
    assert.strictEqual(new Set(a.map((p) => p.type)).size, 5);
  }
  assert.notDeepStrictEqual(L.makeDaily('2026-12-19', 0), L.makeDaily('2026-12-20', 0));
  const lamps = L.weekLamps(['2026-12-19', '2026-12-17'], new Date(2026, 11, 19));
  assert.deepStrictEqual(lamps, [false, false, false, false, true, false, true]);
  assert.strictEqual(L.dayKey(new Date(2026, 0, 5)), '2026-01-05');
});

test('turn: exactly one option is the same picture (turned at medium and hard)', () => {
  for (const lvl of [0, 1, 2, 3]) for (const s of SEEDS) {
    const p = L.makeTurn(lvl, L.rng(s));
    const keys = p.options.map(L.cellsKey);
    assert.strictEqual(new Set(keys).size, keys.length);
    assert.strictEqual(p.options.length, [3, 4, 4, 5][lvl]);
    const same = lvl === 0 ? [L.cellsKey(p.target)] : L.rotations(p.target).map(L.cellsKey);
    const matches = keys.filter((k) => same.includes(k));
    assert.strictEqual(matches.length, 1);
    assert.strictEqual(keys[p.answer], matches[0]);
    if (lvl > 0) assert.notStrictEqual(keys[p.answer], L.cellsKey(p.target)); // really turned
    if (lvl >= 2) { // the mirror trap is there
      const mir = L.allTransforms(p.target).slice(4).map(L.cellsKey);
      assert.ok(keys.some((k) => mir.includes(k)));
    }
    p.options.forEach((o) => assert.strictEqual(o.length, [3, 4, 5, 6][lvl]));
  }
});

test('count: the answer is the real count', () => {
  for (const lvl of [0, 1, 2, 3]) for (const s of SEEDS) {
    const p = L.makeCount(lvl, L.rng(s));
    const key = (t) => t.e || L.tokenKey(t);
    const n = p.items.filter((t) => key(t) === key(p.target)).length;
    const want = p.mode === 'diff' ? n - p.items.filter((t) => key(t) === key(p.other)).length : n;
    assert.strictEqual(p.options[p.answer], want);
    assert.ok(want >= 1);
    assert.strictEqual(new Set(p.options).size, p.options.length);
    assert.ok(p.options.every((v) => v >= 0));
    assert.ok(p.items.length <= (lvl === 3 ? 16 : 12), `items ${p.items.length}`);
  }
});

test('balance: scales give one heaviest (or lightest) block', () => {
  for (const lvl of [0, 1, 2, 3]) for (const s of SEEDS) {
    const p = L.makeBalance(lvl, L.rng(s));
    const k = lvl + 2;
    assert.strictEqual(p.items.length, k);
    assert.strictEqual(p.scales.length, k - 1);
    // what the child can work out from the scales alone
    const heavierThan = new Map([...Array(k).keys()].map((i) => [i, new Set()]));
    for (const sc of p.scales) heavierThan.get(sc.heavy).add(sc.light);
    let changed = true;
    while (changed) { changed = false; for (const [i, set] of heavierThan) for (const j of [...set]) for (const x of heavierThan.get(j)) if (!set.has(x)) { set.add(x); changed = true; } }
    const ans = p.options[p.answer];
    if (p.ask === 'lightest') assert.ok([...Array(k).keys()].every((j) => j === ans || heavierThan.get(j).has(ans)));
    else assert.strictEqual(heavierThan.get(ans).size, k - 1);
    p.scales.forEach((sc) => assert.ok(p.rank[sc.heavy] < p.rank[sc.light]));
  }
});

test('sprint: gets harder, points grow with combos', () => {
  assert.deepStrictEqual([0, 3, 4, 8, 12, 40].map(L.sprintLevel), [0, 0, 1, 2, 3, 3]);
  assert.deepStrictEqual([1, 2, 3, 5, 9].map(L.sprintPoints), [10, 15, 20, 30, 30]);
  const r = L.rng(9);
  for (let c = 0; c < 30; c++) { const p = L.makeSprintPuzzle(c, r); assert.ok(L.SPRINT_WORLDS.includes(p.type === 'number' ? 'number' : p.type)); }
});

test('maze hint: following the hint always reaches the lamp', () => {
  for (const lvl of [0, 1, 2, 3]) for (const s of SEEDS.slice(0, 40)) {
    const m = L.makeMaze(lvl, L.rng(s));
    let x = 0, y = 0, steps = 0;
    const D = { N: [0, -1], E: [1, 0], S: [0, 1], W: [-1, 0] };
    while (!(x === m.n - 1 && y === m.n - 1)) { const d = L.mazeNextDir(m, x, y); assert.ok(L.canMove(m, x, y, d)); x += D[d][0]; y += D[d][1]; steps++; }
    assert.strictEqual(steps, L.solveMaze(m));
  }
});

test('kolam: the answer is the mirror image, the unflipped copy is a trap, at every level', () => {
  for (let level = 0; level < L.LEVELS; level++) {
    for (let seed = 1; seed <= 40; seed++) {
      for (const p of L.makeRound('kolam', level, seed)) {
        const want = [...p.shown, ...p.shown.map((c) => L.kolamMirror(p.n, p.axis, c))];
        assert.equal(L.cellsKey(p.options[p.answer]), L.cellsKey(want));
        assert.equal(new Set(p.options.map(L.cellsKey)).size, p.options.length);
        assert.equal(p.options.length, level === 0 || level === 1 ? 3 : 4);
        const half = p.axis === 'v' ? (c) => c % p.n < p.n / 2 : (c) => Math.floor(c / p.n) < p.n / 2;
        for (const o of p.options) assert.equal(L.cellsKey(o.filter(half)), L.cellsKey(p.shown));
        const copy = p.shown.map((c) => (p.axis === 'v' ? c + p.n / 2 : c + (p.n / 2) * p.n));
        assert.ok(p.options.some((o) => L.cellsKey(o) === L.cellsKey([...p.shown, ...copy])), 'copy trap present');
      }
    }
  }
});

test('Tamil numerals, festival dates and the weekly summary', () => {
  assert.equal(L.tamilDigits(10), '௧௦');
  assert.equal(L.tamilDigits(7), '௭');
  assert.equal(L.festivalFor('auto', new Date(2027, 0, 15)), 'pongal');
  assert.equal(L.festivalFor('auto', new Date(2027, 0, 18)), null);
  assert.equal(L.festivalFor('off', new Date(2027, 0, 15)), null);
  assert.equal(L.festivalFor('deepavali', new Date(2027, 5, 1)), 'deepavali');
  const wk = L.weekSummary({ '2026-12-19': { rounds: 2, solved: 9, mistakes: 1 }, '2026-12-12': { rounds: 5, solved: 20 }, '2026-12-14': { rounds: 1, solved: 4, mistakes: 0 } }, new Date(2026, 11, 19));
  assert.equal(wk.days.length, 7);
  assert.equal(wk.daysPlayed, 2); // the 12th is older than 7 days
  assert.equal(wk.rounds, 3);
  assert.equal(wk.solved, 13);
  for (const w of L.WORLDS) assert.ok(L.SKILLS[w], w);
});
