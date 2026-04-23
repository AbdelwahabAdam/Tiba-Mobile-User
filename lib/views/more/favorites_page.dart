import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tibatradeapp/controllers/settings_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/storage_controller.dart';
import '../../data/models/product_model.dart';
import '../../widgets/product_card.dart';

class FavoritesPage extends StatelessWidget {
  final StorageController storageController = Get.find();
  final SettingsController settingsController = Get.put(SettingsController());

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // 🎨 Background Decorations (same as orders page)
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
                  'assets/images/side_image_1.png',
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // 📦 Foreground Content
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🧭 Top Row with Back button and Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    children: [
                      BackButton(color: Colors.black),
                      SizedBox(width: 10),
                      Text(
                        "Favorites",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Expanded to take remaining space
                Expanded(
                  child: Obx(() {
                    final favoriteProductIds = storageController.favorites;
                    if (favoriteProductIds.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset("assets/images/address_illustration.png", height: 200),
                            SizedBox(height: 20),
                            Text(
                              "No Favorites Yet",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    List<ProductModel> favoriteProducts = getFavoriteProducts(favoriteProductIds);

                    return GridView.builder(
                      padding: const EdgeInsets.all(10),
                      itemCount: favoriteProducts.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.7,
                      ),
                      itemBuilder: (context, index) {
                        return ProductCard(
                          product: favoriteProducts[index],
                          isEnglish: settingsController.isEnglish(),
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<ProductModel> getFavoriteProducts(List<String> favoriteIds) {
    final HomeController homeController = Get.find();
    return homeController.products
        .where((product) => favoriteIds.contains(product.id))
        .toList();
  }
}