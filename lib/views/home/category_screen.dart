import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tibatradeapp/controllers/settings_controller.dart';
import '../../controllers/category_controller.dart';
import '../../widgets/category_card.dart';
import 'subCategory_screen.dart';
import 'dart:math'; // 👈 Add this at the top of your file

class CategoryScreen extends StatelessWidget {
  final CategoryController categoryController = Get.put(CategoryController());

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Color.fromARGB(255, 248, 248, 248),
      // appBar: AppBar(title: Text("Categories")),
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

          Column(
            children: [
              SizedBox(height: 100,),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white, // Background color of the search bar
                    borderRadius: BorderRadius.circular(10), // Rounded corners
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1), // Light shadow effect
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText:  categoryController.settingsController.selectedLanguage.value == 'en' ?'Search Category' : 'ابحث عن صنف',
                      hintStyle: TextStyle(color: Colors.grey[400]), // Light grey placeholder text
                      contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 20), // Padding inside
                      border: InputBorder.none, // Remove default border
                      filled: true,
                      fillColor: Colors.transparent, // Background color
                      suffixIcon: Container(
                        decoration: BoxDecoration(
                          color: Color(0xFFFFE0B2), // Light peach/orange color
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                            bottomLeft: Radius.circular(10),
                            topLeft: Radius.circular(10),
                          ),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.search, color: Colors.white, size: 35,), // White search icon
                          onPressed: () {
                            // Search logic here
                          },
                        ),
                      ),
                    ),
                    onChanged: categoryController.searchCategory,
                  ),
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (categoryController.filteredCategories.isEmpty) {
                    return Center(
                      child: Text(
                        categoryController.settingsController.selectedLanguage.value == 'en' ?'No categories available' : 'الصنف غير موجود',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: categoryController.filteredCategories.length,
                    itemBuilder: (context, index) {
                      final category = categoryController.filteredCategories[index];

                      // ✅ Check if category has valid data
                      if (category.name == null || category.name.isEmpty) {
                        return SizedBox(); // Return empty widget if data is missing
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 15.0),
                        child: CategoryCard(
                          key: ValueKey(category.name), // 👈 unique key for Flutter
                          category: category,
                          onTap: () {
                            String categoryId = category.id;
                            String categoryName = category.name ?? "Unknown";

                            categoryController.fetchSubCategories(category.id).then((_) {
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (context) => SubCategoryScreen(
                                  category_name: category.name ?? 'Unknown',
                                  category_id: category.id,
                                ),
                              ));
                            });
                          },
                        ),
                      );
                    },
                  );
                }),
              ),

            ],
          ),
          // ✅ Top-right circular image

        ],
      ),
    );
  }
}
