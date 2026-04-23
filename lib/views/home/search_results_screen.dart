import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../widgets/product_card.dart';
import '../../widgets/search_bar.dart';

class SearchResultsScreen extends StatefulWidget {
  final String initialQuery;
  const SearchResultsScreen({super.key, required this.initialQuery});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final homeController = Get.find<HomeController>();
  final settingsController = Get.find<SettingsController>();

  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);

    // Avoid triggering during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.searchProducts(widget.initialQuery);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEnglish = settingsController.isEnglish();

    return Scaffold(
      appBar: AppBar(
        title: SearchBarWidget(
          controller: _searchController,
          autofocus: true,
          onChanged: (value) {
            homeController.searchProducts(value.trim());
          },
        ),
      ),
      body: Obx(() {
        final results = homeController.filteredProducts;

        if (results.isEmpty) {
          return Center(child: Text(isEnglish ? 'No products found' : 'لا توجد منتجات'));
        }

        return Padding(
          padding: const EdgeInsets.all(10.0),
          child: GridView.builder(
            itemCount: results.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.7,
            ),
            itemBuilder: (context, index) {
              return ProductCard(product: results[index], isEnglish: isEnglish);
            },
          ),
        );
      }),
    );
  }
}
