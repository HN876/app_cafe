enum DrinkCategory {
  all('ALL', 'Tất cả'),
  coffee('coffee', 'Cà Phê'),
  tea('tea', 'Trà'),
  smoothies('smoothies - yaourt', 'Yaourt'),
  softDrink('soft drink', 'Nước ngọt'),
  juice('juice', 'Nước Ép'),
  tobacco('tobacco', 'Thuốc Lá');

  final String value;
  final String displayName;
  const DrinkCategory(this.value, this.displayName);

  static DrinkCategory fromString(String value) {
    return DrinkCategory.values.firstWhere(
      (category) => category.value == value,
      orElse: () => DrinkCategory.all,
    );
  }
}
