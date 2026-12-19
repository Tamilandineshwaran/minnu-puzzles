# Minnu Puzzles: Google Play listing (draft)

Draft text for Play Console. Check every line before you paste it; nothing here has been submitted.

## App details

- **App name (30 max):** Minnu Puzzles: Tamil Logic (26)
  Other options: "Minnu Puzzles" (13), "மின்னு புதிர்கள்" (Tamil listing).
- **Category:** Education (secondary tag: Puzzle)
- **Tags:** Brain games, Puzzle, Kids, Education
- **Contains ads:** Yes
- **In-app purchases:** Yes (one-time "Remove ads")

## Short description (80 max)

English (76): Logic puzzles in Tamil & English for kids 5-9: patterns, mazes, kolam & more
Tamil (79): 5-9 வயதுக் குழந்தைகளுக்கு தமிழ், ஆங்கிலத் தர்க்கப் புதிர்கள்: வரிசை, வழி, கோலம்

## Full description (English)

Meet Minnu, a friendly firefly who loves to think! Minnu Puzzles is a logic game for
children aged 5 to 9, in Tamil and English. Every question is read aloud, so even
children who can't read yet can play.

10 puzzle worlds, each with Easy, Medium, Hard and Master levels:
• Patterns: what comes next?
• Numbers: find the missing number
• Odd one out: which one doesn't belong?
• Small to big: put things in order
• Mazes: guide Minnu to the lamp
• Shape grid: a first sudoku with shapes
• Turn it: find the same picture, turned
• Count: how many are there?
• Balance: which is heavier?
• Kolam: finish the kolam so both sides match

Why children love it
• Confetti, cheerful sounds and "3 in a row!" combos
• A sticker garden to decorate with 24 Tamil-flavoured stickers
• A journey map where Minnu waits at the next world
• Today's puzzle mix and a 60-second Brain Sprint (grown-ups love it too)
• Rounds that adjust: a little easier after a hard patch, a little harder after a perfect run

Why parents like it
• Tamil and English, one language on screen at a time
• Tamil numerals (௧ ௨ ௩) can be switched on
• A guided first puzzle and gentle hints, never a dead end
• A weekly view of what your child played and the skills each world builds
• A break reminder between rounds (you choose 10, 15 or 20 minutes, or off)
• Puzzles work offline
• The parents' area is behind a simple sum

Ads and privacy
Minnu Puzzles is free and supported by child-safe ads from Google AdMob: rated G,
never personalised, and the app does not use the advertising ID. Ads appear only on
menu screens and between rounds, never in the middle of a puzzle. A one-time purchase
in the parents' area removes all ads. The app has no accounts and keeps your child's
progress on the phone.

## Full description (Tamil)

மின்னுவைச் சந்தியுங்கள்! யோசிக்க விரும்பும் ஒரு நட்பான மின்மினிப் பூச்சி. மின்னு புதிர்கள்
5 முதல் 9 வயதுக் குழந்தைகளுக்கான தர்க்க விளையாட்டு, தமிழிலும் ஆங்கிலத்திலும். ஒவ்வொரு
கேள்வியும் சத்தமாக வாசிக்கப்படும், அதனால் படிக்கத் தெரியாத குழந்தைகளும் விளையாடலாம்.

10 புதிர் உலகங்கள், ஒவ்வொன்றிலும் எளிது, நடுத்தரம், கடினம், மாஸ்டர் நிலைகள்:
வடிவ வரிசை, எண்கள், பொருந்தாதது, சிறியதிலிருந்து பெரியது, வழி கண்டுபிடி, வடிவக் கட்டம்,
சுழல் படம், எண்ணு, தராசு, கோலம்.

• வண்ணக் கொண்டாட்டம், ஒலிகள், தொடர் வெற்றிக்குப் பரிசு
• 24 ஸ்டிக்கர்களுடன் ஸ்டிக்கர் தோட்டம்
• இன்றைய புதிர் கலவை, 60 விநாடி மூளை ஓட்டம்
• தமிழ் எண்கள் (௧ ௨ ௩) விருப்பம்
• பெற்றோருக்கு வாராந்திர முன்னேற்றம், இடைவேளை நினைவூட்டல்
• புதிர்கள் இணையம் இல்லாமலும் விளையாடலாம்

விளம்பரங்கள்: Google AdMob குழந்தைகளுக்கு ஏற்ற விளம்பரங்கள் மட்டும் (G மதிப்பீடு,
தனிப்பயனாக்கம் இல்லை). புதிரின் நடுவில் விளம்பரம் வராது. பெற்றோர் பகுதியில் ஒருமுறை
வாங்கினால் எல்லா விளம்பரங்களும் நீங்கும்.

(Please have a Tamil speaker read this through before publishing.)

## Graphics (in this folder)

- `icon-512.png`: app icon, 512 x 512 (Play rounds the corners)
- `feature-graphic.png`: 1024 x 500
- Phone screenshots: still needed, 2 to 8 images. Take them on your phone from the
  installed app (home, journey map, a kolam puzzle, the sticker garden, the parents' view).

Both images are drawn in code by `tool/make_icon.py`, so there is nothing to license.

## Target audience and content (Play Console > App content)

- **Target age groups:** 5 and under, 6-8, 9-12. This puts the app in the Families policy.
- **Ads:** declare "Contains ads". Use only Families-certified ad networks (AdMob with
  child-directed settings, which the code already sets).
- **Content rating questionnaire:** no violence, no user content, no chat, no gambling.
- **Data safety:** the app itself collects nothing. The Google Mobile Ads SDK does collect
  and share some data for ads (for example IP-based approximate location, app interactions,
  diagnostics and device identifiers other than the advertising ID). Answer this section from
  Google's own AdMob Data safety guidance for your SDK version; don't copy this paragraph.
- **Privacy policy URL:** required. A draft is in `privacy_policy.md`; host it on a page you
  control (for example dbsventures.in) and paste the link.

## In-app product

- Product id: `remove_ads` (must match `lib/services/ad_free.dart`)
- Type: one-time, non-consumable
- Name: Remove ads / விளம்பரங்களை நீக்கு
- Suggested price: Rs 199 in India, around $3.99 elsewhere

## Release notes (first release)

English: Welcome to Minnu Puzzles! 10 puzzle worlds in Tamil and English.
Tamil: மின்னு புதிர்களுக்கு வரவேற்பு! தமிழிலும் ஆங்கிலத்திலும் 10 புதிர் உலகங்கள்.
