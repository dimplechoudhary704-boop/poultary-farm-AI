class ChickenBatch {
  final String batchId;
  final String breed;
  final int quantity;
  final int age;
  final double weight;
  final String healthStatus;
  final DateTime arrivalDate;

  ChickenBatch({
    required this.batchId,
    required this.breed,
    required this.quantity,
    required this.age,
    required this.weight,
    required this.healthStatus,
    required this.arrivalDate,
  });

  factory ChickenBatch.fromJson(Map<String, dynamic> json) {
    return ChickenBatch(
      batchId: json['batch_id'] as String,
      breed: json['breed'] as String,
      quantity: json['quantity'] as int,
      age: json['age'] as int,
      weight: (json['weight'] as num).toDouble(),
      healthStatus: json['health_status'] as String,
      arrivalDate: DateTime.parse(json['arrival_date'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'batch_id': batchId,
      'breed': breed,
      'quantity': quantity,
      'age': age,
      'weight': weight,
      'health_status': healthStatus,
      'arrival_date': arrivalDate.toIso8601String(),
    };
  }
}
