class Category {
  final String id;
  final String name;

  const Category({
    required this.id,
    required this.name,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => name;
}

class Categories {
  // Predefined categories in exact order
  static const PIECZYWO = Category(id: 'pieczywo', name: 'PIECZYWO');
  static const OWOCE = Category(id: 'owoce', name: 'OWOCE');
  static const WARZYWA = Category(id: 'warzywa', name: 'WARZYWA');
  static const PUSZKI_SLOIKI = Category(id: 'puszki_sloiki', name: 'PUSZKI / SLOIKI');
  static const PRZYPRAWY = Category(id: 'przyprawy', name: 'PRZYPRAWY');
  static const OLEJ_OLIWA = Category(id: 'olej_oliwa', name: 'OLEJ / OLIWA');
  static const DANIA_GOTOWE = Category(id: 'dania_gotowe', name: 'DANIA GOTOWE');
  static const SLODYCZE = Category(id: 'slodycze', name: 'SLODYCZE');
  static const SERY_WEDLINY = Category(id: 'sery_wedliny', name: 'SERY / WEDLINY');
  static const NABIAL = Category(id: 'nabial', name: 'NABIAL');
  static const MIESO_RYBY = Category(id: 'mieso_ryby', name: 'MIESO / RYBY');
  static const MAKARONY_KASZE_RYZE = Category(id: 'makarony_kasze_ryze', name: 'MAKARONY / KASZE / RYZE');
  static const MROZONKI = Category(id: 'mrozonki', name: 'MROZONKI');
  static const ORZECHY_SUSZONE_OWOCE = Category(id: 'orzechy_suszone_owoce', name: 'ORZECHY / SUSZONE OWOCE');
  static const SLONE = Category(id: 'slone', name: 'SLONE');
  static const ALKOHOLE = Category(id: 'alkohole', name: 'ALKOHOLE');
  static const NAPOJE = Category(id: 'napoje', name: 'NAPOJE');
  static const CHEMIA = Category(id: 'chemia', name: 'CHEMIA');
  static const INNE = Category(id: 'inne', name: 'INNE');

  // List of all categories in the exact order specified
  static const List<Category> all = [
    PIECZYWO,
    OWOCE,
    WARZYWA,
    PUSZKI_SLOIKI,
    PRZYPRAWY,
    OLEJ_OLIWA,
    DANIA_GOTOWE,
    SLODYCZE,
    SERY_WEDLINY,
    NABIAL,
    MIESO_RYBY,
    MAKARONY_KASZE_RYZE,
    MROZONKI,
    ORZECHY_SUSZONE_OWOCE,
    SLONE,
    ALKOHOLE,
    NAPOJE,
    CHEMIA,
    INNE,
  ];

  // Get category by ID
  static Category? getById(String id) {
    try {
      return all.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  // Check if category is predefined (cannot be deleted)
  static bool isPredefined(String categoryId) {
    return all.any((category) => category.id == categoryId);
  }
}
