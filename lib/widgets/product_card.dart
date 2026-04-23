import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/storage_controller.dart';
import '../data/models/product_model.dart';
import 'package:tibatradeapp/widgets/app_network_image.dart';

import '../views/home/Product_details_screen.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final bool isEnglish;
  final StorageController storageController = Get.find();
  final void Function(ProductModel)? onTap; // 👈 new optional callback

  ProductCard({
    super.key,
    required this.product,
    required this.isEnglish,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onTap != null) {
          onTap?.call(product);
        }
      },
      child: SizedBox(
        width: 160,
        height: 270, // Slightly increased height for long text
        child: Card(
          elevation: 1,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Obx(
                    () => IconButton(
                      icon: Icon(
                        storageController.isFavorite(product.id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: storageController.isFavorite(product.id)
                            ? Colors.red
                            : Colors.grey,
                      ),
                      onPressed: () {
                        storageController.toggleFavorite(product);
                      },
                    ),
                  ),
                ),

                // Product Image
                SizedBox(
                  width: 100,
                  height: 100,
                  child: AppNetworkImage(
                    imageUrl: product.imageUrl,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    memCacheWidth: 200,
                    memCacheHeight: 200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                const SizedBox(height: 5),

                // Add to Cart and Price Row
                Obx(() {
                  int quantity = storageController.getCartQuantity(product.id);

                  Widget addToCartWidget;
                  if (quantity > 0) {
                    addToCartWidget = Row(
                      children: [
                        GestureDetector(
                          onTap: () =>
                              storageController.removeFromCart(product.id),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              quantity > 1 ? Icons.remove : Icons.close,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6.0),
                          child: Text(
                            "$quantity",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => storageController.addToCart(product),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    );
                  } else {
                    addToCartWidget = GestureDetector(
                      onTap: () => storageController.addToCart(product),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0A5129),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    );
                  }

                  Widget priceWidget = Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "${product.primaryPrice.toInt()}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF212121),
                        ),
                      ),
                      const Text(
                        "EGP",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFAAAAAA),
                        ),
                      ),
                    ],
                  );

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: isEnglish
                        ? [priceWidget, addToCartWidget]
                        : [addToCartWidget, priceWidget],
                  );
                }),

                const SizedBox(height: 5),

                // Product Name (expand to fill remaining space)
                Expanded(
                  child: Text(
                    isEnglish ? product.name : product.nameArabic,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Zain',
                      fontSize: 12,
                      color: Color(0xFF8D8D8D),
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 3, // Allow up to 3 lines for longer names
                    overflow: TextOverflow.fade,
                    softWrap: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
