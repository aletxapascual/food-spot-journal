/// One visit to a food spot: when it was, how much was paid and if it is worth returning.
class Visit {
  final int? id;
  final int spotId;
  final String visitDate;
  final double price;
  final bool wouldReturn;

  const Visit({
    this.id,
    required this.spotId,
    required this.visitDate,
    required this.price,
    required this.wouldReturn,
  });

  /// Builds a Visit from a database row (SQLite stores booleans as 0 / 1).
  factory Visit.fromMap(Map<String, dynamic> map) {
    return Visit(
      id: map['id'] as int?,
      spotId: map['spot_id'] as int,
      visitDate: map['visit_date'] as String,
      price: (map['price'] as num).toDouble(),
      wouldReturn: (map['would_return'] as int) == 1,
    );
  }

  /// Converts this Visit into a database row.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'spot_id': spotId,
      'visit_date': visitDate,
      'price': price,
      'would_return': wouldReturn ? 1 : 0,
    };
  }

  /// Converts this Visit into the JSON body the web service expects.
  Map<String, dynamic> toJson() {
    return {'visit_date': visitDate, 'price': price, 'would_return': wouldReturn};
  }
}
