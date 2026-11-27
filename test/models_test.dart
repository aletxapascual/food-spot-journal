import 'package:flutter_test/flutter_test.dart';
import 'package:food_spot_journal/models/category.dart';
import 'package:food_spot_journal/models/food_spot.dart';
import 'package:food_spot_journal/models/remote_spot.dart';
import 'package:food_spot_journal/models/visit.dart';

void main() {
  group('FoodSpot', () {
    const spot = FoodSpot(
      id: 3,
      name: 'Tacos Don Pepe',
      review: 'Best pastor in town',
      imagePath: '/docs/spot_1.jpg',
      latitude: 20.9674,
      longitude: -89.5926,
      createdAt: '2026-11-27T10:00:00.000',
      categoryId: 1,
      categoryName: 'Tacos',
    );

    test('toMap and fromMap keep every SQLite column', () {
      final copy = FoodSpot.fromMap({...spot.toMap(), 'category_name': 'Tacos'});
      expect(copy.name, spot.name);
      expect(copy.imagePath, spot.imagePath);
      expect(copy.latitude, spot.latitude);
      expect(copy.categoryId, 1);
      expect(copy.categoryName, 'Tacos');
      expect(copy.remoteId, isNull);
    });

    test('toJson sends the category by name and never the photo', () {
      final json = spot.toJson();
      expect(json['category_name'], 'Tacos');
      expect(json.containsKey('image_path'), isFalse);
      expect(json.containsKey('id'), isFalse);
    });

    test('withRemoteId marks the spot as shared', () {
      expect(spot.withRemoteId(42).remoteId, 42);
      expect(spot.withRemoteId(42).name, spot.name);
    });
  });

  group('Visit', () {
    test('SQLite stores the boolean as 1 or 0', () {
      const visit = Visit(spotId: 3, visitDate: '2026-11-26', price: 85.5, wouldReturn: true);
      expect(visit.toMap()['would_return'], 1);
      expect(Visit.fromMap({...visit.toMap(), 'id': 1, 'would_return': 0}).wouldReturn, isFalse);
    });

    test('toJson matches the web service DTO', () {
      const visit = Visit(spotId: 3, visitDate: '2026-11-26', price: 85.5, wouldReturn: false);
      expect(visit.toJson(), {'visit_date': '2026-11-26', 'price': 85.5, 'would_return': false});
    });
  });

  test('Category.fromMap reads a database row', () {
    final category = Category.fromMap({'id': 7, 'name': 'Tamales'});
    expect(category.id, 7);
    expect(category.name, 'Tamales');
  });

  test('RemoteSpot.fromJson reads the API answer and averages the prices', () {
    final spot = RemoteSpot.fromJson({
      'id': 1,
      'name': 'Sushi Central',
      'review': 'Great',
      'latitude': 19.4326,
      'longitude': -99.1332,
      'category_name': 'Seafood',
      'created_at': '2026-11-27T19:42:30',
      'visits': [
        {'id': 1, 'visit_date': '2026-11-24', 'price': 200, 'would_return': true},
        {'id': 2, 'visit_date': '2026-11-25', 'price': 100.0, 'would_return': false},
      ],
    });
    expect(spot.categoryName, 'Seafood');
    expect(spot.visits.length, 2);
    expect(spot.averagePrice, 150);
    expect(spot.visits.last.wouldReturn, isFalse);
  });
}
