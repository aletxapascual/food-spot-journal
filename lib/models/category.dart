/// Type of food a spot sells (tacos, seafood, desserts...).
class Category {
  final int id;
  final String name;

  const Category({required this.id, required this.name});

  /// Builds a Category from a database row.
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(id: map['id'] as int, name: map['name'] as String);
  }
}
