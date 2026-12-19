import 'models.dart';

const kShapes = <Named>[
  Named('circle', 'circle', 'வட்டம்'),
  Named('square', 'square', 'சதுரம்'),
  Named('triangle', 'triangle', 'முக்கோணம்'),
  Named('star', 'star', 'நட்சத்திரம்'),
  Named('heart', 'heart', 'இதயம்'),
  Named('diamond', 'diamond', 'சாய்சதுரம்'),
];

const kColors = <ColorInfo>[
  ColorInfo('red', 'red', 'சிவப்பு', 0xFFE63946),
  ColorInfo('blue', 'blue', 'நீலம்', 0xFF2A6FDB),
  ColorInfo('yellow', 'yellow', 'மஞ்சள்', 0xFFF2B705),
  ColorInfo('green', 'green', 'பச்சை', 0xFF2A9D5C),
  ColorInfo('purple', 'purple', 'ஊதா', 0xFF8E44AD),
  ColorInfo('orange', 'orange', 'ஆரஞ்சு', 0xFFF77F00),
];

const kCategories = <Category>[
  Category('fruit', 'fruits', 'பழங்கள்', 'food', [
    Item('🍎', 'apple', 'ஆப்பிள்'), Item('🍌', 'banana', 'வாழைப்பழம்'), Item('🍇', 'grapes', 'திராட்சை'),
    Item('🍊', 'orange', 'ஆரஞ்சு'), Item('🍉', 'watermelon', 'தர்பூசணி'), Item('🥭', 'mango', 'மாம்பழம்'),
    Item('🍍', 'pineapple', 'அன்னாசி'),
  ]),
  Category('veg', 'vegetables', 'காய்கறிகள்', 'food', [
    Item('🥕', 'carrot', 'கேரட்'), Item('🍆', 'brinjal', 'கத்தரிக்காய்'), Item('🥔', 'potato', 'உருளைக்கிழங்கு'),
    Item('🌽', 'corn', 'சோளம்'), Item('🥦', 'broccoli', 'ப்ரோக்கோலி'), Item('🧅', 'onion', 'வெங்காயம்'),
    Item('🌶️', 'chilli', 'மிளகாய்'),
  ]),
  Category('land', 'animals that live on land', 'நிலத்தில் வாழும் விலங்குகள்', 'animal', [
    Item('🐄', 'cow', 'பசு'), Item('🐒', 'monkey', 'குரங்கு'), Item('🐯', 'tiger', 'புலி'), Item('🐶', 'dog', 'நாய்'),
    Item('🐱', 'cat', 'பூனை'), Item('🐐', 'goat', 'ஆடு'), Item('🦁', 'lion', 'சிங்கம்'),
  ]),
  Category('water', 'animals that live in water', 'நீரில் வாழும் உயிரினங்கள்', 'animal', [
    Item('🐟', 'fish', 'மீன்'), Item('🐬', 'dolphin', 'டால்பின்'), Item('🐙', 'octopus', 'ஆக்டோபஸ்'),
    Item('🦀', 'crab', 'நண்டு'), Item('🐳', 'whale', 'திமிங்கலம்'), Item('🦈', 'shark', 'சுறா'),
  ]),
  Category('fly', 'creatures that fly', 'பறக்கும் உயிரினங்கள்', 'animal', [
    Item('🐦', 'bird', 'பறவை'), Item('🦋', 'butterfly', 'வண்ணத்துப்பூச்சி'), Item('🐝', 'bee', 'தேனீ'),
    Item('🦜', 'parrot', 'கிளி'), Item('🦅', 'eagle', 'கழுகு'), Item('🦉', 'owl', 'ஆந்தை'),
  ]),
  Category('vehicle', 'vehicles', 'வாகனங்கள்', 'vehicle', [
    Item('🚗', 'car', 'மகிழுந்து'), Item('🚌', 'bus', 'பேருந்து'), Item('🚲', 'bicycle', 'மிதிவண்டி'),
    Item('🚂', 'train', 'தொடர்வண்டி'), Item('🛺', 'auto rickshaw', 'ஆட்டோ'), Item('🚜', 'tractor', 'டிராக்டர்'),
  ]),
  Category('sky', 'things in the sky', 'வானில் இருப்பவை', 'sky', [
    Item('☀️', 'sun', 'சூரியன்'), Item('🌙', 'moon', 'நிலா'), Item('⭐', 'star', 'நட்சத்திரம்'),
    Item('☁️', 'cloud', 'மேகம்'), Item('🌈', 'rainbow', 'வானவில்'),
  ]),
  Category('clothes', 'clothes', 'உடைகள்', 'clothes', [
    Item('👕', 'shirt', 'சட்டை'), Item('👗', 'frock', 'கவுன்'), Item('👖', 'trousers', 'கால்சட்டை'),
    Item('🧦', 'socks', 'காலுறை'), Item('🧢', 'cap', 'தொப்பி'), Item('👟', 'shoe', 'காலணி'),
  ]),
];

const kRoundLength = <World, int>{
  World.pattern: 5, World.number: 5, World.odd: 5, World.size: 5, World.maze: 3, World.grid: 3,
  World.turn: 5, World.count: 5, World.balance: 5, World.kolam: 5,
};
