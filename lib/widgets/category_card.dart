import 'package:flutter/material.dart';
import 'package:tibatradeapp/controllers/settings_controller.dart';
import '../data/models/category_model.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CategoryCard extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;

  const CategoryCard({Key? key, required this.category, required this.onTap}) : super(key: key); // <-- Add key


  Widget getImageWidget(String? imageUrl) {
    final sanitizedUrl = imageUrl?.trim() ?? "";
    bool isValidUrl = Uri.tryParse(sanitizedUrl)?.hasScheme ?? false;

    if (sanitizedUrl.isEmpty || sanitizedUrl.toLowerCase() == "none" || !isValidUrl) {
      return Image.asset(
        "assets/images/default_image.png",
        height: 80,
        width: 80,
        fit: BoxFit.cover,
      );
    } else {
      return CachedNetworkImage(
        imageUrl: sanitizedUrl,
        height: 80,
        width: 80,
        fit: BoxFit.cover,
        memCacheHeight: 160, // Optional: Reduce memory usage
        memCacheWidth: 160,
        placeholderFadeInDuration: Duration(milliseconds: 300), // Smooth fade
        fadeInDuration: Duration(milliseconds: 300),
        placeholder: (context, url) => const Center(child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        )),
        errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 80),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final SettingsController settingsController = Get.find<SettingsController>(); // Get language setting
    bool isArabic = settingsController.selectedLanguage.value == 'ar';

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none, // Allow the image to overflow
        children: [
          // Background Card
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: Color.fromARGB(255, 252, 241, 230),
              borderRadius: BorderRadius.circular(20), // Rounded corners
              border: Border.all(
                color: Color.fromARGB(255, 254, 228, 204),
                width: 2.0, // Border width
              ),
            ),
            child: Center(
              child: Text(
                isArabic ? category.nameArabic : category.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A5129), // Dark green color
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ),

          // Positioned Image (floating effect)
          Positioned(
            top: -20, // Move image up
            right: 10, // Position on the right
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: SizedBox(
                width: 80, // Set fixed width
                height: 80, //
                child: getImageWidget(category.imageUrl),

                // Image.network(
                //   category.imageUrl,
                //   width: 80, // Adjusted size
                //   height: 80, // Adjusted size
                //   fit: BoxFit.contain,
                //   errorBuilder: (context, error, stackTrace) {
                //     return Image.asset(
                //       "assets/images/default_image.png",
                //       width: 80,
                //       height: 80,
                //       fit: BoxFit.contain,
                //     );
                //   },
                // ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
