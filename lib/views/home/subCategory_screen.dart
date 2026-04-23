import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tibatradeapp/views/home/product_screen.dart';

import '../../controllers/category_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../controllers/storage_controller.dart';
import '../../data/models/sub_category_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:math'; // 👈 Add this at the top of your file

class SubCategoryScreen extends StatelessWidget {
  final String category_name;
  final String category_id;

  SubCategoryScreen({required this.category_name, required this.category_id});

  final CategoryController categoryController = Get.find<CategoryController>();

  @override
  Widget build(BuildContext context) {
    final SettingsController settingsController =
        Get.find<SettingsController>();
    bool isArabic = settingsController.selectedLanguage.value == 'ar';
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    categoryController.fetchSubCategories(category_id);

    return PopScope(
      canPop: false, // Prevent system pop; we control it manually
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.of(context).pop(); // Your custom back logic
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: const Color.fromARGB(
          255,
          248,
          248,
          248,
        ), // Same as CategoryScreen
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            category_name,
            style: const TextStyle(
              color: Colors.black, // Or white, depending on the background
            ),
          ),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            Positioned(
              top: -50,
              right: -80,
              child: Transform.rotate(
                angle: 0 * (pi / 180),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/side_image_2.png',
                    width: 550,
                    height: 500,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 20,
              right: 0,
              child: Transform.rotate(
                angle: 0 * (pi / 180),
                child: ClipOval(
                  child: Image.asset(
                    // color: Colors.red,
                    'assets/images/side_image_3.png',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            Positioned(
              top: screenHeight / 2,
              right: screenWidth - 100,
              child: Transform.rotate(
                angle: 0 * (pi / 180),
                child: ClipOval(
                  child: Image.asset(
                    // color: Colors.red,
                    'assets/images/side_image_1.png',
                    width: 200,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            Column(
              children: [
                const SizedBox(height: kToolbarHeight + 60),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: isArabic
                            ? "ابحث عن فئة فرعية"
                            : 'Search Subcategories',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 20,
                        ),
                        border: InputBorder.none,
                        suffixIcon: Container(
                          decoration: BoxDecoration(
                            color: Colors.orange.shade200,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.search,
                              color: Colors.white,
                              size: 30,
                            ),
                            onPressed: () {},
                          ),
                        ),
                      ),
                      onChanged: categoryController.searchSubCategory,
                    ),
                  ),
                ),
                Expanded(
                  child: Obx(
                    () => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.builder(
                        itemCount:
                            categoryController.filteredSubCategories.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 15,
                              mainAxisSpacing: 20,
                              childAspectRatio: 0.75,
                            ),
                        itemBuilder: (context, index) {
                          final subCategory =
                              categoryController.filteredSubCategories[index];
                          return SubCategoryGridTile(
                            subCategory: subCategory,
                            onTap: () {
                              // 0
                              // 0
                              // 0
                              // 0
                              // 0
                              // 0
                              // before navigating to ProductScreen
                              if (!Get.isRegistered<StorageController>()) {
                                Get.put(StorageController());
                              }
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ProductScreen(
                                    categoryId: category_id,
                                    subCategoryId: subCategory.id,
                                  ),
                                ),
                              );
                            },
                            isArabic: isArabic,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SubCategoryGridTile extends StatelessWidget {
  final SubCategoryModel subCategory;
  final VoidCallback onTap;
  final bool isArabic;

  const SubCategoryGridTile({
    required this.subCategory,
    required this.onTap,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    final String name = isArabic ? subCategory.nameArabic : subCategory.name;
    // 0
    // 0
    // 0
    // 0
    // 0
    Widget image =
        (subCategory.imageUrl != null && subCategory.imageUrl!.isNotEmpty)
        ? CachedNetworkImage(
            imageUrl: subCategory.imageUrl!,
            height: 110,
            fit: BoxFit.contain,
            errorWidget: (context, error, stackTrace) =>
                Icon(Icons.broken_image, size: 60),
          )
        : Icon(Icons.image_not_supported, size: 60);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 60,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              // color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: image),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}
