class EggProduction {
  final int id;
  final DateTime date;
  final int eggsCount;

  EggProduction({
    required this.id,
    required this.date,
    required this.eggsCount,
  });

  factory EggProduction.fromJson(Map<String, dynamic> json) {
    return EggProduction(
      id: json['id'] as int,
      date: DateTime.parse(json['date'] as String),
      eggsCount: json['eggs_count'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'eggs_count': eggsCount,
    };
  }
}
