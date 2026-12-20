import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../widgets/meal_grid_item.dart';
import 'meal_detail_screen.dart';

class CategoryMealsScreen extends StatefulWidget {
  final String categoryName;

  const CategoryMealsScreen({
    super.key,
    required this.categoryName,
  });

  @override
  State<CategoryMealsScreen> createState() => _CategoryMealsScreenState();
}

class _CategoryMealsScreenState extends State<CategoryMealsScreen> {
  final MealApiService _apiService = MealApiService();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<MealSummary> _allCategoryMeals = [];
  List<MealSummary> _displayedMeals = [];
  bool _isLoading = true;
  String? _errorMessage;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadCategoryMeals();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCategoryMeals() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final meals = await _apiService.fetchMealsByCategory(widget.categoryName);
      if (!mounted) return;
      setState(() {
        _allCategoryMeals = meals;
        _displayedMeals = meals;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Грешка при вчитување на јадењата.';
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();

    if (query.isEmpty) {
      _requestId++;
      setState(() {
        _displayedMeals = _allCategoryMeals;
        _isLoading = false;
        _errorMessage = null;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final currentRequest = ++_requestId;
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      try {
        final results = await _apiService.searchMealsInCategory(
          category: widget.categoryName,
          query: query,
        );
        if (!mounted || currentRequest != _requestId) return;
        setState(() {
          _displayedMeals = results;
          _isLoading = false;
        });
      } catch (e) {
        if (!mounted || currentRequest != _requestId) return;
        setState(() {
          _errorMessage = 'Грешка при пребарување.';
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Категорија: ${widget.categoryName}'),
        backgroundColor: Colors.deepOrange.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Пребарај јадења во ${widget.categoryName}...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.orange.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(child: _buildGridContent()),
        ],
      ),
    );
  }

  Widget _buildGridContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _loadCategoryMeals,
              child: const Text('Обиди се повторно'),
            ),
          ],
        ),
      );
    }

    if (_displayedMeals.isEmpty) {
      return const Center(
        child: Text(
          'Нема пронајдени јадења.',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 230,
        childAspectRatio: 0.82,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _displayedMeals.length,
      itemBuilder: (context, index) {
        final meal = _displayedMeals[index];
        return MealGridItem(
          meal: meal,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MealDetailScreen(mealId: meal.id),
              ),
            );
          },
        );
      },
    );
  }
}