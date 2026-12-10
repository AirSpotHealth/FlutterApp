class ZonePercentages {
  final int greenPercentage;
  final int yellowPercentage;
  final int redPercentage;
  final String dominantZone;
  final int totalDataPoints;

  const ZonePercentages({
    required this.greenPercentage,
    required this.yellowPercentage,
    required this.redPercentage,
    required this.dominantZone,
    required this.totalDataPoints,
  });

  factory ZonePercentages.empty() {
    return const ZonePercentages(
      greenPercentage: 0,
      yellowPercentage: 0,
      redPercentage: 0,
      dominantZone: 'none',
      totalDataPoints: 0,
    );
  }

  bool get hasData => totalDataPoints > 0;

  int get dominantZonePercentage => switch (dominantZone) {
        'green' => greenPercentage,
        'yellow' => yellowPercentage,
        'red' => redPercentage,
        _ => 0,
      };
}

class ZoneCounts {
  int green = 0;
  int yellow = 0;
  int red = 0;

  void add(int value, {required int firstAmber, required int firstRed}) {
    if (value < firstAmber) {
      green++;
    } else if (value < firstRed) {
      yellow++;
    } else {
      red++;
    }
  }

  void merge(ZoneCounts other) {
    green += other.green;
    yellow += other.yellow;
    red += other.red;
  }

  ZonePercentages summary() {
    final count = green + yellow + red;
    if (count == 0) return ZonePercentages.empty();
    return ZonePercentages(
      greenPercentage: (100 * green / count).round(),
      yellowPercentage: (100 * yellow / count).round(),
      redPercentage: (100 * red / count).round(),
      dominantZone: dominantZone,
      totalDataPoints: count,
    );
  }

  String get dominantZone {
    if (green >= yellow && green >= red) return 'green';
    if (yellow >= red) return 'yellow';
    return 'red';
  }
}
