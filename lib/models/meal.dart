class MealSummary {
  final String id;
  final String name;
  final String thumbnail;

  const MealSummary({
    required this.id,
    required this.name,
    required this.thumbnail,
  });

  factory MealSummary.fromJson(Map<String, dynamic> json) {
    return MealSummary(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? '').toString(),
      thumbnail: (json['strMealThumb'] ?? '').toString(),
    );
  }
}

class IngredientItem {
  final String name;
  final String measure;

  const IngredientItem({
    required this.name,
    required this.measure,
  });
}

class MealDetail {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final String youtubeUrl;
  final List<IngredientItem> ingredients;

  const MealDetail({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.youtubeUrl,
    required this.ingredients,
  });

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    final List<IngredientItem> parsedIngredients = [];

    for (int i = 1; i <= 20; i++) {
      final rawIngredient = (json['strIngredient$i'] ?? '').toString().trim();
      final rawMeasure = (json['strMeasure$i'] ?? '').toString().trim();

      if (rawIngredient.isNotEmpty) {
        parsedIngredients.add(
          IngredientItem(
            name: rawIngredient,
            measure: rawMeasure,
          ),
        );
      }
    }

    return MealDetail(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? '').toString(),
      category: (json['strCategory'] ?? '').toString(),
      area: (json['strArea'] ?? '').toString(),
      instructions: (json['strInstructions'] ?? '').toString(),
      thumbnail: (json['strMealThumb'] ?? '').toString(),
      youtubeUrl: (json['strYoutube'] ?? '').toString().trim(),
      ingredients: parsedIngredients,
    );
  }
}