import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/category_controller.dart';
import '../../controllers/product_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../data/models/product_model.dart';
import '../../data/models/sub_category_model.dart';
import '../../widgets/product_card.dart';
import 'dart:math';

import 'Product_details_screen.dart'; // 👈 Add this at the top of your file

class ProductScreen extends StatefulWidget {
  final String categoryId;
  final String subCategoryId;

  const ProductScreen({
    required this.categoryId,
    required this.subCategoryId,
  });

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final ProductController productController = Get.find<ProductController>();
  final SettingsController settingsController = Get.find<SettingsController>();
  final CategoryController categoryController = Get.find<CategoryController>();

  ProductModel? selectedProduct;

  @override
  Widget build(BuildContext context) {
    // 🔍 Get subcategory for title
    final subCategory = categoryController.getSubCategoryById(widget.subCategoryId);
    final title = settingsController.isEnglish()
        ? subCategory?.name ?? 'Products'
        : subCategory?.nameArabic ?? 'المنتجات';

    // 🔍 Filter products using IDs
// 0
// 0
    final filteredProducts = productController.products.where((product) {
      return product.approvedByAdmin == true &&
          product.categoryId.trim() == widget.categoryId.trim() &&
          product.superCategoryId.trim() == widget.subCategoryId.trim();
    }).toList();
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      extendBodyBehindAppBar: true,

      backgroundColor: Color(0xFFF8F8F8),
      appBar:  AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          title,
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
            top: screenHeight/2,
            right: screenWidth-100,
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
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: GridView.builder(
              physics: const BouncingScrollPhysics(), // ✅ Enable scrolling
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.7,
              ),
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                var product = filteredProducts[index];
                return ProductCard(
                  product: product,
                  isEnglish: settingsController.isEnglish(),
                  onTap: (selectedProduct) {
                    Get.to(() => ProductDetailPage(product: selectedProduct));
                  },

                  // onTap: (selectedProduct) {
                  //   Navigator.of(context).push(
                  //     PageRouteBuilder(
                  //       opaque: false, // 🔹 lets the navbar stay visible
                  //       barrierDismissible: false,
                  //       pageBuilder: (_, __, ___) => ProductDetailPage(product: selectedProduct),
                  //     ),
                  //   );
                  // },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
