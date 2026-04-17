import 'dart:convert';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────
// 1. DATA MODEL
// ─────────────────────────────────────────

class Recipe {
  final String title;
  final String description;
  final List<String> ingredients;

  Recipe({
    required this.title,
    required this.description,
    required this.ingredients,
  });

  /// Factory constructor to create a Recipe from a JSON map.
  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      title: json['title'] as String,
      description: json['description'] as String,
      ingredients: List<String>.from(json['ingredients'] as List),
    );
  }
}

// ─────────────────────────────────────────
// 2. JSON PARSING HELPER
// ─────────────────────────────────────────

List<Recipe> parseRecipes(String jsonString) {
  final Map<String, dynamic> decoded = jsonDecode(jsonString);
  final List<dynamic> recipeList = decoded['recipes'] as List<dynamic>;
  return recipeList
      .map((item) => Recipe.fromJson(item as Map<String, dynamic>))
      .toList();
}

// ─────────────────────────────────────────
// 3. EMBEDDED JSON DATA
// ─────────────────────────────────────────

const String recipesJson = '''
{
  "recipes": [
    {
      "title": "Pasta Carbonara",
      "description": "Creamy pasta dish with bacon and cheese.",
      "ingredients": ["spaghetti", "bacon", "egg", "cheese"]
    },
    {
      "title": "Caprese Salad",
      "description": "Simple and refreshing salad with tomatoes, mozzarella, and basil.",
      "ingredients": ["tomatoes", "mozzarella", "basil"]
    },
    {
      "title": "Banana Smoothie",
      "description": "Healthy and creamy smoothie with bananas and milk.",
      "ingredients": ["bananas", "milk"]
    },
    {
      "title": "Chicken Stir-Fry",
      "description": "Quick and flavorful stir-fried chicken with vegetables.",
      "ingredients": ["chicken breast", "broccoli", "carrot", "soy sauce"]
    },
    {
      "title": "Grilled Salmon",
      "description": "Delicious grilled salmon with lemon and herbs.",
      "ingredients": ["salmon fillet", "lemon", "olive oil", "dill"]
    },
    {
      "title": "Vegetable Curry",
      "description": "Spicy and aromatic vegetable curry.",
      "ingredients": ["mixed vegetables", "coconut milk", "curry powder"]
    },
    {
      "title": "Berry Parfait",
      "description": "Layered dessert with fresh berries and yogurt.",
      "ingredients": ["berries", "yogurt", "granola"]
    }
  ]
}
''';

// ─────────────────────────────────────────
// 4. ENTRY POINT
// ─────────────────────────────────────────

void main() {
  runApp(const RecipeApp());
}

// ─────────────────────────────────────────
// 5. ROOT WIDGET
// ─────────────────────────────────────────

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const RecipeListScreen(),
    );
  }
}

// ─────────────────────────────────────────
// 6. RECIPE LIST SCREEN
// ─────────────────────────────────────────

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key});

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  late final List<Recipe> _recipes;

  @override
  void initState() {
    super.initState();
    // Parse JSON once when the widget is first inserted into the tree.
    _recipes = parseRecipes(recipesJson);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🍽️ Recipes'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _recipes.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final recipe = _recipes[index];
          return ListTile(
            // Leading icon with index badge
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              child: Text('${index + 1}'),
            ),

            // Primary text: recipe title
            title: Text(
              recipe.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),

            // Secondary text: short description
            subtitle: Text(
              recipe.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            // Trailing: ingredient count chip
            trailing: Chip(
              avatar: const Icon(Icons.eco, size: 16),
              label: Text('${recipe.ingredients.length} items'),
              visualDensity: VisualDensity.compact,
            ),

            // Tap → detail bottom sheet
            onTap: () => _showRecipeDetail(context, recipe),
          );
        },
      ),
    );
  }

  /// Shows a modal bottom sheet with the full recipe details.
  void _showRecipeDetail(BuildContext context, Recipe recipe) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              recipe.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),

            // Description
            Text(recipe.description,
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),

            // Ingredients header
            Text('Ingredients',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    )),
            const SizedBox(height: 8),

            // Ingredient chips
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: recipe.ingredients
                  .map((ing) => Chip(
                        label: Text(ing),
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primaryContainer,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
