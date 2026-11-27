/// A saved food spot: dish photo, voice-dictated review and GPS location.
class FoodSpot {
  final int? id;
  final String name;
  final String review;
  final String? imagePath;
  final double? latitude;
  final double? longitude;
  final String createdAt;
  final int? categoryId;
  final String? categoryName;
  final int? remoteId;

  const FoodSpot({
    this.id,
    required this.name,
    required this.review,
    this.imagePath,
    this.latitude,
    this.longitude,
    required this.createdAt,
    this.categoryId,
    this.categoryName,
    this.remoteId,
  });

  /// Builds a FoodSpot from a database row. category_name comes from a JOIN.
  factory FoodSpot.fromMap(Map<String, dynamic> map) {
    return FoodSpot(
      id: map['id'] as int?,
      name: map['name'] as String,
      review: map['review'] as String,
      imagePath: map['image_path'] as String?,
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      createdAt: map['created_at'] as String,
      categoryId: map['category_id'] as int?,
      categoryName: map['category_name'] as String?,
      remoteId: map['remote_id'] as int?,
    );
  }

  /// Converts this FoodSpot into a database row.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'review': review,
      'image_path': imagePath,
      'latitude': latitude,
      'longitude': longitude,
      'created_at': createdAt,
      'category_id': categoryId,
      'remote_id': remoteId,
    };
  }

  /// Returns a copy of this spot marked as uploaded with the server id.
  FoodSpot withRemoteId(int newRemoteId) {
    return FoodSpot(
      id: id, name: name, review: review, imagePath: imagePath,
      latitude: latitude, longitude: longitude, createdAt: createdAt,
      categoryId: categoryId, categoryName: categoryName, remoteId: newRemoteId,
    );
  }

  /// Converts this FoodSpot into the JSON body the web service expects.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'review': review,
      'latitude': latitude,
      'longitude': longitude,
      'category_name': categoryName,
      'created_at': createdAt,
    };
  }
}
