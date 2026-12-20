import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<MealCategory>> fetchCategories() async {
    final uri = Uri.parse('$_baseUrl/categories.php');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување на категориите');
    }

    final Map<String, dynamic> data = json.decode(response.body);
    final List<dynamic> list = data['categories'] ?? [];
    return list
        .map((item) => MealCategory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MealSummary>> fetchMealsByCategory(String category) async {
    final uri = Uri.parse('$_baseUrl/filter.php').replace(
      queryParameters: {'c': category},
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување на јадењата');
    }

    final Map<String, dynamic> data = json.decode(response.body);
    final List<dynamic>? list = data['meals'];
    if (list == null) {
      return [];
    }

    return list
        .map((item) => MealSummary.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MealSummary>> searchMealsInCategory({
    required String category,
    required String query,
  }) async {
    final uri = Uri.parse('$_baseUrl/search.php').replace(
      queryParameters: {'s': query},
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Грешка при пребарување на јадењата');
    }

    final Map<String, dynamic> data = json.decode(response.body);
    final List<dynamic>? list = data['meals'];
    if (list == null) {
      return [];
    }

    final targetCategory = category.toLowerCase();
    return list
        .where((item) {
          final map = item as Map<String, dynamic>;
          final itemCategory = (map['strCategory'] ?? '').toString().toLowerCase();
          return itemCategory == targetCategory;
        })
        .map((item) => MealSummary.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<MealDetail> fetchMealDetail(String id) async {
    final uri = Uri.parse('$_baseUrl/lookup.php').replace(
      queryParameters: {'i': id},
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување на рецептот');
    }

    final Map<String, dynamic> data = json.decode(response.body);
    final List<dynamic>? list = data['meals'];
    if (list == null || list.isEmpty) {
      throw Exception('Рецептот не е пронајден');
    }

    return MealDetail.fromJson(list.first as Map<String, dynamic>);
  }

  Future<MealDetail> fetchRandomMeal() async {
    final uri = Uri.parse('$_baseUrl/random.php');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување на рандом рецепт');
    }

    final Map<String, dynamic> data = json.decode(response.body);
    final List<dynamic>? list = data['meals'];
    if (list == null || list.isEmpty) {
      throw Exception('Не е пронајден рандом рецепт');
    }

    return MealDetail.fromJson(list.first as Map<String, dynamic>);
  }
}