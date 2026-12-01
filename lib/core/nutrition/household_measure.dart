/// The way people actually count food in South Asian and Gulf kitchens — rotis,
/// katoris, plates, dates, glasses — offered as one-tap weights in the edit
/// sheet.
///
/// Nobody in Lahore knows their daal in grams, and the research behind the
/// desi trackers is that portion and home-cooking variation cost more accuracy
/// than missing dish names do. "It was two rotis, not one" is a correction
/// anyone can make; "it was 80 g" is not. Each measure is a weight, so it goes
/// through the sheet's existing rescale and nothing else changes.
///
/// The figures are this app's household averages, not a standard: a roti made
/// at home varies by half either way, and the sheet still takes any weight
/// typed into it. Where a source exists it is named.
class HouseholdMeasure {
  const HouseholdMeasure(this.label, this.grams);

  /// What the chip says: "2 roti", "1 katori".
  final String label;
  final double grams;

  @override
  bool operator ==(Object other) =>
      other is HouseholdMeasure && other.label == label && other.grams == grams;

  @override
  int get hashCode => Object.hash(label, grams);

  @override
  String toString() => '$label (${grams.round()} g)';

  /// Measures for a food called [name], or none when nothing fits — an
  /// unlisted food keeps the plain weight field, which is better than a
  /// wrong unit.
  static List<HouseholdMeasure> forFood(String name) {
    final words = name
        .toLowerCase()
        .split(RegExp(r'[^a-z]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    bool has(List<String> stems) =>
        words.any((w) => stems.any((stem) => w.startsWith(stem)));

    for (final unit in _units) {
      if (unit.except.isNotEmpty && has(unit.except)) continue;
      if (has(unit.stems)) {
        return [
          for (final n in unit.counts)
            HouseholdMeasure(
              '${_count(n)} ${n > 1 ? unit.plural ?? unit.name : unit.name}',
              unit.grams * n,
            ),
        ];
      }
    }
    return const [];
  }

  static String _count(double n) => n == 0.5 ? '½' : n.round().toString();
}

class _Unit {
  const _Unit(
    this.name,
    this.grams,
    this.stems, {
    this.counts = const [1, 2, 3],
    this.except = const [],
    this.plural,
  });

  final String name;

  /// "cups", "glasses". Null where the word does not change — "2 roti" is
  /// how it is said.
  final String? plural;
  final double grams;

  /// Word starts that select this unit — "roti" catches "rotis".
  final List<String> stems;
  final List<double> counts;

  /// Word starts that rule it out: "rice flour" is not a plate of rice.
  final List<String> except;
}

/// First match wins, so the specific comes before the general: a "chicken
/// biryani" is a plate of rice, not a katori of curry.
const _units = <_Unit>[
  // Flatbreads, by the piece. A home roti/chapati is about 40 g; USDA FDC's
  // naan is 90 g a piece; a paratha, with its fat, about 80.
  _Unit('paratha', 80, ['paratha', 'parontha', 'parotta'], counts: [1, 2]),
  _Unit('naan', 90, ['naan', 'nan', 'kulcha'], counts: [1, 2]),
  _Unit('puri', 25, ['puri', 'poori'], counts: [1, 2, 4]),
  _Unit('roti', 40, ['roti', 'chapati', 'chapatti', 'phulka', 'chapathi']),
  _Unit('khubz', 60, ['khubz', 'khubs', 'pita'], counts: [1, 2]),

  // Rice dishes, by the cup and the plate. A cup of cooked rice is about
  // 160 g (USDA FDC); a dinner-plate serving is about 300.
  _Unit(
    'cup',
    160,
    [
      'rice',
      'biryani',
      'biriyani',
      'pulao',
      'pilaf',
      'pilau',
      'mandi',
      'kabsa',
      'machboos',
      'majboos',
      'khichdi',
      'khichri',
      'zarda',
    ],
    counts: [0.5, 1, 2],
    except: ['flour', 'cake', 'cracker', 'noodle', 'paper'],
    plural: 'cups',
  ),

  // Dates, by the fruit — deglet- and ajwa-sized; a Medjool is about twice.
  _Unit(
    'date',
    10,
    ['date', 'khajoor', 'khajur', 'tamr'],
    counts: [1, 3, 5],
    plural: 'dates',
  ),

  // Drinks: a cup of chai is smaller than a glass of lassi.
  // "tea" is a word start, so "teaspoon" has to be ruled out by name.
  _Unit(
    'cup',
    150,
    ['chai', 'tea', 'karak', 'qahwa', 'kahwa', 'coffee'],
    except: ['teaspoon', 'teacake', 'cake'],
    plural: 'cups',
  ),
  _Unit(
    'glass',
    250,
    [
      'lassi',
      'juice',
      'milk',
      'doodh',
      'laban',
      'ayran',
      'sharbat',
      'rooh',
      'smoothie',
      'shake',
    ],
    counts: [1, 2],
    except: ['chocolate', 'powder', 'bread'],
    plural: 'glasses',
  ),

  // Wet dishes, by the katori — the small steel bowl, about 150 g of daal
  // or curry.
  _Unit(
    'katori',
    150,
    [
      'daal',
      'dal',
      'dhal',
      'curry',
      'karahi',
      'kadai',
      'korma',
      'qorma',
      'salan',
      'sabzi',
      'sabji',
      'nihari',
      'haleem',
      'raita',
      'kheer',
      'chana',
      'chole',
      'cholay',
      'rajma',
      'keema',
      'qeema',
      'saag',
      'palak',
      'bhindi',
      'aloo',
      'paya',
      'shorba',
      'harees',
      'saloona',
      'yogurt',
      'yoghurt',
      'dahi',
      'hummus',
      'foul',
    ],
    counts: [0.5, 1, 2],
  ),
];
