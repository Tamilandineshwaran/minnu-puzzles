/* Puzzle logic for the Minmini puzzle game. Pure functions, no DOM.
   Works in the browser (window.PuzzleLogic) and in Node (module.exports).
   The Flutter app (lib/logic/) uses the same rules. */
(function (root) {
  'use strict';

  // ---------- seeded random ----------
  function rng(seed) {
    let a = seed >>> 0;
    const next = function () {
      a = (a + 0x6D2B79F5) >>> 0;
      let t = a;
      t = Math.imul(t ^ (t >>> 15), t | 1);
      t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
    next.int = (n) => Math.floor(next() * n);             // 0..n-1
    next.range = (lo, hi) => lo + Math.floor(next() * (hi - lo + 1)); // lo..hi
    next.pick = (arr) => arr[Math.floor(next() * arr.length)];
    next.shuffle = (arr) => {
      const a2 = arr.slice();
      for (let i = a2.length - 1; i > 0; i--) {
        const j = Math.floor(next() * (i + 1));
        [a2[i], a2[j]] = [a2[j], a2[i]];
      }
      return a2;
    };
    return next;
  }

  // ---------- shared data ----------
  const SHAPES = [
    { id: 'circle', en: 'circle', ta: 'வட்டம்' },
    { id: 'square', en: 'square', ta: 'சதுரம்' },
    { id: 'triangle', en: 'triangle', ta: 'முக்கோணம்' },
    { id: 'star', en: 'star', ta: 'நட்சத்திரம்' },
    { id: 'heart', en: 'heart', ta: 'இதயம்' },
    { id: 'diamond', en: 'diamond', ta: 'சாய்சதுரம்' },
  ];
  const COLORS = [
    { id: 'red', hex: '#e63946', en: 'red', ta: 'சிவப்பு' },
    { id: 'blue', hex: '#2a6fdb', en: 'blue', ta: 'நீலம்' },
    { id: 'yellow', hex: '#f2b705', en: 'yellow', ta: 'மஞ்சள்' },
    { id: 'green', hex: '#2a9d5c', en: 'green', ta: 'பச்சை' },
    { id: 'purple', hex: '#8e44ad', en: 'purple', ta: 'ஊதா' },
    { id: 'orange', hex: '#f77f00', en: 'orange', ta: 'ஆரஞ்சு' },
  ];
  const tokenKey = (t) => t.shape + '|' + t.color;

  // family groups categories that overlap (all animals are animals, etc.)
  const CATEGORIES = [
    { id: 'fruit', family: 'food', en: 'fruits', ta: 'பழங்கள்', items: [
      ['🍎', 'apple', 'ஆப்பிள்'], ['🍌', 'banana', 'வாழைப்பழம்'], ['🍇', 'grapes', 'திராட்சை'],
      ['🍊', 'orange', 'ஆரஞ்சு'], ['🍉', 'watermelon', 'தர்பூசணி'], ['🥭', 'mango', 'மாம்பழம்'], ['🍍', 'pineapple', 'அன்னாசி']] },
    { id: 'veg', family: 'food', en: 'vegetables', ta: 'காய்கறிகள்', items: [
      ['🥕', 'carrot', 'கேரட்'], ['🍆', 'brinjal', 'கத்தரிக்காய்'], ['🥔', 'potato', 'உருளைக்கிழங்கு'],
      ['🌽', 'corn', 'சோளம்'], ['🥦', 'broccoli', 'ப்ரோக்கோலி'], ['🧅', 'onion', 'வெங்காயம்'], ['🌶️', 'chilli', 'மிளகாய்']] },
    { id: 'land', family: 'animal', en: 'animals that live on land', ta: 'நிலத்தில் வாழும் விலங்குகள்', items: [
      ['🐄', 'cow', 'பசு'], ['🐒', 'monkey', 'குரங்கு'], ['🐯', 'tiger', 'புலி'], ['🐶', 'dog', 'நாய்'],
      ['🐱', 'cat', 'பூனை'], ['🐐', 'goat', 'ஆடு'], ['🦁', 'lion', 'சிங்கம்']] },
    { id: 'water', family: 'animal', en: 'animals that live in water', ta: 'நீரில் வாழும் உயிரினங்கள்', items: [
      ['🐟', 'fish', 'மீன்'], ['🐬', 'dolphin', 'டால்பின்'], ['🐙', 'octopus', 'ஆக்டோபஸ்'],
      ['🦀', 'crab', 'நண்டு'], ['🐳', 'whale', 'திமிங்கலம்'], ['🦈', 'shark', 'சுறா']] },
    { id: 'fly', family: 'animal', en: 'creatures that fly', ta: 'பறக்கும் உயிரினங்கள்', items: [
      ['🐦', 'bird', 'பறவை'], ['🦋', 'butterfly', 'வண்ணத்துப்பூச்சி'], ['🐝', 'bee', 'தேனீ'],
      ['🦜', 'parrot', 'கிளி'], ['🦅', 'eagle', 'கழுகு'], ['🦉', 'owl', 'ஆந்தை']] },
    { id: 'vehicle', family: 'vehicle', en: 'vehicles', ta: 'வாகனங்கள்', items: [
      ['🚗', 'car', 'மகிழுந்து'], ['🚌', 'bus', 'பேருந்து'], ['🚲', 'bicycle', 'மிதிவண்டி'],
      ['🚂', 'train', 'தொடர்வண்டி'], ['🛺', 'auto rickshaw', 'ஆட்டோ'], ['🚜', 'tractor', 'டிராக்டர்']] },
    { id: 'sky', family: 'sky', en: 'things in the sky', ta: 'வானில் இருப்பவை', items: [
      ['☀️', 'sun', 'சூரியன்'], ['🌙', 'moon', 'நிலா'], ['⭐', 'star', 'நட்சத்திரம்'],
      ['☁️', 'cloud', 'மேகம்'], ['🌈', 'rainbow', 'வானவில்']] },
    { id: 'clothes', family: 'clothes', en: 'clothes', ta: 'உடைகள்', items: [
      ['👕', 'shirt', 'சட்டை'], ['👗', 'frock', 'கவுன்'], ['👖', 'trousers', 'கால்சட்டை'],
      ['🧦', 'socks', 'காலுறை'], ['🧢', 'cap', 'தொப்பி'], ['👟', 'shoe', 'காலணி']] },
  ].map((c) => ({ ...c, items: c.items.map(([e, en, ta]) => ({ e, en, ta })) }));

  const WORLDS = ['pattern', 'number', 'odd', 'size', 'maze', 'grid', 'turn', 'count', 'balance', 'kolam'];
  const ROUND_LENGTH = { pattern: 5, number: 5, odd: 5, size: 5, maze: 3, grid: 3, turn: 5, count: 5, balance: 5, kolam: 5 };

  // ---------- 1. patterns ----------
  const PATTERN_UNITS = [['AB', 'AAB'], ['ABC', 'ABB', 'AABB'], ['ABCD', 'ABBC', 'ABAC'], ['ABCDE', 'AABBC', 'ABCAD']];

  function makePattern(level, r) {
    const unit = r.pick(PATTERN_UNITS[level]);
    const letters = [...new Set(unit.split(''))];
    const k = letters.length;
    let tokens;
    if (level < 2) {
      const shapes = r.shuffle(SHAPES).slice(0, k);
      const colors = r.shuffle(COLORS).slice(0, k);
      tokens = shapes.map((s, i) => ({ shape: s.id, color: colors[i].id }));
    } else if (level === 3) { // master: tokens share shapes and colours, so look closely
      const sh = r.shuffle(SHAPES).slice(0, 3), co = r.shuffle(COLORS).slice(0, 3);
      tokens = r.shuffle(sh.flatMap((a) => co.map((b) => ({ shape: a.id, color: b.id })))).slice(0, k);
    } else if (r() < 0.5) { // hard: only colour changes
      const s = r.pick(SHAPES).id;
      tokens = r.shuffle(COLORS).slice(0, k).map((c) => ({ shape: s, color: c.id }));
    } else { // hard: only shape changes
      const c = r.pick(COLORS).id;
      tokens = r.shuffle(SHAPES).slice(0, k).map((s) => ({ shape: s.id, color: c }));
    }
    const byLetter = {};
    letters.forEach((l, i) => { byLetter[l] = tokens[i]; });
    let reps = Math.max(2, Math.ceil(6 / unit.length));
    if (unit.length * reps > 10) reps = 2;
    const full = [];
    for (let i = 0; i < reps; i++) for (const ch of unit) full.push(byLetter[ch]);
    const blank = level < 2 ? full.length - 1 : r.range(unit.length, full.length - 1);
    const answerTok = full[blank];
    const nOpts = level === 0 ? 3 : level === 3 ? 5 : 4;
    const pool = r.shuffle(tokens.filter((t) => tokenKey(t) !== tokenKey(answerTok)));
    const opts = [answerTok, ...pool];
    // fill with fresh tokens sharing the hard-level attribute when possible
    let guard = 0;
    while (opts.length < nOpts && guard++ < 200) {
      const t = level >= 2 && level !== 3
        ? (tokens.every((x) => x.shape === tokens[0].shape)
          ? { shape: tokens[0].shape, color: r.pick(COLORS).id }
          : { shape: r.pick(SHAPES).id, color: tokens[0].color })
        : { shape: r.pick(SHAPES).id, color: r.pick(COLORS).id };
      if (!opts.some((o) => tokenKey(o) === tokenKey(t))) opts.push(t);
    }
    const options = r.shuffle(opts.slice(0, nOpts));
    return {
      type: 'pattern', unit,
      seq: full.map((t, i) => (i === blank ? null : t)),
      blank, options,
      answer: options.findIndex((o) => tokenKey(o) === tokenKey(answerTok)),
    };
  }

  // ---------- 2. number sequences ----------
  function makeNumber(level, r) {
    let start, step;
    if (level === 0) { step = 1; start = r.range(1, 6); }
    else if (level === 1) {
      const kind = r.int(3);
      if (kind === 0) { step = 2; start = r.range(1, 10); }
      else if (kind === 1) { step = -1; start = r.range(8, 20); }
      else { step = 1; start = r.range(10, 15); }
    } else if (level === 2) {
      step = r.pick([3, 4, 5, 10, -2, -5]);
      if (step > 0) start = r.range(step === 10 ? 10 : 1, step === 10 ? 50 : 30);
      else start = r.range(-step * 4 + 1, -step * 4 + 30);
    } else if (r() < 0.35) { // master: doubling
      const st = r.range(1, 6);
      const terms = [0, 1, 2, 3, 4].map((i) => st * 2 ** i);
      return finishNumber(terms, 2, true, r.int(5), level, r);
    } else {
      step = r.pick([6, 7, 8, 9, 11, 12, 15, -3, -4, -6, -7]);
      start = step > 0 ? r.range(1, 40) : r.range(-step * 4 + 1, -step * 4 + 40);
    }
    const terms = [0, 1, 2, 3, 4].map((i) => start + i * step);
    return finishNumber(terms, step, false, level === 0 ? 4 : r.int(5), level, r);
  }
  function finishNumber(terms, step, mul, blank, level, r) {
    const ans = terms[blank];
    const cand = r.shuffle(mul ? [ans + 1, ans - 1, ans + 2, ans * 2, Math.floor(ans / 2) + 1, ans + terms[0]] : [ans + 1, ans - 1, ans + step, ans - step, ans + 2, ans - 2, ans + 10, ans - 10]);
    const opts = [ans];
    for (const c of cand) {
      if (opts.length >= (level === 0 ? 3 : 4)) break;
      if (c >= 0 && !opts.includes(c) && !terms.includes(c)) opts.push(c);
    }
    let extra = 1;
    while (opts.length < (level === 0 ? 3 : 4)) {
      const c = ans + extra * 3;
      if (!opts.includes(c) && !terms.includes(c)) opts.push(c);
      extra++;
    }
    const options = r.shuffle(opts);
    return { type: 'number', step, mul, seq: terms.map((t, i) => (i === blank ? null : t)), blank, options, answer: options.indexOf(ans) };
  }

  // ---------- 3. odd one out ----------
  function makeOdd(level, r) {
    const groupCat = r.pick(CATEGORIES);
    const others = CATEGORIES.filter((c) => c.id !== groupCat.id &&
      (level >= 2 ? c.family === groupCat.family : c.family !== groupCat.family));
    let oddCat;
    if (others.length === 0) return makeOdd(level, r); // category with no sibling at hard level
    oddCat = r.pick(others);
    const nGroup = [3, 4, 4, 5][level];
    const group = r.shuffle(groupCat.items).slice(0, nGroup);
    const odd = r.pick(oddCat.items);
    const items = r.shuffle([...group, odd]);
    return {
      type: 'odd', items, answer: items.indexOf(odd),
      groupCat: { id: groupCat.id, en: groupCat.en, ta: groupCat.ta },
      oddCat: { id: oddCat.id, en: oddCat.en, ta: oddCat.ta },
    };
  }

  // ---------- 4. size order ----------
  const SIZE_SETS = [[[0.35, 0.65, 1.0]], [[0.3, 0.5, 0.75, 1.0]], [[0.3, 0.45, 0.6, 0.8, 1.0]], [[0.25, 0.38, 0.5, 0.63, 0.8, 1.0]]];

  function makeSize(level, r) {
    const sizes = r.pick(SIZE_SETS[level]);
    const token = { shape: r.pick(SHAPES).id, color: r.pick(COLORS).id };
    const ascending = level < 2 ? true : r() < 0.5;
    // (master uses 6 sizes that are closer together)
    let order;
    do { order = r.shuffle(sizes.map((_, i) => i)); } while (order.every((v, i) => v === i) || order.every((v, i) => v === sizes.length - 1 - i));
    const items = order.map((si) => sizes[si]);
    // answer = display indices in the order they must be tapped
    const answer = items.map((s, i) => [s, i]).sort((a, b) => (ascending ? a[0] - b[0] : b[0] - a[0])).map((p) => p[1]);
    return { type: 'size', token, items, ascending, answer };
  }

  // ---------- 5. maze ----------
  const N = 1, E = 2, S = 4, W = 8;
  const DIRS = { N: [0, -1, N, S], E: [1, 0, E, W], S: [0, 1, S, N], W: [-1, 0, W, E] };
  const MAZE_SIZE = [4, 5, 7, 9];

  function makeMaze(level, r, sizeOverride) {
    const n = sizeOverride || MAZE_SIZE[level];
    const walls = Array.from({ length: n * n }, () => N | E | S | W);
    const seen = new Array(n * n).fill(false);
    const stack = [[0, 0]];
    seen[0] = true;
    while (stack.length) {
      const [x, y] = stack[stack.length - 1];
      const nbrs = Object.values(DIRS).filter(([dx, dy]) => {
        const nx = x + dx, ny = y + dy;
        return nx >= 0 && ny >= 0 && nx < n && ny < n && !seen[ny * n + nx];
      });
      if (!nbrs.length) { stack.pop(); continue; }
      const [dx, dy, bit, opp] = r.pick(nbrs);
      const nx = x + dx, ny = y + dy;
      walls[y * n + x] &= ~bit;
      walls[ny * n + nx] &= ~opp;
      seen[ny * n + nx] = true;
      stack.push([nx, ny]);
    }
    return { type: 'maze', n, walls, start: [0, 0], goal: [n - 1, n - 1] };
  }

  function canMove(maze, x, y, dir) {
    const [dx, dy, bit] = DIRS[dir];
    const nx = x + dx, ny = y + dy;
    if (nx < 0 || ny < 0 || nx >= maze.n || ny >= maze.n) return false;
    return (maze.walls[y * maze.n + x] & bit) === 0;
  }

  function solveMaze(maze) { // BFS, returns path length in moves or -1
    const n = maze.n, dist = new Array(n * n).fill(-1);
    dist[0] = 0;
    const q = [[0, 0]];
    while (q.length) {
      const [x, y] = q.shift();
      for (const d of Object.keys(DIRS)) {
        if (!canMove(maze, x, y, d)) continue;
        const nx = x + DIRS[d][0], ny = y + DIRS[d][1];
        if (dist[ny * n + nx] < 0) { dist[ny * n + nx] = dist[y * n + x] + 1; q.push([nx, ny]); }
      }
    }
    return dist[(n - 1) * n + (n - 1)];
  }

  // First step on the shortest way from (x, y) to the lamp, for hints.
  function mazeNextDir(maze, x, y) {
    const n = maze.n, prev = new Map([[y * n + x, null]]), q = [[x, y]];
    while (q.length) {
      const [cx, cy] = q.shift();
      for (const d of Object.keys(DIRS)) {
        if (!canMove(maze, cx, cy, d)) continue;
        const k = (cy + DIRS[d][1]) * n + cx + DIRS[d][0];
        if (!prev.has(k)) { prev.set(k, [cy * n + cx, d]); q.push([cx + DIRS[d][0], cy + DIRS[d][1]]); }
      }
    }
    let k = n * n - 1, first = null;
    while (prev.get(k)) { const [pk, d] = prev.get(k); first = d; k = pk; }
    return first;
  }

  // ---------- 6. grid (mini sudoku with shapes) ----------
  const GRID_CFG = [{ n: 3, boxes: false, blanks: 3 }, { n: 4, boxes: false, blanks: 6 }, { n: 4, boxes: true, blanks: 9 }, { n: 4, boxes: true, blanks: 11 }];

  function isValidGrid(g, n, boxes) {
    for (let i = 0; i < n; i++) {
      const row = new Set(), col = new Set();
      for (let j = 0; j < n; j++) { row.add(g[i * n + j]); col.add(g[j * n + i]); }
      if (row.size !== n || col.size !== n) return false;
    }
    if (boxes) {
      for (let b = 0; b < 4; b++) {
        const bx = (b % 2) * 2, by = Math.floor(b / 2) * 2, s = new Set();
        for (let dy = 0; dy < 2; dy++) for (let dx = 0; dx < 2; dx++) s.add(g[(by + dy) * n + bx + dx]);
        if (s.size !== 4) return false;
      }
    }
    return true;
  }

  function fits(g, n, boxes, idx, v) {
    const x = idx % n, y = Math.floor(idx / n);
    for (let i = 0; i < n; i++) if (g[y * n + i] === v || g[i * n + x] === v) return false;
    if (boxes) {
      const bx = x - (x % 2), by = y - (y % 2);
      for (let dy = 0; dy < 2; dy++) for (let dx = 0; dx < 2; dx++) if (g[(by + dy) * n + bx + dx] === v) return false;
    }
    return true;
  }

  function countSolutions(puzzle, n, boxes, limit) {
    const g = puzzle.slice();
    let count = 0;
    (function go() {
      if (count >= limit) return;
      const idx = g.indexOf(null);
      if (idx < 0) { count++; return; }
      for (let v = 0; v < n; v++) {
        if (fits(g, n, boxes, idx, v)) { g[idx] = v; go(); g[idx] = null; if (count >= limit) return; }
      }
    })();
    return count;
  }

  function makeGrid(level, r) {
    const { n, boxes, blanks } = GRID_CFG[level];
    let base;
    if (boxes) base = [[0, 1, 2, 3], [2, 3, 0, 1], [1, 0, 3, 2], [3, 2, 1, 0]];
    else base = Array.from({ length: n }, (_, y) => Array.from({ length: n }, (_, x) => (x + y) % n));
    let rows, cols;
    if (boxes) {
      const band = () => { const bands = r.shuffle([0, 1]); return bands.flatMap((b) => r.shuffle([b * 2, b * 2 + 1])); };
      rows = band(); cols = band();
    } else { rows = r.shuffle([...Array(n).keys()]); cols = r.shuffle([...Array(n).keys()]); }
    const sym = r.shuffle([...Array(n).keys()]);
    const solution = [];
    for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) solution.push(sym[base[rows[y]][cols[x]]]);
    const puzzle = solution.slice();
    let removed = 0;
    for (const idx of r.shuffle([...Array(n * n).keys()])) {
      if (removed >= blanks) break;
      const keep = puzzle[idx];
      puzzle[idx] = null;
      if (countSolutions(puzzle, n, boxes, 2) === 1) removed++;
      else puzzle[idx] = keep;
    }
    const shapes = r.shuffle(SHAPES).slice(0, n), colors = r.shuffle(COLORS).slice(0, n);
    const symbols = shapes.map((s, i) => ({ shape: s.id, color: colors[i].id }));
    return { type: 'grid', n, boxes, solution, puzzle, symbols };
  }


  // ---------- 7. turn the picture (3x3 dot pictures, rotation and mirror) ----------
  const rot90 = (cells) => cells.map((i) => (i % 3) * 3 + (2 - Math.floor(i / 3))).sort((a, b) => a - b);
  const mirror = (cells) => cells.map((i) => Math.floor(i / 3) * 3 + (2 - (i % 3))).sort((a, b) => a - b);
  const cellsKey = (cells) => cells.slice().sort((a, b) => a - b).join(',');
  function rotations(cells) { const out = [cells.slice().sort((a, b) => a - b)]; for (let i = 0; i < 3; i++) out.push(rot90(out[out.length - 1])); return out; }
  function allTransforms(cells) { return [...rotations(cells), ...rotations(mirror(cells))]; }
  function randomCells(k, r) { return r.shuffle([0, 1, 2, 3, 4, 5, 6, 7, 8]).slice(0, k).sort((a, b) => a - b); }

  function makeTurn(level, r) {
    const k = [3, 4, 5, 6][level];
    let target;
    do { target = randomCells(k, r); } while (new Set(allTransforms(target).map(cellsKey)).size !== 8); // turns and mirror all look different
    const answer = level === 0 ? target : rotations(target)[r.range(1, 3)];
    const banned = new Set(allTransforms(target).map(cellsKey));
    const opts = [answer];
    if (level >= 2) opts.push(rotations(mirror(target))[r.range(0, 3)]); // the mirror picture is the trap
    let guard = 0;
    while (opts.length < [3, 4, 4, 5][level] && guard++ < 500) {
      const c = randomCells(k, r);
      const key = cellsKey(c);
      if (banned.has(key) || opts.some((o) => cellsKey(o) === key)) continue;
      opts.push(c);
    }
    const options = r.shuffle(opts);
    return { type: 'turn', target, color: r.pick(COLORS).id, options, answer: options.findIndex((o) => cellsKey(o) === cellsKey(answer)), turned: level > 0 };
  }

  // ---------- 8. count ----------
  function numberOptions(ans, n, r, min) {
    const opts = [ans];
    for (const c of r.shuffle([ans + 1, ans - 1, ans + 2, ans - 2, ans + 3])) { if (opts.length >= n) break; if (c >= min && !opts.includes(c)) opts.push(c); }
    let x = ans + 4; while (opts.length < n) { if (!opts.includes(x)) opts.push(x); x++; }
    return r.shuffle(opts);
  }
  function makeCount(level, r) {
    if (level === 0) {
      const item = r.pick(r.pick(CATEGORIES).items);
      const n = r.range(2, 6);
      const options = numberOptions(n, 3, r, 1);
      return { type: 'count', mode: 'one', items: Array.from({ length: n }, () => ({ e: item.e })), target: { e: item.e }, options, answer: options.indexOf(n) };
    }
    if (level === 1) {
      const target = { shape: r.pick(SHAPES).id, color: r.pick(COLORS).id };
      const n = r.range(3, 8), total = r.range(Math.max(9, n + 3), 12);
      const items = Array.from({ length: n }, () => target);
      while (items.length < total) {
        const t = r() < 0.5 ? { shape: target.shape, color: r.pick(COLORS).id } : { shape: r.pick(SHAPES).id, color: target.color };
        if (tokenKey(t) !== tokenKey(target)) items.push(t);
      }
      const options = numberOptions(n, 4, r, 1);
      return { type: 'count', mode: 'one', items: r.shuffle(items), target, options, answer: options.indexOf(n) };
    }
    const shapes = r.shuffle(SHAPES), colors = r.shuffle(COLORS);
    const a = { shape: shapes[0].id, color: colors[0].id }, b = { shape: shapes[1].id, color: colors[1].id };
    const max = level === 3 ? 16 : 12;
    const na = level === 3 ? r.range(6, 10) : r.range(4, 8), nb = r.range(1, Math.min(na - 1, max - na)), diff = na - nb;
    const extra = level === 3 ? Array.from({ length: Math.min(3, max - na - nb) }, () => ({ shape: a.shape, color: b.color })) : []; // look-alikes
    const items = r.shuffle([...Array(na).fill(a), ...Array(nb).fill(b), ...extra]);
    const options = numberOptions(diff, 4, r, 0);
    return { type: 'count', mode: 'diff', items, target: a, other: b, options, answer: options.indexOf(diff) };
  }

  // ---------- 9. balance scale ----------
  // rank 0 = heaviest. Each scale shows a heavier and a lighter block next in the chain.
  function makeBalance(level, r) {
    const k = level + 2;
    const shapes = r.shuffle(SHAPES), colors = r.shuffle(COLORS);
    const items = Array.from({ length: k }, (_, i) => ({ shape: shapes[i].id, color: colors[i].id }));
    const rank = r.shuffle([...Array(k).keys()]); // rank[item] = weight order, 0 heaviest
    const byRank = [...Array(k).keys()].sort((x, y) => rank[x] - rank[y]);
    const scales = r.shuffle(byRank.slice(0, -1).map((heavy, i) => ({ heavy, light: byRank[i + 1], heavyLeft: r() < 0.5 })));
    const ask = level === 0 ? 'heavier' : level === 1 ? 'heaviest' : (r() < 0.5 ? 'heaviest' : 'lightest');
    const ansItem = ask === 'lightest' ? byRank[k - 1] : byRank[0];
    const options = r.shuffle([...Array(k).keys()]);
    return { type: 'balance', items, scales, ask, options, answer: options.indexOf(ansItem), rank };
  }

  // ---------- rounds & scoring ----------
  const MAKERS = { pattern: makePattern, number: makeNumber, odd: makeOdd, size: makeSize, maze: makeMaze, grid: makeGrid, turn: makeTurn, count: makeCount, balance: makeBalance, kolam: makeKolam };

  // ---------- kolam: finish the picture so both sides match ----------
  // A dot grid (n x n). The shown half is drawn; each option is a whole kolam.
  // The right one is the mirror image. Traps: the half copied without flipping,
  // and (from medium) a mirror with one petal wrong.
  const KOLAM_CFG = [
    { n: 4, axes: ['v'], fill: [3, 4], opts: 3, near: 0 },
    { n: 4, axes: ['v', 'h'], fill: [4, 5], opts: 3, near: 1 },
    { n: 6, axes: ['v', 'h'], fill: [6, 8], opts: 4, near: 1 },
    { n: 6, axes: ['v', 'h'], fill: [7, 9], opts: 4, near: 2 },
  ];
  function kolamMirror(n, axis, c) { const x = c % n, y = Math.floor(c / n); return axis === 'v' ? y * n + (n - 1 - x) : (n - 1 - y) * n + x; }
  function kolamShift(n, axis, c) { return axis === 'v' ? c + n / 2 : c + (n / 2) * n; }
  function kolamShownSide(n, axis) { const out = []; for (let c = 0; c < n * n; c++) { const x = c % n, y = Math.floor(c / n); if ((axis === 'v' ? x : y) < n / 2) out.push(c); } return out; }
  const sortNum = (a) => a.slice().sort((p, q) => p - q);
  function makeKolam(level, r) {
    const cfg = KOLAM_CFG[level], n = cfg.n, axis = r.pick(cfg.axes);
    const side = kolamShownSide(n, axis);
    for (;;) {
      const shown = sortNum(r.shuffle(side).slice(0, r.range(cfg.fill[0], cfg.fill[1])));
      const mirror = shown.map((c) => kolamMirror(n, axis, c));
      const copy = shown.map((c) => kolamShift(n, axis, c));
      if (cellsKey(mirror) === cellsKey(copy)) continue; // the copy trap must look different
      const hidden = side.map((c) => kolamMirror(n, axis, c));
      const wrongs = [copy];
      for (let k = 0; k < cfg.near; k++) {
        const flip = r.pick(hidden);
        const m = new Set(mirror); if (m.has(flip)) m.delete(flip); else m.add(flip);
        wrongs.push([...m]);
      }
      while (wrongs.length < cfg.opts - 1) wrongs.push(r.shuffle(hidden).slice(0, r.range(2, Math.max(2, shown.length))));
      const halves = [mirror, ...wrongs].map(sortNum);
      const keys = new Set(halves.map(cellsKey));
      if (keys.size !== halves.length) continue;
      const order = r.shuffle(halves.map((_, i) => i));
      return { type: 'kolam', n, axis, shown, options: order.map((i) => sortNum([...shown, ...halves[i]])), answer: order.indexOf(0) };
    }
  }

  function makeRound(world, level, seed) {
    const r = rng(seed);
    const out = [];
    const seenKeys = new Set();
    let guard = 0;
    while (out.length < ROUND_LENGTH[world] && guard++ < 100) {
      const p = MAKERS[world](level, r);
      const key = JSON.stringify(p);
      if (seenKeys.has(key)) continue; // no repeats within a round
      seenKeys.add(key);
      out.push(p);
    }
    return out;
  }


  // ---------- Tamil numerals, festivals, parent summary ----------
  const TAMIL_DIGITS = '௦௧௨௩௪௫௬௭௮௯';
  // Writes the digits of a number in Tamil numerals (place value, as schools teach today).
  const tamilDigits = (v) => String(v).replace(/[0-9]/g, (d) => TAMIL_DIGITS[+d]);
  // Pongal falls on 14 or 15 January every year, so the theme runs 13-17 January.
  // Deepavali moves with the moon, so parents switch it on by hand.
  function festivalFor(setting, date) {
    if (setting === 'pongal' || setting === 'deepavali') return setting;
    if (setting === 'off') return null;
    return date.getMonth() === 0 && date.getDate() >= 13 && date.getDate() <= 17 ? 'pongal' : null;
  }
  // The skill each world trains, for the parents' view.
  const SKILLS = {
    pattern: ['வரிசை கண்டறிதல்', 'Spotting patterns'], number: ['எண் அறிவு', 'Number sense'], odd: ['வகைப்படுத்துதல்', 'Sorting into groups'],
    size: ['ஒப்பிட்டு வரிசைப்படுத்துதல்', 'Putting in order'], maze: ['முன்கூட்டியே திட்டமிடுதல்', 'Planning ahead'], grid: ['தர்க்க அறிவு', 'Logical deduction'],
    turn: ['இட அறிவு', 'Seeing shapes turn'], count: ['எண்ணுதல்', 'Counting'], balance: ['ஒப்பிடுதல்', 'Comparing'], kolam: ['சமச்சீர்', 'Symmetry'],
  };
  // Totals for the last 7 days from a day-by-day log { 'YYYY-MM-DD': { rounds, solved, mistakes } }.
  function weekSummary(log, now) {
    const days = [];
    for (let i = 6; i >= 0; i--) {
      const d = new Date(now.getFullYear(), now.getMonth(), now.getDate() - i);
      const k = dayKey(d), e = log[k] || {};
      days.push({ key: k, rounds: e.rounds || 0, solved: e.solved || 0, mistakes: e.mistakes || 0 });
    }
    const sum = (f) => days.reduce((a, d) => a + d[f], 0);
    return { days, daysPlayed: days.filter((d) => d.rounds > 0 || d.solved > 0).length, rounds: sum('rounds'), solved: sum('solved'), mistakes: sum('mistakes') };
  }

  // ---------- rewards (shared rules with the Flutter app) ----------
  const WORLD_COLORS = { pattern: '#ff6b4a', number: '#2a6fdb', odd: '#8e44ad', size: '#f77f00', maze: '#1f9d55', grid: '#e0457b', turn: '#0097a7', count: '#d64550', balance: '#5b5bd6', kolam: '#b5483a', daily: '#0b6e69' };

  // One new sticker per finished round, in this order, until all are collected.
  const STICKERS = [
    ['🪔', 'lamp', 'விளக்கு'], ['🥭', 'mango', 'மாம்பழம்'], ['🦚', 'peacock', 'மயில்'], ['🪷', 'lotus', 'தாமரை'],
    ['🪁', 'kite', 'பட்டம்'], ['🌴', 'palm tree', 'பனை மரம்'], ['🥥', 'coconut', 'தேங்காய்'], ['🌺', 'hibiscus', 'செம்பருத்தி'],
    ['🦜', 'parrot', 'கிளி'], ['🐢', 'turtle', 'ஆமை'], ['🌾', 'paddy', 'நெல்'], ['🐿️', 'squirrel', 'அணில்'],
    ['🛺', 'auto', 'ஆட்டோ'], ['🚂', 'train', 'தொடர்வண்டி'], ['🌊', 'wave', 'அலை'], ['🐬', 'dolphin', 'டால்பின்'],
    ['🦋', 'butterfly', 'வண்ணத்துப்பூச்சி'], ['🌙', 'moon', 'நிலா'], ['🌈', 'rainbow', 'வானவில்'], ['🎈', 'balloon', 'பலூன்'],
    ['🪘', 'drum', 'மேளம்'], ['🐓', 'rooster', 'சேவல்'], ['🐄', 'cow', 'பசு'], ['⭐', 'star', 'நட்சத்திரம்'],
  ].map(([e, en, ta], i) => ({ id: i, e, en, ta }));

  // Minnu glows brighter as total stars grow (max 81 = 9 worlds x 3 levels x 3 stars).
  const LEVELS = 4; // easy, medium, hard, master
  const MAX_STARS = WORLDS.length * LEVELS * 3;
  const RANKS = [
    { min: 0, en: 'Little spark', ta: 'சிறு தீப்பொறி' },
    { min: 20, en: 'Glow bug', ta: 'ஒளிப்பூச்சி' },
    { min: 45, en: 'Bright light', ta: 'பிரகாச ஒளி' },
    { min: 70, en: 'Shining star', ta: 'மின்னும் நட்சத்திரம்' },
    { min: 100, en: 'Puzzle master', ta: 'புதிர் மாஸ்டர்' },
  ];
  // 60-second Brain Sprint: puzzles get harder every 4 right answers.
  const SPRINT_SECONDS = 60;
  const SPRINT_WORLDS = ['pattern', 'number', 'odd', 'size', 'turn', 'count', 'balance', 'kolam'];
  function sprintLevel(correct) { return Math.min(3, Math.floor(correct / 4)); }
  function makeSprintPuzzle(correct, r) {
    const w = r.pick(SPRINT_WORLDS);
    return MAKERS[w](sprintLevel(correct), r);
  }
  function sprintPoints(combo) { return 10 + 5 * Math.min(combo - 1, 4); } // combo = right answers in a row, counting this one
  function rankFor(total) {
    let i = 0;
    while (i + 1 < RANKS.length && total >= RANKS[i + 1].min) i++;
    const next = RANKS[i + 1];
    return { index: i, rank: RANKS[i], next: next || null, toNext: next ? next.min - total : 0 };
  }
  function nextSticker(owned) { return STICKERS.find((s) => !owned.includes(s.id)) || null; }

  // Today's mix: five different worlds, same puzzles for everyone on the same day.
  function dayKey(d) { return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0'); }
  function daySeed(key) { let h = 2166136261; for (const c of key) { h ^= c.charCodeAt(0); h = Math.imul(h, 16777619); } return h >>> 0; }
  function makeDaily(key, level) {
    const r = rng(daySeed(key));
    const worlds = r.shuffle(WORLDS).slice(0, 5);
    return worlds.map((w) => (w === 'maze' ? makeMaze(level, r, [4, 5, 6][level]) : MAKERS[w](level, r)));
  }
  function dailyLevel(totalStars) { return totalStars < 10 ? 0 : totalStars < 30 ? 1 : 2; }
  // Lamps for the last 7 days (oldest first). Missing a day loses nothing.
  function weekLamps(playedDays, today) {
    const out = [];
    for (let i = 6; i >= 0; i--) { const d = new Date(today); d.setDate(d.getDate() - i); out.push(playedDays.includes(dayKey(d))); }
    return out;
  }

  function starsFor(mistakes) { return mistakes === 0 ? 3 : mistakes <= 2 ? 2 : 1; }

  const API = {
    rng, SHAPES, COLORS, CATEGORIES, WORLDS, ROUND_LENGTH, tokenKey,
    makePattern, makeNumber, makeOdd, makeSize, makeMaze, makeGrid, makeTurn, makeCount, makeBalance, makeKolam, kolamMirror, rotations, allTransforms, cellsKey, MAX_STARS, LEVELS, SPRINT_SECONDS, SPRINT_WORLDS, sprintLevel, makeSprintPuzzle, sprintPoints,
    canMove, solveMaze, mazeNextDir, isValidGrid, countSolutions, makeRound, starsFor,
    tamilDigits, festivalFor, weekSummary, SKILLS,
    WORLD_COLORS, STICKERS, RANKS, rankFor, nextSticker, dayKey, makeDaily, dailyLevel, weekLamps,
  };
  if (typeof module !== 'undefined' && module.exports) module.exports = API;
  else root.PuzzleLogic = API;
})(typeof window !== 'undefined' ? window : this);
