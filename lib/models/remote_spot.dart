/// A spot shared on the web service, as returned by GET /api/v1/spots.
class RemoteSpot {
  final int id;
  final String name;
  final String review;
  final double? latitude;
  final double? longitude;
  final String categoryName;
  final String createdAt;
  final List<RemoteVisit> visits;

  const RemoteSpot({
    required this.id,
    required this.name,
    required this.review,
    this.latitude,
    this.longitude,
    required this.categoryName,
    required this.createdAt,
    required this.visits,
  });

  /// Builds a RemoteSpot from the API JSON.
  factory RemoteSpot.fromJson(Map<String, dynamic> json) {
    return RemoteSpot(
      id: json['id'] as int,
      name: json['name'] as String,
      review: json['review'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      categoryName: json['category_name'] as String,
      createdAt: json['created_at'] as String,
      visits: (json['visits'] as List<dynamic>)
          .map((v) => RemoteVisit.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Average price of all visits, or null if there are none.
  double? get averagePrice {
    if (visits.isEmpty) return null;
    return visits.map((v) => v.price).reduce((a, b) => a + b) / visits.length;
  }
}

/// A visit inside a RemoteSpot.
class RemoteVisit {
  final String visitDate;
  final double price;
  final bool wouldReturn;

  const RemoteVisit({required this.visitDate, required this.price, required this.wouldReturn});

  /// Builds a RemoteVisit from the API JSON.
  factory RemoteVisit.fromJson(Map<String, dynamic> json) {
    return RemoteVisit(
      visitDate: json['visit_date'] as String,
      price: (json['price'] as num).toDouble(),
      wouldReturn: json['would_return'] as bool,
    );
  }
}
