class FeedStock {
  final int id;
  final String feedType;
  final double quantityKg;
  final double? cost;
  final DateTime purchaseDate;
  final String? notes;
  final bool consumed;

  FeedStock({
    required this.id,
    required this.feedType,
    required this.quantityKg,
    this.cost,
    required this.purchaseDate,
    this.notes,
    required this.consumed,
  });

  factory FeedStock.fromJson(Map<String, dynamic> json) {
    return FeedStock(
      id: json['id'] as int,
      feedType: json['feed_type'] as String,
      quantityKg: (json['quantity_kg'] as num).toDouble(),
      cost: json['cost'] != null ? (json['cost'] as num).toDouble() : null,
      purchaseDate: DateTime.parse(json['purchase_date'] as String),
      notes: json['notes'] as String?,
      consumed: json['consumed'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'feed_type': feedType,
      'quantity_kg': quantityKg,
      'cost': cost,
      'purchase_date': purchaseDate.toIso8601String(),
      'notes': notes,
      'consumed': consumed,
    };
  }
}
