import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal.dart';
import '../services/meal_api_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String? mealId;
  final bool isRandom;

  const MealDetailScreen({
    super.key,
    this.mealId,
    this.isRandom = false,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApiService _apiService = MealApiService();
  MealDetail? _meal;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  Future<void> _loadMeal() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final MealDetail result = widget.isRandom
          ? await _apiService.fetchRandomMeal()
          : await _apiService.fetchMealDetail(widget.mealId ?? '');

      if (!mounted) return;
      setState(() {
        _meal = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Не може да се вчита рецептот. Обидете се повторно.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openYoutube(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isRandom ? 'Рецепт на денот' : 'Детален рецепт',
        ),
        backgroundColor: Colors.deepOrange.shade700,
        foregroundColor: Colors.white,
        actions: [
          if (widget.isRandom)
            IconButton(
              tooltip: 'Нов рецепт на денот',
              onPressed: _isLoading ? null : _loadMeal,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null || _meal == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage ?? 'Рецептот не е достапен'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadMeal,
              child: const Text('Обиди се повторно'),
            ),
          ],
        ),
      );
    }

    final meal = _meal!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Image.network(
                    meal.thumbnail,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.orange.shade50,
                        child: Icon(
                          Icons.restaurant,
                          size: 64,
                          color: Colors.deepOrange.shade400,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                meal.name,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange.shade900,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (meal.category.isNotEmpty)
                    Chip(
                      avatar: Icon(
                        Icons.category,
                        size: 18,
                        color: Colors.deepOrange.shade800,
                      ),
                      label: Text(meal.category),
                      backgroundColor: Colors.orange.shade50,
                    ),
                  if (meal.area.isNotEmpty)
                    Chip(
                      avatar: Icon(
                        Icons.public,
                        size: 18,
                        color: Colors.deepOrange.shade800,
                      ),
                      label: Text(meal.area),
                      backgroundColor: Colors.orange.shade50,
                    ),
                ],
              ),
              if (meal.youtubeUrl.isNotEmpty) ...[
                const SizedBox(height: 16),
                Card(
                  color: Colors.red.shade50,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.red.shade200),
                  ),
                  child: ListTile(
                    onTap: () => _openYoutube(meal.youtubeUrl),
                    leading: Icon(
                      Icons.play_circle_fill,
                      color: Colors.red.shade700,
                      size: 34,
                    ),
                    title: Text(
                      'Погледни видео рецепт на YouTube',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade800,
                      ),
                    ),
                    subtitle: Text(
                      meal.youtubeUrl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Icon(
                      Icons.open_in_new,
                      color: Colors.red.shade700,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Состојки (${meal.ingredients.length})',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange.shade800,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Column(
                    children: meal.ingredients.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 18,
                              color: Colors.deepOrange.shade600,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              item.measure,
                              style: TextStyle(
                                fontSize: 14.5,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Инструкции за подготовка',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange.shade800,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    meal.instructions,
                    style: const TextStyle(
                      fontSize: 15.5,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}