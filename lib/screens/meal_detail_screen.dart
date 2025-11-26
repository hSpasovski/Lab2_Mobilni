import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import '../models/meal_detail.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  MealDetailScreen({required this.mealId});

  @override
  _MealDetailScreenState createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final ApiService api = ApiService();
  MealDetail? _meal;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final detail = await api.fetchMealDetail(widget.mealId);
      setState(() => _meal = detail);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error loading meal: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _openYoutube(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Can't open URL")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(_meal?.strMeal ?? 'Рецепт'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _meal == null
              ? Center(child: Text('Не може да се преземе рецептот'))
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Meal Image
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: CachedNetworkImage(
                            imageUrl: _meal!.strMealThumb,
                            width: double.infinity,
                            height: 250,
                            fit: BoxFit.cover,
                            placeholder: (c, _) =>
                                Container(height: 250, child: Center(child: CircularProgressIndicator())),
                            errorWidget: (c, u, e) =>
                                Container(height: 250, child: Icon(Icons.error, size: 60)),
                          ),
                        ),
                      ),

                      // Meal Title
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                        child: Text(
                          _meal!.strMeal,
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepOrangeAccent),
                        ),
                      ),

                      // Category & Area
                      if (_meal!.strCategory.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            'Категорија: ${_meal!.strCategory} • Област: ${_meal!.strArea}',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),

                      SizedBox(height: 16),

                      // Ingredients Card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Состојки',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.deepOrangeAccent),
                                ),
                                SizedBox(height: 8),
                                ..._meal!.ingredients.map((ing) => Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                                      child: Text(
                                        '- ${ing['ingredient']}${ing['measure'] != null && ing['measure']!.isNotEmpty ? ' — ${ing['measure']}' : ''}',
                                        style: TextStyle(fontSize: 16),
                                      ),
                                    )),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 16),

                      // Instructions Card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Инструкции',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.deepOrangeAccent),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  _meal!.strInstructions,
                                  style: TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 24),
                    ],
                  ),
                ),

      // Floating YouTube Button
      floatingActionButton: (_meal != null &&
              _meal!.strYoutube != null &&
              _meal!.strYoutube!.isNotEmpty)
          ? FloatingActionButton.extended(
              onPressed: () => _openYoutube(_meal!.strYoutube!),
              label: Text('Watch on YouTube'),
              icon: Icon(Icons.play_circle_fill),
              backgroundColor: Colors.deepOrangeAccent,
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
