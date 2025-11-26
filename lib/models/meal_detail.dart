class MealDetail {
  final String idMeal;
  final String strMeal;
  final String strCategory;
  final String strArea;
  final String strInstructions;
  final String strMealThumb;
  final String? strYoutube;
  final List<Map<String, String>> ingredients; // {ingredient: measure}

  MealDetail({
    required this.idMeal,
    required this.strMeal,
    required this.strCategory,
    required this.strArea,
    required this.strInstructions,
    required this.strMealThumb,
    required this.ingredients,
    this.strYoutube,
  });

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    // extract ingredients/measures (up to 20)
    List<Map<String, String>> ingr = [];
    for (int i = 1; i <= 20; i++) {
      final ingrKey = 'strIngredient$i';
      final measureKey = 'strMeasure$i';
      final ing = (json[ingrKey] ?? '').toString().trim();
      final measure = (json[measureKey] ?? '').toString().trim();
      if (ing.isNotEmpty) {
        if (measure.isNotEmpty) {
          ingr.add({ 'ingredient': ing, 'measure': measure });
        } else {
          ingr.add({ 'ingredient': ing, 'measure': '' });
        }
      }
    }

    return MealDetail(
      idMeal: json['idMeal'] ?? '',
      strMeal: json['strMeal'] ?? '',
      strCategory: json['strCategory'] ?? '',
      strArea: json['strArea'] ?? '',
      strInstructions: json['strInstructions'] ?? '',
      strMealThumb: json['strMealThumb'] ?? '',
      strYoutube: json['strYoutube'],
      ingredients: ingr,
    );
  }
}
