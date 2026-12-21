/* Minnu Puzzles: web prototype UI. Uses window.PuzzleLogic from logic.js. */
{
const L = window.PuzzleLogic;
const $ = (s) => document.querySelector(s);
const app = $('#app');
const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

// ---------- text ----------
const T = {
  tagline: ['வடிவம், எண், வழி, கட்டம்: மின்னுவுடன் யோசித்து விளையாடு!', 'Shapes, numbers, mazes and grids: think and play with Minnu!'],
  play: ['விளையாடு', 'Play'],
  pick: ['ஒரு விளையாட்டைத் தேர்ந்தெடு', 'Pick a game'],
  levels: [['எளிது', 'Easy'], ['நடுத்தரம்', 'Medium'], ['கடினம்', 'Hard'], ['மாஸ்டர்', 'Master']],
  ages: ['5-6', '6-7', '8-9', '10+'],
  locked: ['பூட்டு', 'Locked'],
  worlds: {
    pattern: ['வடிவ வரிசை', 'Patterns'], number: ['எண் வரிசை', 'Numbers'], odd: ['பொருந்தாதது', 'Odd one out'],
    size: ['சிறிது பெரிது', 'Small to big'], maze: ['வழி தேடு', 'Mazes'], grid: ['வடிவக் கட்டம்', 'Shape grid'],
    turn: ['சுழல் படம்', 'Turn it'], count: ['எண்ணு', 'Count'], balance: ['தராசு', 'Balance'], kolam: ['கோலம்', 'Kolam'],
    daily: ['இன்றைய கலவை', "Today's mix"],
  },
  ask: {
    kolam: ['இரண்டு பக்கமும் ஒன்றுபோல் இருக்கும் கோலம் எது?', 'Which kolam is the same on both sides?'],
    pattern: ['அடுத்து என்ன வரும்?', 'What comes next?'],
    patternGap: ['இடைவெளியில் எது வரும்?', 'What goes in the gap?'],
    number: ['விடுபட்ட எண் எது?', 'Which number is missing?'],
    odd: ['எது பொருந்தவில்லை?', 'Which one does not belong?'],
    sizeUp: ['சிறியதிலிருந்து பெரியது வரை தொடு', 'Tap from smallest to biggest'],
    sizeDown: ['பெரியதிலிருந்து சிறியது வரை தொடு', 'Tap from biggest to smallest'],
    maze: ['மின்னுவை விளக்கிடம் கொண்டு செல்', 'Take Minnu to the lamp'],
    grid: ['ஒவ்வொரு வரிசையிலும் நெடுவரிசையிலும் ஒவ்வொரு வடிவமும் ஒருமுறை', 'Every row and column has each shape once'],
    gridBox: ['சிறிய பெட்டிகளிலும் ஒருமுறை மட்டுமே', 'Each small box too'],
    turnSame: ['இதே படம் எது?', 'Find the same picture'],
    turnTurned: ['சுழற்றினால் இதே படம் எது?', 'Which is the same picture, turned?'],
    countOne: ['இவை எத்தனை உள்ளன?', 'How many of these are there?'],
    countDiff: ['முதலாவது இரண்டாவதை விட எத்தனை அதிகம்?', 'How many more of the first than the second?'],
    heavier: ['எது கனமானது?', 'Which one is heavier?'],
    heaviest: ['தராசுகளைப் பார். எது மிகக் கனமானது?', 'Look at the scales. Which is the heaviest?'],
    lightest: ['தராசுகளைப் பார். எது மிக இலேசானது?', 'Look at the scales. Which is the lightest?'],
  },
  good: [['சூப்பர்!', 'Great!'], ['நன்று!', 'Well done!'], ['சரியாகக் கண்டுபிடித்தாய்!', 'You got it!']],
  again: ['மீண்டும் முயற்சி செய்!', 'Try again!'],
  wall: ['அங்கே சுவர் இருக்கிறது', "There's a wall there"],
  pickCell: ['ஒரு காலி கட்டத்தைத் தொடு', 'Tap an empty square'],
  hello: ['வணக்கம்! நான் மின்னு. வா, யோசிப்போம்!', "Hi! I'm Minnu. Let's think together!"],
  done: ['முடிந்தது!', 'All done!'],
  replay: ['மீண்டும் விளையாடு', 'Play again'],
  next: ['அடுத்த நிலை', 'Next level'],
  home: ['முகப்பு', 'Home'],
  parents: ['பெற்றோர் பகுதி', 'Parents'],
  gateQ: ['பெற்றோர் மட்டும்: இந்தக் கூட்டலின் விடை?', 'Grown-ups only: what is'],
  enter: ['திற', 'Open'],
  reset: ['முன்னேற்றத்தை அழி', 'Clear progress'],
  resetDone: ['அழிக்கப்பட்டது', 'Cleared'],
  privacy: ['விளம்பரம் இல்லை. இணையம் தேவையில்லை. எந்தத் தகவலும் சேகரிக்கப்படுவதில்லை. நட்சத்திரங்கள் இந்தச் சாதனத்தில் மட்டும் சேமிக்கப்படும்.',
    'No ads. No internet needed. No data collected. Stars are saved on this device only.'],
  speak: ['கேள்', 'Listen'],
  daily: ['இன்றைய புதிர் கலவை', "Today's puzzle mix"],
  dailySub: ['5 புதிய புதிர்கள்', '5 new puzzles'],
  sprint: ['மூளை ஓட்டம்', 'Brain Sprint'],
  demoMsg: ['கை காட்டும் இடத்தில் தொடு!', 'Watch the hand and tap where it points!'],
  tamilNum: ['தமிழ் எண்கள் (௧ ௨ ௩)', 'Tamil numerals (௧ ௨ ௩)'],
  tamilNumNote: ['தமிழில் விளையாடும்போது எண்கள் ௧ ௨ ௩ என்று தெரியும்.', 'When playing in Tamil, numbers show as ௧ ௨ ௩.'],
  festTitle: ['பண்டிகை அலங்காரம்', 'Festival look'],
  festAuto: ['தானாக (பொங்கல்)', 'Automatic (Pongal)'], festOff: ['இல்லை', 'Off'], pongal: ['பொங்கல்', 'Pongal'], deepavali: ['தீபாவளி', 'Deepavali'],
  festHi: { pongal: ['இனிய பொங்கல் வாழ்த்துகள்!', 'Happy Pongal!'], deepavali: ['இனிய தீபாவளி வாழ்த்துகள்!', 'Happy Deepavali!'] },
  progress: ['இந்த வாரம்', 'This week'],
  wkDays: ['விளையாடிய நாட்கள்', 'Days played'], wkRounds: ['முடித்த சுற்றுகள்', 'Rounds finished'], wkSolved: ['தீர்த்த புதிர்கள்', 'Puzzles solved'],
  skills: ['திறன்கள்', 'Skills'], strong: ['பலம்', 'Strongest'], next: ['அடுத்து பயிற்சி', 'Practise next'],
  harder: ['நீ அசத்துகிறாய்! இப்போது கொஞ்சம் கடினம்!', "You're on fire! Here comes a harder one!"],
  journey: ['மின்னுவின் பயணம்', "Minnu's journey"],
  pickLevel: ['ஒரு நிலையைத் தேர்ந்தெடு', 'Pick a level'],
  garden: ['தோட்டம்', 'Garden'],
  book: ['புத்தகம்', 'Book'],
  gardenHelp: ['ஸ்டிக்கரைத் தொட்டு தோட்டத்தில் வை. இழுத்து நகர்த்து.', 'Tap a sticker to put it in the garden. Drag to move it.'],
  close: ['மூடு', 'Close'],
  yourTurn: ['அருமை! இப்போது நீ முயற்சி செய்!', 'Great! Now you try!'],
  skip: ['தவிர்', 'Skip'],
  hintFade: ['ஒன்றை நீக்கினேன். மீண்டும் பார்!', 'I took one away. Look again!'],
  hintHand: ['கை காட்டும் இடத்தைப் பார்!', 'Look where the hand points!'],
  readAloud: ['குரலில் படித்துக் காட்டு', 'Read questions aloud'],
  noVoice: ['இந்தச் சாதனத்தில் இந்த மொழிக்குக் குரல் இல்லை', 'This device has no voice for this language'],
  replayDemos: ['வழிகாட்டும் முதல் புதிர்களை மீண்டும் காட்டு', 'Show the guided first puzzles again'],
  sprintSub: ['60 விநாடிகள்', '60 seconds'],
  best: ['சிறந்தது', 'Best'],
  score: ['புள்ளிகள்', 'Score'],
  newBest: ['புதிய சாதனை!', 'New best score!'],
  timeUp: ['நேரம் முடிந்தது!', "Time's up!"],
  solved: ['தீர்த்தவை', 'Solved'],
  dailyDone: ['இன்று முடிந்தது', 'Done today'],
  stickers: ['ஸ்டிக்கர் புத்தகம்', 'Sticker book'],
  newSticker: ['புதிய ஸ்டிக்கர்!', 'New sticker!'],
  allStickers: ['எல்லா ஸ்டிக்கர்களும் கிடைத்துவிட்டன!', 'You have every sticker!'],
  week: ['இந்த வாரம்', 'This week'],
  daysPlayed: ['விளையாடிய நாட்கள்', 'Days played'],
  combo3: ['அருமை! 3 தொடர்ச்சியாக!', 'Amazing! 3 in a row!'],
  combo5: ['5 தொடர்ச்சியாக! நீ ஒளிர்கிறாய்!', '5 in a row! You are glowing!'],
  breakTitle: ['ஓய்வு நேரம்!', 'Break time!'],
  breakText: ['நன்றாக விளையாடினாய்! கண்களுக்கு ஓய்வு கொடு, மரம் போல் நீட்டி நில்.', 'Great playing! Rest your eyes and stretch tall like a tree.'],
  takeBreak: ['ஓய்வு எடு', 'Take a break'],
  oneMore: ['இன்னும் ஒரு சுற்று', 'One more round'],
  breakSetting: ['ஓய்வு நினைவூட்டல்', 'Break reminder'],
  off: ['இல்லை', 'Off'],
  mins: ['நிமி', 'min'],
  starsWord: ['நட்சத்திரங்கள்', 'stars'],
  more: ['இன்னும்', 'more to'],
  sound: ['ஒலி', 'Sound'],
};

// ---------- state ----------
const KEY = 'minnu.v1';
let saved = {};
try { saved = JSON.parse(localStorage.getItem(KEY) || '{}'); } catch (e) { saved = {}; }
const S = {
  lang: saved.lang === 'en' ? 1 : 0, sound: saved.sound !== false, stars: saved.stars || {}, view: 'home',
  stickers: saved.stickers || [], days: saved.days || [], dailyDone: saved.dailyDone || '',
  breakMins: saved.breakMins === undefined ? 15 : saved.breakMins, sessionStart: Date.now(), lastBreak: Date.now(),
  sprintBest: saved.sprintBest || 0, garden: saved.garden || {},
  voice: saved.voice !== false, seen: saved.seen || {},
  tamilNum: !!saved.tamilNum, fest: saved.fest || 'auto', log: saved.log || {},
};
const hot = window.claude && window.claude.hot;
function persist() {
  const data = { lang: S.lang ? 'en' : 'ta', sound: S.sound, stars: S.stars, stickers: S.stickers, days: S.days, dailyDone: S.dailyDone, breakMins: S.breakMins, sprintBest: S.sprintBest, voice: S.voice, seen: S.seen, garden: S.garden, tamilNum: S.tamilNum, fest: S.fest, log: S.log };
  try { localStorage.setItem(KEY, JSON.stringify(data)); } catch (e) { /* storage may be blocked */ }
}
if (hot) hot.snapshot(() => ({ lang: S.lang, sound: S.sound, stars: S.stars, stickers: S.stickers, days: S.days, dailyDone: S.dailyDone, breakMins: S.breakMins, sprintBest: S.sprintBest, voice: S.voice, seen: S.seen, garden: S.garden, tamilNum: S.tamilNum, fest: S.fest, log: S.log }));
const tx = (pair) => pair[S.lang];
const starsOf = (w, l) => (S.stars[w] && S.stars[w][l]) || 0;
const unlocked = (w, l) => l === 0 || starsOf(w, l - 1) > 0;
const LV = [0, 1, 2, 3];
const totalStars = () => L.WORLDS.reduce((a, w) => a + LV.reduce((b, l) => b + starsOf(w, l), 0), 0);
const nm = (o) => (S.lang ? o.en : o.ta); // names kept as {en, ta}
const today = () => L.dayKey(new Date());
const reduced = () => window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;

// ---------- art ----------
const COLOR = Object.fromEntries(L.COLORS.map((c) => [c.id, c.hex]));
function shapeSVG(tok, scale = 1) {
  const c = COLOR[tok.color];
  const k = 50 - 42 * scale, s = 84 * scale;
  let d;
  switch (tok.shape) {
    case 'circle': d = `<circle cx="50" cy="50" r="${42 * scale}"/>`; break;
    case 'square': d = `<rect x="${k}" y="${k}" width="${s}" height="${s}" rx="${8 * scale}"/>`; break;
    case 'triangle': d = `<polygon points="50,${50 - 42 * scale} ${50 + 44 * scale},${50 + 38 * scale} ${50 - 44 * scale},${50 + 38 * scale}"/>`; break;
    case 'diamond': d = `<polygon points="50,${50 - 44 * scale} ${50 + 36 * scale},50 50,${50 + 44 * scale} ${50 - 36 * scale},50"/>`; break;
    case 'heart': d = `<path transform="translate(50 52) scale(${scale})" d="M0 34 C-50 2 -38 -40 0 -18 C38 -40 50 2 0 34Z"/>`; break;
    default: { // star
      const pts = [];
      for (let i = 0; i < 10; i++) { const r = (i % 2 ? 19 : 44) * scale, a = Math.PI / 5 * i - Math.PI / 2; pts.push((50 + r * Math.cos(a)).toFixed(1) + ',' + (52 + r * Math.sin(a)).toFixed(1)); }
      d = `<polygon points="${pts.join(' ')}"/>`;
    }
  }
  return `<svg viewBox="0 0 100 100" width="100%" height="100%" aria-hidden="true"><g fill="${c}" stroke="rgba(0,0,0,.18)" stroke-width="3" stroke-linejoin="round">${d}</g></svg>`;
}
function shapeName(tok) {
  const s = L.SHAPES.find((x) => x.id === tok.shape), c = L.COLORS.find((x) => x.id === tok.color);
  return S.lang ? `${c.en} ${s.en}` : `${c.ta} ${s.ta}`;
}
// Minnu the bee, the game's own original character. mood: 'happy' (resting), 'cheer' (a right answer), 'oops' (a miss:
// worried brows but still smiling a little, to encourage). The same drawing is in the Flutter
// app (ui/art.dart) and in tool/make_icon.py, so the icon and the game match.
let minnuUid = 0;
function minnu(size = 120, mood = 'happy', id = '') {
  const u = 'mn' + (++minnuUid), ink = '#3b2a1a';
  const eyes = mood === 'cheer'
    ? `<path d="M46 51 Q51 44 56 51 M64 51 Q69 44 74 51" stroke="${ink}" stroke-width="3.2" fill="none" stroke-linecap="round"/>`
    : `<g class="eyes"><ellipse cx="51" cy="50" rx="4.6" ry="6.2" fill="${ink}"/><ellipse cx="69" cy="50" rx="4.6" ry="6.2" fill="${ink}"/>
       <circle cx="52.6" cy="47.4" r="1.7" fill="#fff"/><circle cx="70.6" cy="47.4" r="1.7" fill="#fff"/></g>`;
  const brows = mood === 'oops' ? `<path d="M45 41.5 L55 39 M75 41.5 L65 39" stroke="${ink}" stroke-width="2.4" stroke-linecap="round"/>` : '';
  const mouth = mood === 'cheer'
    ? `<path d="M51 58 Q60 71 69 58 Z" fill="#7a2e1e"/><path d="M55 63.5 Q60 67 65 63.5 Q60 69.5 55 63.5Z" fill="#ff7a7a"/>`
    : mood === 'oops'
      ? `<path d="M54 62 Q57 60 60 62 Q63 64 66 62" stroke="${ink}" stroke-width="2.6" fill="none" stroke-linecap="round"/>`
      : `<path d="M53 59 Q60 66 67 59" stroke="${ink}" stroke-width="2.8" fill="none" stroke-linecap="round"/>`;
  const arms = mood === 'cheer'
    ? `<path d="M41 78 Q34 72 31 63 M79 78 Q86 72 89 63" stroke="${ink}" stroke-width="3" fill="none" stroke-linecap="round"/>`
    : `<path d="M40 80 Q35 85 36 90 M80 80 Q85 85 84 90" stroke="${ink}" stroke-width="3" fill="none" stroke-linecap="round"/>`;
  const spark = (x, y, r) => `<path class="spark" d="M${x} ${y - r}Q${x} ${y} ${x + r} ${y}Q${x} ${y} ${x} ${y + r}Q${x} ${y} ${x - r} ${y}Q${x} ${y} ${x} ${y - r}Z" fill="#ffe066"/>`;
  return `<svg ${id ? `id="${id}"` : ''} class="mn ${mood}" viewBox="0 0 120 120" width="${size}" height="${size}" role="img" aria-label="Minnu the bee">
  <defs><radialGradient id="${u}g"><stop offset="0" stop-color="#ffe680" stop-opacity=".9"/><stop offset="1" stop-color="#ffe680" stop-opacity="0"/></radialGradient>
  <clipPath id="${u}c"><ellipse cx="60" cy="82" rx="22" ry="23"/></clipPath>
  <linearGradient id="${u}h" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffd95a"/><stop offset="1" stop-color="#f5b82e"/></linearGradient></defs>
  <g class="bob"><g class="react">
  <circle class="glow" cx="60" cy="90" r="34" fill="url(#${u}g)"/>
  <g class="wing wl"><ellipse cx="29" cy="49" rx="19" ry="11.5" fill="#ffffff" fill-opacity=".85" stroke="#9ad4f0" stroke-width="2" transform="rotate(-35 29 49)"/>
    <ellipse cx="31" cy="66" rx="12" ry="7.5" fill="#ffffff" fill-opacity=".8" stroke="#9ad4f0" stroke-width="2" transform="rotate(-12 31 66)"/></g>
  <g class="wing wr"><ellipse cx="91" cy="49" rx="19" ry="11.5" fill="#ffffff" fill-opacity=".85" stroke="#9ad4f0" stroke-width="2" transform="rotate(35 91 49)"/>
    <ellipse cx="89" cy="66" rx="12" ry="7.5" fill="#ffffff" fill-opacity=".8" stroke="#9ad4f0" stroke-width="2" transform="rotate(12 89 66)"/></g>
  ${arms}
  <ellipse cx="60" cy="82" rx="22" ry="23" fill="#ffc83d"/>
  <g clip-path="url(#${u}c)"><rect x="30" y="76" width="60" height="7" fill="${ink}"/><rect x="30" y="90" width="60" height="7" fill="${ink}"/></g>
  <circle cx="60" cy="104" r="4.5" fill="#fff6c2"/>
  <path d="M51 31 Q46 18 40 13 M69 31 Q74 18 80 13" stroke="${ink}" stroke-width="2.8" fill="none" stroke-linecap="round"/>
  <circle cx="40" cy="13" r="4.5" fill="#ffb300"/><circle cx="80" cy="13" r="4.5" fill="#ffb300"/>
  <circle cx="60" cy="50" r="24" fill="url(#${u}h)"/>
  <ellipse cx="52" cy="38" rx="8" ry="4" fill="#fff" fill-opacity=".35" transform="rotate(-20 52 38)"/>
  ${brows}${eyes}
  <ellipse cx="42.5" cy="58" rx="4.2" ry="2.7" fill="#ff8a80" fill-opacity=".75"/><ellipse cx="77.5" cy="58" rx="4.2" ry="2.7" fill="#ff8a80" fill-opacity=".75"/>
  ${mouth}
  ${mood === 'cheer' ? spark(18, 30, 6) + spark(102, 26, 5) + spark(100, 84, 4) : ''}
  </g></g></svg>`;
}
const LAMP = '<svg viewBox="0 0 100 100" width="80%" height="80%" aria-label="lamp"><path d="M20 62 Q50 92 80 62 Z" fill="#c97b1e"/><path d="M50 18 Q64 38 50 52 Q36 38 50 18Z" fill="#ff9b2f"/><path d="M50 30 Q56 40 50 48 Q44 40 50 30Z" fill="#ffe680"/><rect x="40" y="56" width="20" height="6" fill="#8a4f10"/></svg>';
function turnSVG(cells, color) {
  const c = COLOR[color];
  return `<svg viewBox="0 0 90 90" width="100%" height="100%" aria-hidden="true"><rect x="1" y="1" width="88" height="88" rx="10" fill="none" stroke="currentColor" stroke-opacity=".25" stroke-width="2"/>${
    [...Array(9).keys()].map((i) => `<circle cx="${15 + (i % 3) * 30}" cy="${15 + Math.floor(i / 3) * 30}" r="${cells.includes(i) ? 11 : 4}" fill="${cells.includes(i) ? c : 'currentColor'}" fill-opacity="${cells.includes(i) ? 1 : 0.2}"/>`).join('')}</svg>`;
}
function scaleSVG(left, right, leftHeavy) {
  const dy = 16, ly = 40 + (leftHeavy ? dy : -dy), ry = 40 + (leftHeavy ? -dy : dy);
  const tok = (t, x, y) => shapeSVG(t, 0.9).replace('<svg viewBox="0 0 100 100" width="100%" height="100%"', `<svg x="${x - 20}" y="${y - 40}" width="40" height="40" viewBox="0 0 100 100"`);
  return `<svg viewBox="0 0 200 130" width="100%" height="100%" aria-hidden="true">
    <polygon points="100,44 86,122 114,122" fill="#8a5a2b"/><rect x="70" y="118" width="60" height="8" rx="4" fill="#6b4220"/>
    <line x1="20" y1="${ly}" x2="180" y2="${ry}" stroke="#8a5a2b" stroke-width="7" stroke-linecap="round"/><circle cx="100" cy="40" r="7" fill="#ffd84d" stroke="#8a5a2b" stroke-width="3"/>
    <line x1="20" y1="${ly}" x2="20" y2="${ly + 34}" stroke="#8a5a2b" stroke-width="2"/><line x1="180" y1="${ry}" x2="180" y2="${ry + 34}" stroke="#8a5a2b" stroke-width="2"/>
    <path d="M-4 ${ly + 34} h48 q-24 14 -48 0z" fill="#c98b4b"/><path d="M156 ${ry + 34} h48 q-24 14 -48 0z" fill="#c98b4b"/>
    ${tok(left, 20, ly + 34)}${tok(right, 180, ry + 34)}</svg>`;
}
const WORLD_ART = {
  pattern: () => ['circle', 'triangle', 'circle', 'triangle'].map((s, i) => `<span style="width:38px;height:38px">${shapeSVG({ shape: s, color: i % 2 ? 'blue' : 'red' })}</span>`).join(''),
  number: () => ['2', '4', '6', '?'].map((n) => `<span class="slot" style="width:38px;height:38px;font-size:18px">${n}</span>`).join(''),
  odd: () => ['🍎', '🍌', '🥕', '🍇'].map((e) => `<span style="font-size:32px">${e}</span>`).join(''),
  size: () => [0.4, 0.6, 0.8, 1].map((k) => `<span style="width:42px;height:42px">${shapeSVG({ shape: 'star', color: 'yellow' }, k)}</span>`).join(''),
  maze: () => `<span style="width:52px;height:52px">${LAMP}</span><span style="width:52px;height:52px">${minnu(52)}</span>`,
  turn: () => [[0, 1, 4], [2, 5, 4], [8, 7, 4]].map((c) => `<span style="width:44px;height:44px">${turnSVG(c, 'blue')}</span>`).join(''),
  count: () => ['🍎', '🍎', '🍎', '3'].map((e) => e === '3' ? '<span class="slot" style="width:38px;height:38px;font-size:18px">3</span>' : `<span style="font-size:30px">${e}</span>`).join(''),
  kolam: () => `<span style="width:58px;height:58px">${kolamSVG(4, [1, 2, 4, 7, 13, 14], { axis: 'v' })}</span>`,
  balance: () => `<span style="width:96px;height:58px">${scaleSVG({ shape: 'square', color: 'red' }, { shape: 'circle', color: 'green' }, true)}</span>`,
  grid: () => ['heart', 'square', 'diamond'].map((s, i) => `<span style="width:36px;height:36px">${shapeSVG({ shape: s, color: ['purple', 'green', 'orange'][i] })}</span>`).join(''),
};

// ---------- sound & speech ----------
let actx = null;
function tone(notes, type = 'triangle', gap = 0.09, len = 0.18, vol = 0.14) {
  if (!S.sound) return;
  try {
    actx = actx || new (window.AudioContext || window.webkitAudioContext)();
    const t0 = actx.currentTime;
    notes.forEach((f, i) => {
      const o = actx.createOscillator(), g = actx.createGain(), t = t0 + i * gap;
      o.type = type; o.frequency.setValueAtTime(f, t);
      g.gain.setValueAtTime(0.0001, t); g.gain.exponentialRampToValueAtTime(vol, t + 0.02); g.gain.exponentialRampToValueAtTime(0.0001, t + len);
      o.connect(g).connect(actx.destination); o.start(t); o.stop(t + len + 0.02);
    });
  } catch (e) { /* audio blocked */ }
}
const SFX = {
  good: () => tone([660, 880, 1175]),
  step: () => tone([880], 'sine', 0.05, 0.1, 0.1),
  oops: () => tone([300, 240], 'sine', 0.12, 0.2, 0.1),
  combo: () => tone([660, 830, 990, 1320], 'triangle', 0.07),
  win: () => tone([523, 659, 784, 1047, 784, 1047, 1319], 'triangle', 0.11, 0.25, 0.16),
  sticker: () => tone([1047, 1319, 1568, 2093], 'sine', 0.08, 0.3, 0.12),
};
function chirp(good) { (good ? SFX.good : SFX.oops)(); }

// ---------- confetti ----------
let fx = null;
function confetti(count = 40, x, y) {
  if (reduced()) return;
  if (!fx) {
    const c = document.createElement('canvas');
    c.id = 'fx'; c.setAttribute('aria-hidden', 'true');
    c.style.cssText = 'position:fixed;inset:0;width:100%;height:100%;pointer-events:none;z-index:50';
    document.body.appendChild(c);
    fx = { c, ctx: c.getContext && c.getContext('2d'), parts: [], running: false };
  }
  if (!fx.ctx) return;
  const W = innerWidth, H = innerHeight;
  fx.c.width = W * devicePixelRatio; fx.c.height = H * devicePixelRatio;
  const cx = x ?? W / 2, cy = y ?? H / 3;
  const cols = ['#ff6b4a', '#ffd84d', '#2a6fdb', '#1f9d55', '#e0457b', '#8e44ad', '#f77f00', '#5ce1e6'];
  for (let i = 0; i < count; i++) {
    const a = Math.random() * Math.PI * 2, v = 4 + Math.random() * 7;
    fx.parts.push({ x: cx, y: cy, vx: Math.cos(a) * v, vy: Math.sin(a) * v - 5, r: 4 + Math.random() * 5, rot: Math.random() * 6, vr: (Math.random() - 0.5) * 0.4, c: cols[i % cols.length], life: 70 + Math.random() * 40, star: Math.random() < 0.3 });
  }
  if (fx.running) return;
  fx.running = true;
  const step = () => {
    const g = fx.ctx; g.setTransform(devicePixelRatio, 0, 0, devicePixelRatio, 0, 0); g.clearRect(0, 0, W, H);
    fx.parts = fx.parts.filter((p) => p.life-- > 0 && p.y < H + 20);
    for (const p of fx.parts) {
      p.vy += 0.28; p.vx *= 0.99; p.x += p.vx; p.y += p.vy; p.rot += p.vr;
      g.save(); g.translate(p.x, p.y); g.rotate(p.rot); g.fillStyle = p.c; g.globalAlpha = Math.min(1, p.life / 30);
      if (p.star) { g.beginPath(); for (let k = 0; k < 10; k++) { const rr = k % 2 ? p.r * 0.45 : p.r * 1.2, aa = Math.PI / 5 * k; g.lineTo(rr * Math.cos(aa), rr * Math.sin(aa)); } g.fill(); }
      else g.fillRect(-p.r, -p.r / 2, p.r * 2, p.r);
      g.restore();
    }
    if (fx.parts.length) requestAnimationFrame(step); else { fx.running = false; g.clearRect(0, 0, W, H); }
  };
  requestAnimationFrame(step);
}
function burstAt(el, n = 26) { if (!el || !el.getBoundingClientRect) { confetti(n); return; } const b = el.getBoundingClientRect(); confetti(n, b.left + b.width / 2, b.top + b.height / 2); }

function voiceFor(lang) {
  if (!('speechSynthesis' in window)) return null;
  const vs = speechSynthesis.getVoices();
  return vs.find((v) => v.lang.toLowerCase().startsWith(lang) && v.localService) || vs.find((v) => v.lang.toLowerCase().startsWith(lang)) || null;
}
function say(text, force) {
  if (!S.voice && !force) return false;
  const v = voiceFor(S.lang ? 'en' : 'ta');
  if (!v) return false;
  try { speechSynthesis.cancel(); const u = new SpeechSynthesisUtterance(text); u.voice = v; u.lang = v.lang; u.rate = 0.9; speechSynthesis.speak(u); return true; } catch (e) { return false; }
}

// ---------- screens ----------
function setLang(i) {
  S.lang = i; persist();
  $('#lang-ta').setAttribute('aria-pressed', String(i === 0));
  $('#lang-en').setAttribute('aria-pressed', String(i === 1));
  document.documentElement.lang = i ? 'en' : 'ta';
  $('#title').textContent = S.lang ? 'Minnu Puzzles' : 'மின்னு புதிர்கள்';
  render();
}
function festival() { return L.festivalFor(S.fest, new Date()); }
function render() {
  document.body.classList.toggle('fest-pongal', festival() === 'pongal');
  document.body.classList.toggle('fest-deepavali', festival() === 'deepavali');
  $('#back').classList.toggle('hide', S.view === 'home');
  const playing = (S.view === 'play' || S.view === 'result') && R;
  document.body.style.background = playing ? L.WORLD_COLORS[R.world] : '';
  ({ home, worlds, play: drawPuzzle, result, parents, stickers }[S.view])();
}
function go(view) { if (view !== 'play' && R && R.timer) { clearInterval(R.timer); R.timer = null; } S.view = view; if ('speechSynthesis' in window) speechSynthesis.cancel(); render(); window.scrollTo(0, 0); }

function lampsHTML() {
  const lamps = L.weekLamps(S.days, new Date());
  return lamps.map((on) => `<span class="lamp ${on ? 'on' : ''}" aria-label="${on ? 'played' : 'not played'}">🪔</span>`).join('');
}
function rankHTML() {
  const tot = totalStars(), rk = L.rankFor(tot);
  const lo = rk.rank.min, hi = rk.next ? rk.next.min : L.MAX_STARS;
  const pct = rk.next ? Math.round(((tot - lo) / (hi - lo)) * 100) : 100;
  return `<div class="rank"><div class="jar">${minnu(64)}</div><div style="flex:1">
    <b>${esc(nm(rk.rank))}</b>
    <div class="meter" role="progressbar" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${pct}"><i style="width:${pct}%"></i></div>
    <span class="note">★ ${tot} ${esc(tx(T.starsWord))}${rk.next ? ` · ${rk.toNext} ${esc(tx(T.more))} ${esc(nm(rk.next))}` : ''}</span></div></div>`;
}

function home() {
  const dailyDone = S.dailyDone === today();
  app.innerHTML = `<section class="hero">
    <div>${minnu(260, 'happy', 'hero-minnu').replace('width="260" height="260"', 'width="100%" height="100%" style="max-height:300px"')}</div>
    <div><p>${esc(tx(T.tagline))}</p>
      <button class="big" id="play">${esc(tx(T.play))}</button>
      <div class="row" style="justify-content:flex-start">
        <button class="pill" id="snd" aria-pressed="${S.sound}">${esc(tx(T.sound))}</button>
        <button class="pill" id="par">${esc(tx(T.parents))}</button>
      </div></div></section>
    ${festival() ? `<div class="festban" role="note">${festival() === 'pongal' ? '🌾🍯🐄' : '🪔✨🪔'} <b>${esc(tx(T.festHi[festival()]))}</b> ${festival() === 'pongal' ? '🌞🎋' : '🎆🪔'}</div>` : ''}
    <div class="cards">
      <button class="tile daily" id="daily"><span class="te">🎁</span><b>${esc(tx(T.daily))}</b><span>${dailyDone ? '✓ ' + esc(tx(T.dailyDone)) : esc(tx(T.dailySub))}</span></button>
      <button class="tile sprint" id="sprint"><span class="te">⚡</span><b>${esc(tx(T.sprint))}</b><span>${esc(tx(T.sprintSub))} · ${esc(tx(T.best))} ${S.sprintBest}</span></button>
      <button class="tile book" id="book"><span class="te">📒</span><b>${esc(tx(T.stickers))}</b><span>${S.stickers.length} / ${L.STICKERS.length}</span></button>
    </div>
    <div class="panel">${rankHTML()}
      <div class="weekrow"><span class="note">${esc(tx(T.week))}</span><span class="lamps">${lampsHTML()}</span><span class="note">${esc(tx(T.daysPlayed))}: ${S.days.length}</span></div>
      <div class="coach">${minnu(56)}<div class="bubble">${esc(tx(T.hello))}</div></div></div>`;
  $('#play').onclick = () => go('worlds');
  $('#daily').onclick = () => startDaily();
  $('#book').onclick = () => go('stickers');
  $('#sprint').onclick = () => startSprint();
  $('#snd').onclick = () => { S.sound = !S.sound; persist(); render(); };
  $('#par').onclick = () => go('parents');
}

const XS = [22, 52, 80, 54, 24, 50, 78, 50, 22];
function worldStars(w) { return LV.reduce((a, l) => a + starsOf(w, l), 0); }
function currentWorld() { return L.WORLDS.find((w) => starsOf(w, 0) === 0) || L.WORLDS.find((w) => worldStars(w) < 12) || L.WORLDS[0]; }
function worlds() {
  const GAP = 150, H = 80 + GAP * L.WORLDS.length, cur = currentWorld();
  const pts = L.WORLDS.map((_, i) => [XS[i % XS.length], 70 + i * GAP]);
  let d = `M${pts[0][0]} ${pts[0][1]}`;
  for (let i = 1; i < pts.length; i++) { const [x0, y0] = pts[i - 1], [x1, y1] = pts[i]; d += ` C${x0} ${y0 + GAP / 2} ${x1} ${y1 - GAP / 2} ${x1} ${y1}`; }
  const deco = ['🌴', '🌺', '🛕', '🪷', '🌾', '🏡', '🥥', '🦚', '🌳'];
  app.innerHTML = `<h2 style="color:#fff;margin:4px 0 12px;font-size:24px">${esc(tx(T.journey))}</h2>
    <div class="map" style="height:${H}px">
      <svg class="path" viewBox="0 0 100 ${H}" preserveAspectRatio="none" aria-hidden="true"><path d="${d}" fill="none" stroke="#ffe9a8" stroke-width="14" stroke-linecap="round" vector-effect="non-scaling-stroke" opacity=".55"/><path d="${d}" fill="none" stroke="#fff" stroke-width="3" stroke-dasharray="2 12" stroke-linecap="round" vector-effect="non-scaling-stroke"/></svg>
      ${pts.map(([x, y], i) => `<span class="deco" style="left:${x > 50 ? x - 34 : x + 30}%;top:${y + 40}px" aria-hidden="true">${deco[i % deco.length]}</span>`).join('')}
      ${L.WORLDS.map((w, i) => {
        const [x, y] = pts[i], st = worldStars(w);
        return `<button class="stop ${w === cur ? 'cur' : ''}" data-w="${w}" style="left:${x}%;top:${y}px;--wc:${L.WORLD_COLORS[w]}" aria-label="${esc(tx(T.worlds[w]))}, ${st} / 12">
          <span class="ring">${WORLD_ART[w]().replace(/width:\d+px;height:\d+px/g, 'width:26px;height:26px').replace(/font-size:\d+px/g, 'font-size:20px')}</span>
          <b>${esc(tx(T.worlds[w]))}</b><span class="st">★ ${st}/12</span>
          ${w === cur ? `<span class="here">${minnu(54)}</span>` : ''}</button>`;
      }).join('')}
    </div><div id="sheet"></div>`;
  app.querySelectorAll('.stop').forEach((b) => { b.onclick = () => levelSheet(b.dataset.w); });
  const c = app.querySelector('.stop.cur'); if (c && c.scrollIntoView) setTimeout(() => c.scrollIntoView({ block: 'center', behavior: reduced() ? 'auto' : 'smooth' }), 60);
}
function levelSheet(w) {
  $('#sheet').innerHTML = `<div class="sheet-bg" id="sbg"></div><div class="sheet" role="dialog" aria-label="${esc(tx(T.worlds[w]))}" style="--wc:${L.WORLD_COLORS[w]}">
    <div class="art">${WORLD_ART[w]()}</div><h2 style="color:var(--wc);margin:0">${esc(tx(T.worlds[w]))}</h2><p class="note" style="margin:0 0 8px">${esc(tx(T.pickLevel))}</p>
    <div class="lv">${LV.map((l) => {
      const st = starsOf(w, l), open = unlocked(w, l);
      return `<button data-w="${w}" data-l="${l}" ${open ? '' : 'disabled'} aria-label="${esc(tx(T.worlds[w]) + ' ' + tx(T.levels[l]))}">
        <b>${esc(tx(T.levels[l]))}</b>${open ? `<span class="st">${'★'.repeat(st)}${'☆'.repeat(3 - st)}</span>` : '🔒'}<br><span class="note">${T.ages[l]}</span></button>`;
    }).join('')}</div>
    <button class="ghost" id="sclose" style="margin-top:12px;width:100%">${esc(tx(T.close))}</button></div>`;
  $('#sheet').querySelectorAll('.lv button').forEach((b) => { b.onclick = () => startRound(b.dataset.w, +b.dataset.l); });
  $('#sclose').onclick = $('#sbg').onclick = () => { $('#sheet').innerHTML = ''; };
  const first = $('#sheet .lv button:not([disabled])'); if (first) first.focus();
}

let R = null; // current round
function startRound(world, level, skipDemo) {
  const seed = (Date.now() ^ Math.floor(Math.random() * 1e9)) >>> 0;
  if (!skipDemo && !S.seen[world]) {
    // first visit: one easy puzzle where a hand shows every tap
    const demo = L.makeRound(world, 0, seed)[0];
    R = { world, level, demo: true, puzzles: [demo], i: 0, mistakes: 0, combo: 0, local: { guide: true } };
  } else {
    R = { world, level, puzzles: L.makeRound(world, level, seed), i: 0, mistakes: 0, combo: 0, local: {} };
  }
  go('play');
}
function startSprint() {
  const r = L.rng((Date.now() ^ Math.floor(Math.random() * 1e9)) >>> 0);
  R = { world: 'sprint', sprint: true, level: 0, r, puzzles: [L.makeSprintPuzzle(0, r)], i: 0, mistakes: 0, combo: 0, score: 0, correct: 0, local: {}, endAt: Date.now() + L.SPRINT_SECONDS * 1000 };
  R.timer = setInterval(() => {
    if (!R || !R.sprint) return;
    const left = Math.max(0, R.endAt - Date.now());
    const bar = $('#tbar'); if (bar) bar.style.width = (left / (L.SPRINT_SECONDS * 10)) + '%';
    const tl = $('#tleft'); if (tl) tl.textContent = Math.ceil(left / 1000) + 's';
    if (left <= 0 && S.view === 'play') { clearInterval(R.timer); R.timer = null; finish(); }
  }, 200);
  go('play');
}
function startDaily() {
  R = { world: 'daily', level: L.dailyLevel(totalStars()), puzzles: L.makeDaily(today(), L.dailyLevel(totalStars())), i: 0, mistakes: 0, combo: 0, local: {} };
  go('play');
}

function header(ask) {
  const n = R.puzzles.length;
  if (R.sprint) {
    const left = Math.max(0, R.endAt - Date.now());
    return `<div class="bar"><div class="tbar"><i id="tbar" style="width:${left / (L.SPRINT_SECONDS * 10)}%"></i></div><b id="tleft" style="color:#fff;min-width:40px">${Math.ceil(left / 1000)}s</b>
      <span class="combo" id="sc">⚡ ${R.score}</span><span class="combo ${R.combo >= 2 ? '' : 'hide'}" id="combo">✨ x${R.combo}</span></div>
      <div class="panel"><p class="prompt">${esc(tx(ask))}</p><div style="height:12px"></div><div id="area"></div>
      <div class="coach"><span id="mn">${minnu(56)}</span><div class="bubble" id="msg">${esc(tx(T.solved))}: ${R.correct}</div></div></div>`;
  }
  return `<div class="bar"><div class="dots">${R.puzzles.map((_, i) => `<i class="${i < R.i ? 'on' : ''}"></i>`).join('')}</div>
    <span class="combo ${R.combo >= 2 ? '' : 'hide'}" id="combo">✨ x${R.combo}</span>
    ${R.demo ? `<button class="pill" id="skipdemo">${esc(tx(T.skip))}</button>` : ''}
    <button class="pill" id="speak" ${voiceFor(S.lang ? 'en' : 'ta') ? '' : 'disabled title="No voice on this device"'}>🔊 ${esc(tx(T.speak))}</button></div>
    <div class="panel"><p class="prompt">${esc(tx(ask))}</p><div style="height:12px"></div><div id="area"></div>
    <div class="coach"><span id="mn">${minnu(64)}</span><div class="bubble" id="msg">${R.demo ? esc(tx(T.demoMsg)) : `${R.i + 1} / ${n}`}</div></div></div>`;
}
function coach(pair, mood, quiet) {
  $('#msg').textContent = tx(pair);
  if (!quiet) say(tx(pair));
  $('#mn').innerHTML = minnu(64, mood === 'happy' ? 'cheer' : mood);
  const m = $('#mn'); m.classList.remove('hop'); void m.offsetWidth; if (mood === 'happy') m.classList.add('hop');
}
const PICK_TYPES = ['pattern', 'number', 'odd', 'turn', 'count', 'balance', 'kolam'];
function wrong(el, pair = T.again) {
  if (!R.demo) R.mistakes++;
  R.combo = 0; SFX.oops();
  const c = $('#combo'); if (c) c.classList.add('hide');
  if (el) { el.classList.remove('shake'); void el.offsetWidth; el.classList.add('shake'); }
  // hints: never leave a child stuck
  const p = R.puzzles[R.i];
  R.local.wrongs = (R.local.wrongs || 0) + 1;
  if (PICK_TYPES.includes(p.type) && R.local.wrongs === 2) {
    const n = p.type === 'odd' ? p.items.length : p.options.length;
    R.local.faded = R.local.faded || [];
    const cand = [...Array(n).keys()].filter((i) => i !== p.answer && !R.local.faded.includes(i));
    if (cand.length > 1) { R.local.faded.push(cand[0]); pair = T.hintFade; }
  } else if (R.local.wrongs >= (PICK_TYPES.includes(p.type) ? 3 : 2)) {
    R.local.guide = true; pair = T.hintHand;
  }
  coach(pair, 'oops');
  applyGuide();
}

// Where the next right tap is, for the guide hand.
function guideTarget(p) {
  if (PICK_TYPES.includes(p.type)) return `.opt[data-i="${p.answer}"]`;
  if (p.type === 'size') return `.opt[data-i="${p.answer[R.local.next || 0]}"]`;
  if (p.type === 'maze') { const [x, y] = R.local.pos || [0, 0]; return `.pad button[data-d="${L.mazeNextDir(p, x, y)}"]`; }
  if (p.type === 'grid') return R.local.sel === undefined ? null : `.opts .opt[data-k="${p.solution[R.local.sel]}"]`;
  return null;
}
function applyGuide() {
  const area = $('#area');
  if (!area || !R) return;
  area.querySelectorAll('.hand').forEach((h) => h.remove());
  area.querySelectorAll('.guide').forEach((g) => g.classList.remove('guide'));
  (R.local.faded || []).forEach((i) => { const b = area.querySelector(`.opt[data-i="${i}"]`); if (b) { b.classList.add('faded'); b.disabled = true; } });
  if (!R.local.guide || R.local.done) return;
  const sel = guideTarget(R.puzzles[R.i]);
  const t = sel && area.querySelector(sel);
  if (!t) return;
  t.classList.add('guide');
  const h = document.createElement('span'); h.className = 'hand'; h.textContent = '👆'; h.setAttribute('aria-hidden', 'true');
  t.appendChild(h);
}
function logDay(add) {
  const e = S.log[today()] = S.log[today()] || { rounds: 0, solved: 0, mistakes: 0 };
  for (const k in add) e[k] += add[k];
  const keep = Object.keys(S.log).sort().slice(-60); // two months is plenty
  for (const k of Object.keys(S.log)) if (!keep.includes(k)) delete S.log[k];
}
function right(extra, el) {
  if (R.demo) {
    S.seen[R.world] = true; persist();
    SFX.good(); burstAt(el);
    coach(T.yourTurn, 'happy');
    const round = R;
    setTimeout(() => { if (R === round && S.view === 'play') startRound(R.world, R.level, true); }, 1600);
    return;
  }
  R.combo++;
  logDay({ solved: 1 });
  if (R.sprint) {
    R.correct++; R.score += L.sprintPoints(R.combo);
    const sc = $('#sc'); if (sc) { sc.textContent = '⚡ ' + R.score; sc.classList.remove('pop'); void sc.offsetWidth; sc.classList.add('pop'); }
  }
  let msg = extra || T.good[Math.floor(Math.random() * T.good.length)];
  if (!extra && R.combo === 3) msg = T.combo3;
  if (!extra && R.combo === 5) msg = T.combo5;
  if (R.combo === 3 || R.combo === 5) { SFX.combo(); confetti(60); } else { SFX.good(); burstAt(el); }
  const c = $('#combo'); if (c) { c.textContent = '✨ x' + R.combo; c.classList.toggle('hide', R.combo < 2); c.classList.remove('pop'); void c.offsetWidth; c.classList.add('pop'); }
  coach(msg, 'happy');
  const wait = R.sprint ? (extra ? 900 : 450) : (extra ? 2200 : 1000);
  const round = R;
  setTimeout(() => {
    if (R !== round || S.view !== 'play') return;
    if (R.sprint) {
      if (Date.now() >= R.endAt) { finish(); return; }
      R.puzzles.push(L.makeSprintPuzzle(R.correct, R.r));
    }
    adapt();
    R.i++; R.local = {}; if (R.i >= R.puzzles.length) finish(); else render();
  }, wait);
}

// Ease off after two hard puzzles in a row; step up after three perfect ones.
function adapt() {
  if (R.sprint || R.demo || R.world === 'daily' || R.i + 1 >= R.puzzles.length) return;
  const w = R.local.wrongs || 0;
  if (w >= 2) { R.bad = (R.bad || 0) + 1; R.good = 0; } else if (w === 0) { R.good = (R.good || 0) + 1; R.bad = 0; } else { R.good = 0; R.bad = 0; }
  R.shift = R.shift || 0;
  let change = 0;
  if (R.bad >= 2 && R.level + R.shift > 0) { change = -1; R.bad = 0; }
  else if (R.good >= 3 && R.level + R.shift < 3) { change = 1; R.good = 0; }
  if (!change) return;
  R.shift += change;
  const seed = (Date.now() ^ Math.floor(Math.random() * 1e9)) >>> 0;
  for (let k = R.i + 1; k < R.puzzles.length; k++) R.puzzles[k] = L.makeRound(R.world, R.level + R.shift, seed + k)[0];
  if (change > 0) R.cheer = true;
}

function drawPuzzle() {
  const p = R.puzzles[R.i];
  let ask = T.ask[p.type];
  if (p.type === 'pattern' && p.blank !== p.seq.length - 1) ask = T.ask.patternGap;
  if (p.type === 'size') ask = p.ascending ? T.ask.sizeUp : T.ask.sizeDown;
  if (p.type === 'grid' && p.boxes) ask = [T.ask.grid[0] + '. ' + T.ask.gridBox[0], T.ask.grid[1] + '. ' + T.ask.gridBox[1]];
  if (p.type === 'turn') ask = p.turned ? T.ask.turnTurned : T.ask.turnSame;
  if (p.type === 'count') ask = p.mode === 'diff' ? T.ask.countDiff : T.ask.countOne;
  if (p.type === 'balance') ask = T.ask[p.ask];
  app.innerHTML = header(ask);
  if ($('#speak')) $('#speak').onclick = () => say(tx(ask), true);
  if ($('#skipdemo')) $('#skipdemo').onclick = () => { S.seen[R.world] = true; persist(); startRound(R.world, R.level, true); };
  say(R.demo ? tx(T.demoMsg) + ' ' + tx(ask) : tx(ask));
  if (R.cheer) { R.cheer = false; $('#msg').textContent = tx(T.harder); }
  ({ pattern: drawSeq, number: drawSeq, odd: drawOdd, size: drawSize, maze: drawMaze, grid: drawGrid, turn: drawTurn, count: drawCount, balance: drawBalance, kolam: drawKolam })[p.type](p, $('#area'));
}

// Numbers in Tamil numerals when a parent turns that on and the game is in Tamil.
const nf = (v) => (S.tamilNum && !S.lang ? L.tamilDigits(v) : String(v));
function drawSeq(p, area) {
  const isNum = p.type === 'number';
  const cell = (v) => (isNum ? esc(nf(v)) : shapeSVG(v, 0.9));
  area.innerHTML = `<div class="seq">${p.seq.map((v, i) => `<div class="slot ${v === null ? 'q' : ''}" ${v === null ? 'id="gap"' : ''} aria-label="${v === null ? '?' : esc(isNum ? v : shapeName(v))}">${v === null ? '?' : cell(v)}</div>`).join('')}</div>
    <div class="opts">${p.options.map((o, i) => `<button class="opt" data-i="${i}" aria-label="${esc(isNum ? o : shapeName(o))}">${cell(o)}</button>`).join('')}</div>`;
  area.querySelectorAll('.opt').forEach((b) => {
    b.onclick = () => {
      if (R.local.done) return;
      if (+b.dataset.i === p.answer) {
        R.local.done = true; b.classList.add('good');
        const g = $('#gap'); g.classList.remove('q'); g.classList.add('fill'); g.innerHTML = cell(p.options[p.answer]);
        right(null, g);
      } else wrong(b);
    };
  });
}

function drawOdd(p, area) {
  area.innerHTML = `<div class="opts">${p.items.map((it, i) => `<button class="opt emo" data-i="${i}" aria-label="${esc(S.lang ? it.en : it.ta)}">${it.e}<span>${esc(S.lang ? it.en : it.ta)}</span></button>`).join('')}</div>`;
  area.querySelectorAll('.opt').forEach((b) => {
    b.onclick = () => {
      if (R.local.done) return;
      if (+b.dataset.i === p.answer) {
        R.local.done = true; b.classList.add('good');
        const o = p.items[p.answer];
        right([`${o.ta} பொருந்தாது. மற்றவை ${p.groupCat.ta}.`, `The ${o.en} doesn't belong. The others are ${p.groupCat.en}.`], b);
      } else wrong(b);
    };
  });
}

function drawSize(p, area) {
  R.local.next = R.local.next || 0;
  area.innerHTML = `<div class="opts" style="align-items:flex-end">${p.items.map((s, i) => {
    const pos = p.answer.indexOf(i), tapped = pos < R.local.next;
    return `<button class="opt ${tapped ? 'good' : ''}" data-i="${i}" style="position:relative" aria-label="size ${Math.round(s * 100)}">${shapeSVG(p.token, s)}${tapped ? `<b style="position:absolute;top:2px;right:8px;font-size:18px">${pos + 1}</b>` : ''}</button>`;
  }).join('')}</div>`;
  area.querySelectorAll('.opt').forEach((b) => {
    b.onclick = () => {
      const i = +b.dataset.i;
      if (p.answer.indexOf(i) < R.local.next || R.local.done) return;
      if (p.answer[R.local.next] === i) {
        R.local.next++;
        if (R.local.next === p.answer.length) { R.local.done = true; drawSize(p, area); right(null, area); }
        else { SFX.step(); drawSize(p, area); }
      } else wrong(b);
    };
  });
}

function drawMaze(p, area) {
  R.local.pos = R.local.pos || [0, 0];
  const n = p.n, bw = n > 5 ? 3 : 4;
  const cells = [];
  for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) {
    const w = p.walls[y * n + x];
    const st = `border-top-width:${w & 1 ? bw : 0}px;border-right-width:${w & 2 ? bw : 0}px;border-bottom-width:${w & 4 ? bw : 0}px;border-left-width:${w & 8 ? bw : 0}px`;
    const here = R.local.pos[0] === x && R.local.pos[1] === y;
    const goal = x === n - 1 && y === n - 1;
    cells.push(`<div data-x="${x}" data-y="${y}" style="${st}">${here ? minnu(Math.round(300 / n)).replace(/width="\d+" height="\d+"/, 'width="92%" height="92%"') : goal ? LAMP : ''}</div>`);
  }
  area.innerHTML = `<div class="maze" id="mz" style="grid-template-columns:repeat(${n},1fr);grid-template-rows:repeat(${n},1fr)">${cells.join('')}</div>
    <div class="pad"><span></span><button data-d="N" aria-label="up">↑</button><span></span>
    <button data-d="W" aria-label="left">←</button><button data-d="S" aria-label="down">↓</button><button data-d="E" aria-label="right">→</button></div>`;
  const move = (d) => {
    if (R.local.done) return;
    const [x, y] = R.local.pos;
    if (!L.canMove(p, x, y, d)) {
      SFX.oops(); R.local.bumps = (R.local.bumps || 0) + 1;
      if (R.local.bumps >= 3) { R.local.guide = true; coach(T.hintHand, 'oops'); applyGuide(); } else coach(T.wall, 'oops', true);
      return;
    }
    const dx = { N: 0, E: 1, S: 0, W: -1 }[d], dy = { N: -1, E: 0, S: 1, W: 0 }[d];
    R.local.pos = [x + dx, y + dy];
    if (R.local.pos[0] === n - 1 && R.local.pos[1] === n - 1) { R.local.done = true; drawMaze(p, area); right(null, $('#mz')); }
    else { drawMaze(p, area); SFX.step(); }
  };
  area.querySelectorAll('.pad button').forEach((b) => { b.onclick = () => move(b.dataset.d); });
  area.querySelectorAll('#mz div').forEach((c) => {
    c.onclick = () => {
      const [x, y] = R.local.pos, cx = +c.dataset.x, cy = +c.dataset.y;
      const d = cx === x + 1 && cy === y ? 'E' : cx === x - 1 && cy === y ? 'W' : cy === y + 1 && cx === x ? 'S' : cy === y - 1 && cx === x ? 'N' : null;
      if (d) move(d);
    };
  });
  let sx = 0, sy = 0;
  const mz = $('#mz');
  mz.addEventListener('pointerdown', (e) => { sx = e.clientX; sy = e.clientY; });
  mz.addEventListener('pointerup', (e) => {
    const dx = e.clientX - sx, dy = e.clientY - sy;
    if (Math.max(Math.abs(dx), Math.abs(dy)) < 30) return;
    move(Math.abs(dx) > Math.abs(dy) ? (dx > 0 ? 'E' : 'W') : (dy > 0 ? 'S' : 'N'));
  });
  R.local.keys = (e) => { const d = { ArrowUp: 'N', ArrowDown: 'S', ArrowLeft: 'W', ArrowRight: 'E' }[e.key]; if (d && S.view === 'play' && R.puzzles[R.i] === p) { e.preventDefault(); move(d); } };
  window.onkeydown = R.local.keys;
}

function drawGrid(p, area) {
  R.local.board = R.local.board || p.puzzle.slice();
  const b = R.local.board, n = p.n, sel = R.local.sel;
  const gap = (i) => (p.boxes ? `margin-right:${i % n === 1 ? 6 : 0}px;margin-bottom:${Math.floor(i / n) === 1 ? 6 : 0}px` : '');
  area.innerHTML = `<div class="grid" style="grid-template-columns:repeat(${n},1fr)">${b.map((v, i) => `<button data-i="${i}" class="${p.puzzle[i] !== null ? 'given' : ''} ${sel === i ? 'sel' : ''}" style="${gap(i)}" aria-label="${v === null ? 'empty' : esc(shapeName(p.symbols[v]))}">${v === null ? '' : shapeSVG(p.symbols[v], 0.85)}</button>`).join('')}</div>
    <div class="opts">${p.symbols.map((s, k) => `<button class="opt" data-k="${k}" aria-label="${esc(shapeName(s))}" style="width:72px;height:72px">${shapeSVG(s, 0.85)}</button>`).join('')}</div>`;
  area.querySelectorAll('.grid button').forEach((c) => {
    c.onclick = () => { const i = +c.dataset.i; if (p.puzzle[i] !== null || b[i] !== null) return; R.local.sel = i; drawGrid(p, area); };
  });
  area.querySelectorAll('.opts .opt').forEach((o) => {
    o.onclick = () => {
      if (R.local.done) return;
      const i = R.local.sel;
      if (i === undefined || b[i] !== null) { coach(T.pickCell, 'happy'); return; }
      const k = +o.dataset.k;
      if (p.solution[i] === k) {
        b[i] = k; R.local.sel = undefined;
        const nextEmpty = b.indexOf(null);
        if (nextEmpty < 0) { R.local.done = true; drawGrid(p, area); right(null, area); }
        else { R.local.sel = nextEmpty; SFX.step(); drawGrid(p, area); }
      } else wrong(o);
    };
  });
  if (R.local.sel === undefined) { const e = b.indexOf(null); if (e >= 0) { R.local.sel = e; drawGrid(p, area); } }
}

function pickOne(area, answer, onGood) {
  area.querySelectorAll('.opt').forEach((b) => {
    b.onclick = () => {
      if (R.local.done) return;
      if (+b.dataset.i === answer) { R.local.done = true; b.classList.add('good'); onGood(b); } else wrong(b);
    };
  });
}
function drawTurn(p, area) {
  area.innerHTML = `<div class="seq"><div class="slot fill" style="width:110px;height:110px;padding:6px">${turnSVG(p.target, p.color)}</div></div>
    <div class="opts">${p.options.map((o, i) => `<button class="opt" data-i="${i}" aria-label="option ${i + 1}" style="padding:8px">${turnSVG(o, p.color)}</button>`).join('')}</div>`;
  pickOne(area, p.answer, (b) => right(null, b));
}
function drawCount(p, area) {
  const pic = (t) => (t.e ? `<span style="font-size:30px;line-height:1">${t.e}</span>` : `<span style="width:40px;height:40px;display:inline-block">${shapeSVG(t, 0.85)}</span>`);
  const head = p.mode === 'diff'
    ? `<div class="seq" style="align-items:center;font-size:30px;font-weight:800">${pic(p.target)}<span>−</span>${pic(p.other)}<span>= ?</span></div>`
    : `<div class="seq" style="align-items:center;font-size:30px;font-weight:800">${pic(p.target)}<span>= ?</span></div>`;
  area.innerHTML = `${head}<div class="countbox">${p.items.map((t) => `<span class="ci">${pic(t)}</span>`).join('')}</div>
    <div class="opts">${p.options.map((o, i) => `<button class="opt" data-i="${i}" aria-label="${o}">${esc(nf(o))}</button>`).join('')}</div>`;
  pickOne(area, p.answer, (b) => right(null, b));
}
function kolamSVG(n, cells, opts) {
  const o = opts || {}, set = new Set(cells), g = 100 / n, out = [];
  out.push(`<rect width="100" height="100" rx="10" fill="#8b2e1a"/>`);
  if (o.hide) {
    const hx = o.axis === 'v' ? 50 : 0, hy = o.axis === 'v' ? 0 : 50;
    out.push(`<rect x="${hx}" y="${hy}" width="${o.axis === 'v' ? 50 : 100}" height="${o.axis === 'v' ? 100 : 50}" fill="#c9705a" opacity=".55"/>`);
    out.push(`<text x="${o.axis === 'v' ? 75 : 50}" y="${o.axis === 'v' ? 58 : 82}" text-anchor="middle" font-size="22" font-weight="800" fill="#fff">?</text>`);
  }
  for (let c = 0; c < n * n; c++) {
    const x = (c % n) * g + g / 2, y = Math.floor(c / n) * g + g / 2, r = g * 0.42;
    if (set.has(c) && !(o.hide && (o.axis === 'v' ? (c % n) >= n / 2 : Math.floor(c / n) >= n / 2))) {
      out.push(`<path d="M${x} ${y - r}Q${x + r * 0.9} ${y - r * 0.9} ${x + r} ${y}Q${x + r * 0.9} ${y + r * 0.9} ${x} ${y + r}Q${x - r * 0.9} ${y + r * 0.9} ${x - r} ${y}Q${x - r * 0.9} ${y - r * 0.9} ${x} ${y - r}Z" fill="none" stroke="#fff" stroke-width="${g * 0.09}" stroke-linejoin="round"/>`);
      out.push(`<circle cx="${x}" cy="${y}" r="${g * 0.12}" fill="#ffd84d"/>`);
    } else out.push(`<circle cx="${x}" cy="${y}" r="${g * 0.07}" fill="#fff" opacity=".8"/>`);
  }
  if (o.axis) out.push(o.axis === 'v' ? `<line x1="50" y1="2" x2="50" y2="98" stroke="#ffd84d" stroke-width="1.6" stroke-dasharray="4 3"/>` : `<line x1="2" y1="50" x2="98" y2="50" stroke="#ffd84d" stroke-width="1.6" stroke-dasharray="4 3"/>`);
  return `<svg viewBox="0 0 100 100" width="100%" height="100%" aria-hidden="true">${out.join('')}</svg>`;
}
function drawKolam(p, area) {
  area.innerHTML = `<div class="seq"><div class="slot fill" style="width:150px;height:150px;padding:4px">${kolamSVG(p.n, p.shown, { hide: true, axis: p.axis })}</div></div>
    <div class="opts">${p.options.map((o, i) => `<button class="opt" data-i="${i}" aria-label="option ${i + 1}" style="padding:6px;width:110px;height:110px">${kolamSVG(p.n, o, { axis: p.axis })}</button>`).join('')}</div>`;
  pickOne(area, p.answer, (b) => right(null, b));
}
function drawBalance(p, area) {
  area.innerHTML = `<div class="scales">${p.scales.map((sc) => {
      const l = sc.heavyLeft ? sc.heavy : sc.light, rr = sc.heavyLeft ? sc.light : sc.heavy;
      return `<div class="scale">${scaleSVG(p.items[l], p.items[rr], sc.heavyLeft)}</div>`;
    }).join('')}</div>
    <div class="opts">${p.options.map((it, i) => `<button class="opt" data-i="${i}" aria-label="${esc(shapeName(p.items[it]))}">${shapeSVG(p.items[it], 0.85)}</button>`).join('')}</div>`;
  pickOne(area, p.answer, (b) => right(null, b));
}

// Re-apply hints after any puzzle redraw.
{
  const wrapG = (f) => function (...a) { const out = f.apply(this, a); applyGuide(); return out; };
  drawSeq = wrapG(drawSeq); drawOdd = wrapG(drawOdd); drawSize = wrapG(drawSize); drawMaze = wrapG(drawMaze);
  drawGrid = wrapG(drawGrid); drawTurn = wrapG(drawTurn); drawCount = wrapG(drawCount); drawBalance = wrapG(drawBalance); drawKolam = wrapG(drawKolam);
}

function finish() {
  if (S.view !== 'play') return;
  if (R.timer) { clearInterval(R.timer); R.timer = null; }
  const st = L.starsFor(R.mistakes);
  if (R.sprint) { R.newBest = R.score > S.sprintBest; S.sprintBest = Math.max(S.sprintBest, R.score); }
  else if (R.world === 'daily') S.dailyDone = today();
  else {
    S.stars[R.world] = S.stars[R.world] || [0, 0, 0];
    S.stars[R.world][R.level] = Math.max(S.stars[R.world][R.level] || 0, st);
  }
  if (!S.days.includes(today())) S.days.push(today());
  logDay({ rounds: 1, mistakes: R.mistakes || 0 });
  const sticker = L.nextSticker(S.stickers);
  if (sticker) S.stickers.push(sticker.id);
  persist();
  const due = S.breakMins > 0 && Date.now() - S.lastBreak >= S.breakMins * 60000;
  R.result = { st, sticker, due };
  go('result');
}
function result() {
  const { st, sticker, due } = R.result;
  const hasNext = !R.sprint && R.world !== 'daily' && R.level < 3;
  app.innerHTML = `<div class="panel result">
    ${due ? `<div class="break"><p class="prompt">${esc(tx(T.breakTitle))}</p><p>${esc(tx(T.breakText))}</p>
      <div class="row"><button class="coral" id="brk">${esc(tx(T.takeBreak))}</button><button class="ghost" id="more">${esc(tx(T.oneMore))}</button></div></div>` : ''}
    <div class="hop">${minnu(130)}</div><p class="prompt">${esc(tx(T.done))}</p>
    ${R.sprint ? `<p class="prompt">${esc(tx(T.timeUp))}</p><div class="stars">⚡ ${R.score}</div>
      <p><b>${R.newBest ? '🏆 ' + esc(tx(T.newBest)) : esc(tx(T.best)) + ': ' + S.sprintBest}</b> · ${esc(tx(T.solved))}: ${R.correct}</p>`
    : `<div class="stars" aria-label="${st} stars">${[0, 1, 2].map((i) => `<span class="sp" style="animation-delay:${i * 0.25}s">${i < st ? '★' : '☆'}</span>`).join('')}</div>`}
    ${sticker ? `<div class="newst"><span class="big-st">${sticker.e}</span><b>${esc(tx(T.newSticker))}</b> ${esc(S.lang ? sticker.en : sticker.ta)}</div>`
      : `<p><b>${esc(tx(T.allStickers))}</b></p>`}
    ${rankHTML()}
    <div class="row">${R.world === 'daily' ? '' : `<button class="${R.sprint ? 'coral' : 'ghost'}" id="again">${esc(tx(T.replay))}</button>`}
    ${hasNext ? `<button class="coral" id="next">${esc(tx(T.next))}</button>` : ''}
    <button class="ghost" id="hm">${esc(tx(R.world === 'daily' || R.sprint ? T.home : T.pick))}</button></div></div>`;
  SFX.win(); confetti(R.sprint && R.newBest ? 200 : 120);
  if (sticker) setTimeout(SFX.sticker, 900);
  if ($('#again')) $('#again').onclick = () => (R.sprint ? startSprint() : startRound(R.world, R.level));
  if (hasNext) $('#next').onclick = () => startRound(R.world, R.level + 1);
  $('#hm').onclick = () => go(R.world === 'daily' || R.sprint ? 'home' : 'worlds');
  if (due) {
    $('#brk').onclick = () => { S.lastBreak = Date.now(); go('home'); };
    $('#more').onclick = () => { S.lastBreak = Date.now(); $('.break').remove(); };
  }
}

let stickerTab = 'garden';
function stickers() {
  const owned = L.STICKERS.filter((st) => S.stickers.includes(st.id));
  const tabs = `<div class="row" style="justify-content:flex-start;margin:0 0 12px">${['garden', 'book'].map((t) => `<button class="pill tab" data-t="${t}" aria-pressed="${stickerTab === t}" style="color:inherit;background:${stickerTab === t ? 'var(--glow)' : 'var(--cell)'}">${esc(tx(T[t]))}</button>`).join('')}</div>`;
  if (stickerTab === 'book') {
    app.innerHTML = `<div class="panel"><p class="prompt">${esc(tx(T.stickers))}</p><p class="prompt2">${S.stickers.length} / ${L.STICKERS.length}</p>${tabs}
      <div class="sbook">${L.STICKERS.map((st) => S.stickers.includes(st.id)
        ? `<div class="sticker"><span>${st.e}</span><b>${esc(S.lang ? st.en : st.ta)}</b></div>`
        : `<div class="sticker empty" aria-label="locked"><span>?</span></div>`).join('')}</div></div>`;
  } else {
    app.innerHTML = `<div class="panel"><p class="prompt">${esc(tx(T.stickers))}</p>${tabs}
      <div class="garden" id="garden" aria-label="${esc(tx(T.garden))}"><span class="sun" aria-hidden="true"></span><span class="hill h1"></span><span class="hill h2"></span>
        ${owned.filter((st) => S.garden[st.id]).map((st) => `<span class="gs" data-id="${st.id}" style="left:${S.garden[st.id][0] * 100}%;top:${S.garden[st.id][1] * 100}%" role="img" aria-label="${esc(S.lang ? st.en : st.ta)}">${st.e}</span>`).join('')}</div>
      <p class="note">${esc(tx(T.gardenHelp))}</p>
      <div class="tray">${owned.map((st) => `<button class="tr ${S.garden[st.id] ? 'used' : ''}" data-id="${st.id}" aria-label="${esc(S.lang ? st.en : st.ta)}">${st.e}</button>`).join('') || `<span class="note">${esc(tx(T.newSticker))} ?</span>`}</div></div>`;
    app.querySelectorAll('.tr').forEach((b) => {
      b.onclick = () => {
        const id = +b.dataset.id;
        if (S.garden[id]) delete S.garden[id];
        else S.garden[id] = [0.1 + Math.random() * 0.75, 0.45 + Math.random() * 0.4];
        persist(); SFX.step(); render();
      };
    });
    const g = $('#garden');
    app.querySelectorAll('.gs').forEach((el) => {
      el.onpointerdown = (e) => {
        e.preventDefault(); el.setPointerCapture && el.setPointerCapture(e.pointerId); el.classList.add('drag');
        const move = (ev) => {
          const r = g.getBoundingClientRect();
          const x = Math.min(0.95, Math.max(0, (ev.clientX - r.left) / r.width)), y = Math.min(0.92, Math.max(0, (ev.clientY - r.top) / r.height));
          el.style.left = x * 100 + '%'; el.style.top = y * 100 + '%'; S.garden[+el.dataset.id] = [x, y];
        };
        const up = () => { el.classList.remove('drag'); persist(); el.removeEventListener('pointermove', move); el.removeEventListener('pointerup', up); };
        el.addEventListener('pointermove', move); el.addEventListener('pointerup', up);
      };
    });
  }
  app.querySelectorAll('.tab').forEach((b) => { b.onclick = () => { stickerTab = b.dataset.t; render(); }; });
}

let gate = null;
function progressHTML() {
  const wk = L.weekSummary(S.log, new Date());
  const max = Math.max(1, ...wk.days.map((d) => d.solved));
  const dayName = (k) => new Date(k + 'T12:00').toLocaleDateString(S.lang ? 'en' : 'ta', { weekday: 'narrow' });
  const score = (w) => LV.reduce((a, l) => a + starsOf(w, l), 0);
  const played = L.WORLDS.filter((w) => score(w) > 0);
  const strong = played.slice().sort((a, b) => score(b) - score(a))[0];
  const next = L.WORLDS.filter((w) => w !== strong).sort((a, b) => score(a) - score(b))[0];
  return `<div class="prog"><p><b>${esc(tx(T.progress))}</b></p>
    <div class="wkstats"><span><b>${wk.daysPlayed}</b>${esc(tx(T.wkDays))}</span><span><b>${wk.rounds}</b>${esc(tx(T.wkRounds))}</span><span><b>${wk.solved}</b>${esc(tx(T.wkSolved))}</span></div>
    <div class="bars" aria-hidden="true">${wk.days.map((d) => `<span><i style="height:${Math.round((d.solved / max) * 60)}px"></i><small>${esc(dayName(d.key))}</small></span>`).join('')}</div>
    <p><b>${esc(tx(T.skills))}</b></p>
    <div class="skills">${L.WORLDS.map((w) => `<div><span>${esc(tx(L.SKILLS[w]))}</span><meter min="0" max="12" value="${score(w)}"></meter><span class="note">${score(w)}/12</span></div>`).join('')}</div>
    ${strong ? `<p>💪 ${esc(tx(T.strong))}: <b>${esc(tx(L.SKILLS[strong]))}</b> · 🌱 ${esc(tx(T.next))}: <b>${esc(tx(L.SKILLS[next]))}</b></p>` : ''}</div>`;
}
function parents() {
  if (!gate || !gate.open) {
    const a = 11 + Math.floor(Math.random() * 30), b2 = 12 + Math.floor(Math.random() * 30);
    gate = { a, b: b2, open: false };
    app.innerHTML = `<div class="panel gate"><p class="prompt">${esc(tx(T.parents))}</p>
      <p>${esc(tx(T.gateQ))} ${a} + ${b2}?</p>
      <form id="gf"><input id="gate-answer" inputmode="numeric" autocomplete="off" aria-label="answer"> <button class="coral" type="submit">${esc(tx(T.enter))}</button></form></div>`;
    $('#gf').onsubmit = (e) => { e.preventDefault(); if (+$('#gate-answer').value === gate.a + gate.b) { gate.open = true; render(); } else { $('#gate-answer').value = ''; } };
    return;
  }
  const rows = L.WORLDS.map((w) => `<tr><td>${esc(tx(T.worlds[w]))}</td>${LV.map((l) => `<td class="st">${'★'.repeat(starsOf(w, l))}${'☆'.repeat(3 - starsOf(w, l))}</td>`).join('')}</tr>`).join('');
  app.innerHTML = `<div class="panel"><p class="prompt">${esc(tx(T.parents))}</p>
    <table><thead><tr><th></th>${T.levels.map((lv) => `<th>${esc(tx(lv))}</th>`).join('')}</tr></thead><tbody>${rows}</tbody></table>
    <p>${esc(tx(T.daysPlayed))}: ${S.days.length} · ${esc(tx(T.stickers))}: ${S.stickers.length} / ${L.STICKERS.length} · ${esc(tx(T.sprint))} ${esc(tx(T.best))}: ${S.sprintBest}</p>
    ${progressHTML()}
    <p><b>${esc(tx(T.breakSetting))}</b></p>
    <div class="row" style="justify-content:flex-start">${[0, 10, 15, 20].map((m) => `<button class="pill brk" data-m="${m}" aria-pressed="${S.breakMins === m}" style="color:inherit;background:${S.breakMins === m ? 'var(--glow)' : 'var(--cell)'}">${m ? m + ' ' + esc(tx(T.mins)) : esc(tx(T.off))}</button>`).join('')}</div>
    <div class="row" style="justify-content:flex-start">
      <button class="pill" id="voicebtn" aria-pressed="${S.voice}" style="color:inherit;background:${S.voice ? 'var(--glow)' : 'var(--cell)'}">🔊 ${esc(tx(T.readAloud))}</button>
      <button class="pill" id="demosbtn" style="color:inherit;background:var(--cell)">👆 ${esc(tx(T.replayDemos))}</button></div>
    ${voiceFor(S.lang ? 'en' : 'ta') ? '' : `<p class="note">${esc(tx(T.noVoice))}</p>`}
    <div class="row" style="justify-content:flex-start"><button class="pill" id="tnum" aria-pressed="${S.tamilNum}" style="color:inherit;background:${S.tamilNum ? 'var(--glow)' : 'var(--cell)'}">${esc(tx(T.tamilNum))}</button></div>
    <p class="note">${esc(tx(T.tamilNumNote))}</p>
    <p><b>${esc(tx(T.festTitle))}</b></p>
    <div class="row" style="justify-content:flex-start">${[['auto', T.festAuto], ['off', T.festOff], ['pongal', T.pongal], ['deepavali', T.deepavali]].map(([k, lbl]) => `<button class="pill fst" data-f="${k}" aria-pressed="${S.fest === k}" style="color:inherit;background:${S.fest === k ? 'var(--glow)' : 'var(--cell)'}">${esc(tx(lbl))}</button>`).join('')}</div>
    <p class="note">${esc(tx(T.privacy))}</p>
    <button class="ghost" id="rst">${esc(tx(T.reset))}</button> <span id="rsm" class="note"></span></div>`;
  $('#voicebtn').onclick = () => { S.voice = !S.voice; persist(); render(); };
  $('#tnum').onclick = () => { S.tamilNum = !S.tamilNum; persist(); render(); };
  app.querySelectorAll('.fst').forEach((b) => { b.onclick = () => { S.fest = b.dataset.f; persist(); render(); }; });
  $('#demosbtn').onclick = () => { S.seen = {}; persist(); $('#demosbtn').textContent = '✓ ' + tx(T.replayDemos); };
  app.querySelectorAll('.brk').forEach((b) => { b.onclick = () => { S.breakMins = +b.dataset.m; persist(); render(); }; });
  $('#rst').onclick = () => { S.stars = {}; S.stickers = []; S.days = []; S.dailyDone = ''; S.sprintBest = 0; S.garden = {}; S.log = {}; persist(); render(); $('#rsm').textContent = tx(T.resetDone); };
}

$('#lang-ta').onclick = () => setLang(0);
$('#lang-en').onclick = () => setLang(1);
$('#back').onclick = () => { window.onkeydown = null; if ((S.view === 'play' || S.view === 'result') && R && R.world !== 'daily' && !R.sprint) go('worlds'); else { if (gate) gate.open = false; go('home'); } };
if ('speechSynthesis' in window) speechSynthesis.onvoiceschanged = () => { if (S.view === 'play') { const b = $('#speak'); if (b) b.disabled = !voiceFor(S.lang ? 'en' : 'ta'); } };
window.__minnuRound = () => R; // used by the smoke test
const boot = (d) => {
  if (d && d.stars) { S.stars = d.stars; S.lang = d.lang || 0; S.sound = d.sound !== false; S.stickers = d.stickers || S.stickers; S.days = d.days || S.days; S.dailyDone = d.dailyDone || S.dailyDone; if (d.breakMins !== undefined) S.breakMins = d.breakMins; if (d.sprintBest) S.sprintBest = d.sprintBest; if (d.seen) S.seen = d.seen; if (d.garden) S.garden = d.garden; if (d.tamilNum) S.tamilNum = true; if (d.fest) S.fest = d.fest; if (d.log) S.log = d.log; if (d.voice === false) S.voice = false; }
  setLang(S.lang);
};
if (hot) hot.ready(boot); else boot({});
}
