import '../logic/models.dart';

/// Every piece of text as a (Tamil, English) pair.
typedef Bi = (String ta, String en);

class Str {
  static const appName = ('மின்னு புதிர்கள்', 'Minnu Puzzles'); // working name, change in one place
  static const tagline = ('வடிவம், எண், வழி, கட்டம்: மின்னுவுடன் யோசித்து விளையாடு!', 'Shapes, numbers, mazes and grids: think and play with Minnu!');
  static const play = ('விளையாடு', 'Play');
  static const pick = ('ஒரு விளையாட்டைத் தேர்ந்தெடு', 'Pick a game');
  static const levels = [('எளிது', 'Easy'), ('நடுத்தரம்', 'Medium'), ('கடினம்', 'Hard'), ('மாஸ்டர்', 'Master')];
  static const ages = ['5-6', '6-7', '8-9', '10+'];
  static const locked = ('பூட்டு', 'Locked');
  static const hello = ('வணக்கம்! நான் மின்னு. வா, யோசிப்போம்!', "Hi! I'm Minnu. Let's think together!");
  static const good = [('சூப்பர்!', 'Great!'), ('நன்று!', 'Well done!'), ('சரியாகக் கண்டுபிடித்தாய்!', 'You got it!')];
  static const again = ('மீண்டும் முயற்சி செய்!', 'Try again!');
  static const wall = ('அங்கே சுவர் இருக்கிறது', "There's a wall there");
  static const pickCell = ('ஒரு காலி கட்டத்தைத் தொடு', 'Tap an empty square');
  static const done = ('முடிந்தது!', 'All done!');
  static const replay = ('மீண்டும் விளையாடு', 'Play again');
  static const next = ('அடுத்த நிலை', 'Next level');
  static const parents = ('பெற்றோர் பகுதி', 'Parents');
  static const gateQ = ('பெற்றோர் மட்டும்: இந்தக் கூட்டலின் விடை?', 'Grown-ups only: what is');
  static const open = ('திற', 'Open');
  static const reset = ('முன்னேற்றத்தை அழி', 'Clear progress');
  static const privacy = (
    'விளையாட இணையம் தேவையில்லை. இணையம் இருக்கும்போது, Google AdMob குழந்தைகளுக்கு ஏற்ற விளம்பரங்களைக் காட்டும்: G மதிப்பீடு, தனிப்பயனாக்கம் இல்லை, விளம்பர ID இல்லை. விளம்பரங்கள் மெனு திரைகளிலும் சுற்றுகளுக்கு இடையிலும் மட்டும், புதிரின் நடுவில் ஒருபோதும் இல்லை. முன்னேற்றம் இந்தச் சாதனத்திலும், ஃபோனில் Google காப்புப்பிரதி இயக்கத்தில் இருந்தால் உங்கள் Google கணக்கிலும் சேமிக்கப்படும்.',
    'Games work without internet. When online, the app shows child-safe ads from Google AdMob: rated G, never personalised, no advertising ID. Ads sit on menu screens and between rounds, never in the middle of a puzzle. Progress is saved on this device, and in your own Google backup if the phone has that on.'
  );
  static const privacyLink = ('தனியுரிமைக் கொள்கை', 'Privacy policy');
  static const bonus = ('🎬 கூடுதல் ஸ்டிக்கர் (சிறிய விளம்பரம்)', '🎬 Bonus sticker (short ad)');
  static const bonusTitle = ('இது ஒரு விளம்பரம்', 'This is an ad');
  static const bonusText = ('ஒரு சிறிய வீடியோ விளம்பரம் வரும். முடிந்ததும் உனக்கு ஒரு கூடுதல் ஸ்டிக்கர்!', 'A short video ad will play. When it ends, you get a bonus sticker!');
  static const watch = ('பார்', 'Watch');
  static const noThanks = ('வேண்டாம்', 'No thanks');
  static const bonusGot = ('கூடுதல் ஸ்டிக்கர் கிடைத்தது!', 'Bonus sticker!');
  static const adsTitle = ('விளம்பரங்கள்', 'Ads');
  static const removeAds = ('எல்லா விளம்பரங்களையும் நீக்கு', 'Remove all ads');
  static const removeAdsNote = ('ஒருமுறை வாங்கினால் போதும். இந்த Google கணக்கில் விளம்பரங்கள் இனி வராது.', 'One purchase, and ads never show again on this Google account.');
  static const restore = ('வாங்கியதை மீட்டெடு', 'Restore purchase');
  static const adsOff = ('விளம்பரங்கள் இல்லை. நன்றி!', 'Ads are off. Thank you!');
  static const notOnSale = ('ஆப் Google Play-ல் வந்ததும் கிடைக்கும்.', 'Available once the app is on Google Play.');

  static const daily = ('இன்றைய புதிர் கலவை', "Today's puzzle mix");
  static const dailySub = ('5 புதிய புதிர்கள்', '5 new puzzles');
  static const dailyShort = ('இன்றைய கலவை', "Today's mix");
  static const dailyDone = ('இன்று முடிந்தது', 'Done today');
  static const stickers = ('ஸ்டிக்கர் புத்தகம்', 'Sticker book');
  static const newSticker = ('புதிய ஸ்டிக்கர்!', 'New sticker!');
  static const allStickers = ('எல்லா ஸ்டிக்கர்களும் கிடைத்துவிட்டன!', 'You have every sticker!');
  static const week = ('இந்த வாரம்', 'This week');
  static const daysPlayed = ('விளையாடிய நாட்கள்', 'Days played');
  static const combo3 = ('அருமை! 3 தொடர்ச்சியாக!', 'Amazing! 3 in a row!');
  static const combo5 = ('5 தொடர்ச்சியாக! நீ ஒளிர்கிறாய்!', '5 in a row! You are glowing!');
  static const breakTitle = ('ஓய்வு நேரம்!', 'Break time!');
  static const breakText = ('நன்றாக விளையாடினாய்! கண்களுக்கு ஓய்வு கொடு, மரம் போல் நீட்டி நில்.', 'Great playing! Rest your eyes and stretch tall like a tree.');
  static const takeBreak = ('ஓய்வு எடு', 'Take a break');
  static const oneMore = ('இன்னும் ஒரு சுற்று', 'One more round');
  static const breakSetting = ('ஓய்வு நினைவூட்டல்', 'Break reminder');
  static const off = ('இல்லை', 'Off');
  static const mins = ('நிமி', 'min');
  static const starsWord = ('நட்சத்திரங்கள்', 'stars');
  static const moreTo = ('இன்னும்', 'more to');
  static const home = ('முகப்பு', 'Home');
  static const sprint = ('மூளை ஓட்டம்', 'Brain Sprint');
  static const tamilNum = ('தமிழ் எண்கள் (௧ ௨ ௩)', 'Tamil numerals (௧ ௨ ௩)');
  static const tamilNumNote = ('தமிழில் விளையாடும்போது எண்கள் ௧ ௨ ௩ என்று தெரியும்.', 'When playing in Tamil, numbers show as ௧ ௨ ௩.');
  static const festTitle = ('பண்டிகை அலங்காரம்', 'Festival look');
  static const festOptions = [('auto', ('தானாக (பொங்கல்)', 'Automatic (Pongal)')), ('off', ('இல்லை', 'Off')), ('pongal', ('பொங்கல்', 'Pongal')), ('deepavali', ('தீபாவளி', 'Deepavali'))];
  static const happyPongal = ('இனிய பொங்கல் வாழ்த்துகள்!', 'Happy Pongal!');
  static const happyDeepavali = ('இனிய தீபாவளி வாழ்த்துகள்!', 'Happy Deepavali!');
  static const progress = ('இந்த வாரம்', 'This week');
  static const wkDays = ('விளையாடிய நாட்கள்', 'Days played');
  static const wkRounds = ('முடித்த சுற்றுகள்', 'Rounds finished');
  static const wkSolved = ('தீர்த்த புதிர்கள்', 'Puzzles solved');
  static const skills = ('திறன்கள்', 'Skills');
  static const strongest = ('பலம்', 'Strongest');
  static const practiseNext = ('அடுத்து பயிற்சி', 'Practise next');
  static const harder = ('நீ அசத்துகிறாய்! இப்போது கொஞ்சம் கடினம்!', "You're on fire! Here comes a harder one!");
  static const journey = ('மின்னுவின் பயணம்', "Minnu's journey");
  static const pickLevel = ('ஒரு நிலையைத் தேர்ந்தெடு', 'Pick a level');
  static const garden = ('தோட்டம்', 'Garden');
  static const book = ('புத்தகம்', 'Book');
  static const gardenHelp = ('ஸ்டிக்கரைத் தொட்டு தோட்டத்தில் வை. இழுத்து நகர்த்து.', 'Tap a sticker to put it in the garden. Drag to move it.');
  static const close = ('மூடு', 'Close');
  static const demoMsg = ('கை காட்டும் இடத்தில் தொடு!', 'Watch the hand and tap where it points!');
  static const yourTurn = ('அருமை! இப்போது நீ முயற்சி செய்!', 'Great! Now you try!');
  static const skip = ('தவிர்', 'Skip');
  static const hintFade = ('ஒன்றை நீக்கினேன். மீண்டும் பார்!', 'I took one away. Look again!');
  static const hintHand = ('கை காட்டும் இடத்தைப் பார்!', 'Look where the hand points!');
  static const readAloud = ('குரலில் படித்துக் காட்டு', 'Read questions aloud');
  static const noVoice = ('இந்த ஃபோனில் தமிழ்க் குரல் இல்லை. பெரியவரிடம் படித்துக் காட்டச் சொல்!', 'This phone has no English voice. Ask a grown-up to read it to you!');
  static const noVoiceFix = (
    'இந்த ஃபோனில் தமிழ்க் குரல் இல்லை, அதனால் கேள்விகளைப் படித்துக் காட்ட முடியாது. ஃபோன் அமைப்புகளில் Text-to-speech பகுதியில் தமிழ்க் குரலை நிறுவுங்கள்.',
    "This phone has no English voice, so questions can't be read aloud. Install English in the phone's Text-to-speech settings.",
  );
  static const replayDemos = ('வழிகாட்டும் முதல் புதிர்களை மீண்டும் காட்டு', 'Show the guided first puzzles again');
  static const listen = ('கேள்', 'Listen');
  static const sprintSub = ('60 விநாடிகள்', '60 seconds');
  static const best = ('சிறந்தது', 'Best');
  static const newBest = ('புதிய சாதனை!', 'New best score!');
  static const timeUp = ('நேரம் முடிந்தது!', "Time's up!");
  static const solved = ('தீர்த்தவை', 'Solved');

  static const worlds = <World, Bi>{
    World.pattern: ('வடிவ வரிசை', 'Patterns'),
    World.number: ('எண் வரிசை', 'Numbers'),
    World.odd: ('பொருந்தாதது', 'Odd one out'),
    World.size: ('சிறிது பெரிது', 'Small to big'),
    World.maze: ('வழி தேடு', 'Mazes'),
    World.grid: ('வடிவக் கட்டம்', 'Shape grid'),
    World.turn: ('சுழல் படம்', 'Turn it'),
    World.count: ('எண்ணு', 'Count'),
    World.balance: ('தராசு', 'Balance'),
    World.kolam: ('கோலம்', 'Kolam'),
  };

  static Bi ask(Puzzle p) => switch (p) {
        PatternPuzzle(:final blank, :final seq) => blank == seq.length - 1
            ? ('அடுத்து என்ன வரும்?', 'What comes next?')
            : ('இடைவெளியில் எது வரும்?', 'What goes in the gap?'),
        NumberPuzzle() => ('விடுபட்ட எண் எது?', 'Which number is missing?'),
        OddPuzzle() => ('எது பொருந்தவில்லை?', 'Which one does not belong?'),
        SizePuzzle(:final ascending) => ascending
            ? ('சிறியதிலிருந்து பெரியது வரை தொடு', 'Tap from smallest to biggest')
            : ('பெரியதிலிருந்து சிறியது வரை தொடு', 'Tap from biggest to smallest'),
        MazePuzzle() => ('மின்னுவை விளக்கிடம் கொண்டு செல்', 'Take Minnu to the lamp'),
        GridPuzzle(:final boxes) => boxes
            ? ('ஒவ்வொரு வரிசையிலும் நெடுவரிசையிலும் ஒவ்வொரு வடிவமும் ஒருமுறை. சிறிய பெட்டிகளிலும் ஒருமுறை மட்டுமே',
                'Every row and column has each shape once. Each small box too')
            : ('ஒவ்வொரு வரிசையிலும் நெடுவரிசையிலும் ஒவ்வொரு வடிவமும் ஒருமுறை', 'Every row and column has each shape once'),
        TurnPuzzle(:final turned) =>
          turned ? ('சுழற்றினால் இதே படம் எது?', 'Which is the same picture, turned?') : ('இதே படம் எது?', 'Find the same picture'),
        CountPuzzle(:final diff) => diff
            ? ('முதலாவது இரண்டாவதை விட எத்தனை அதிகம்?', 'How many more of the first than the second?')
            : ('இவை எத்தனை உள்ளன?', 'How many of these are there?'),
        BalancePuzzle(:final ask) => switch (ask) {
            BalanceAsk.heavier => ('எது கனமானது?', 'Which one is heavier?'),
            BalanceAsk.heaviest => ('தராசுகளைப் பார். எது மிகக் கனமானது?', 'Look at the scales. Which is the heaviest?'),
            BalanceAsk.lightest => ('தராசுகளைப் பார். எது மிக இலேசானது?', 'Look at the scales. Which is the lightest?'),
          },
        KolamPuzzle() => ('இரண்டு பக்கமும் ஒன்றுபோல் இருக்கும் கோலம் எது?', 'Which kolam is the same on both sides?'),
      };

  static Bi oddExplain(OddPuzzle p) {
    final o = p.items[p.answer];
    return ('${o.ta} பொருந்தாது. மற்றவை ${p.group.ta}.', "The ${o.en} doesn't belong. The others are ${p.group.en}.");
  }
}
