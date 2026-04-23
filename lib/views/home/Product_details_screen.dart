import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../controllers/storage_controller.dart';
import '../../data/models/product_model.dart';

class ProductDetailPage extends StatefulWidget {
  final ProductModel product;
  final void Function(ProductModel)? onProductChange;
  final VoidCallback? onBack;

  const ProductDetailPage({
    Key? key,
    required this.product,
    this.onProductChange,
    this.onBack,
  }) : super(key: key);

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late ProductModel product;
  final RxBool isAddedToCart = false.obs;

  final settingsController = Get.find<SettingsController>();

  @override
  void initState() {
    super.initState();
    product = widget.product;
  }

  void updateProduct(ProductModel newProduct) {
    if (widget.onProductChange != null) {
      widget.onProductChange!(newProduct);
    } else {
      setState(() {
        product = newProduct;
        isAddedToCart.value = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final storageController = Get.find<StorageController>();
    final homeController = Get.find<HomeController>();

    final similarProducts = homeController.products
        .where((p) => p.id != product.id && p.categoryName == product.categoryName)
        .take(10)
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 60, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      Center(
                        child: CachedNetworkImage(
                          imageUrl: product.imageUrl,
                          height: 220,
                          fit: BoxFit.contain,
                        ),
                      ),
                      if (product.offer > 0)
                        Positioned(
                          left: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red.shade100,
                              borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(12), bottomRight: Radius.circular(12)),
                            ),
                            child: Text("${product.offer.toInt()}%",
                                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Obx(() => IconButton(
                          icon: Icon(
                            storageController.isFavorite(product.id)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: storageController.isFavorite(product.id)
                                ? Colors.red
                                : Colors.grey,
                          ),
                          onPressed: () => storageController.toggleFavorite(product),
                        )),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Text(
                    settingsController.isEnglish() ? product.name : product.nameArabic,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),

                  Row(
                    children: [
                      if (product.offer > 0)
                        Text("EGP ${(product.primaryPrice * (1 - product.offer / 100)).toInt()}",
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black)),
                      if (product.offer > 0)
                        const SizedBox(width: 8),
                      if (product.offer > 0)
                        Text("EGP ${product.primaryPrice.toInt()}",
                            style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                                decoration: TextDecoration.lineThrough)),
                      if (product.offer == 0)
                        Text("EGP ${product.primaryPrice.toInt()}",
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black)),
                      const SizedBox(width: 4),
                      Text(settingsController.isEnglish() ? "(Inc. VAT)" : "شامل الضريبة",
                          style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),

                  const SizedBox(height: 20),
                  Text(settingsController.isEnglish() ? "Similar" : "منتجات مشابهة",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),

                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: similarProducts.length,
                      itemBuilder: (context, index) {
                        final p = similarProducts[index];
                        return GestureDetector(
                          onTap: () => updateProduct(p),
                          child: Container(
                            width: 140,
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Align(
                                  alignment: Alignment.topRight,
                                  child: Obx(() => IconButton(
                                    icon: Icon(
                                      storageController.isFavorite(p.id)
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: storageController.isFavorite(p.id)
                                          ? Colors.red
                                          : Colors.grey,
                                      size: 18,
                                    ),
                                    onPressed: () => storageController.toggleFavorite(p),
                                  )),
                                ),
                                CachedNetworkImage(
                                  imageUrl: p.imageUrl,
                                  height: 60,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  settingsController.isEnglish() ? p.name : p.nameArabic,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                const SizedBox(height: 4),
                                Obx(() {
                                  final qty = storageController.getCartQuantity(p.id);
                                  return Column(
                                    children: [
                                      Text("${p.primaryPrice.toInt()} EGP",
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold, fontSize: 13)),
                                      const SizedBox(height: 4),
                                      qty > 0
                                          ? Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          GestureDetector(
                                            onTap: () => storageController.removeFromCart(p.id),
                                            child: Container(
                                              width: 24,
                                              height: 24,
                                              decoration: const BoxDecoration(
                                                color: Colors.red,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                qty > 1 ? Icons.remove : Icons.close,
                                                size: 14,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 4),
                                            child: Text("$qty",
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold, fontSize: 13)),
                                          ),
                                          GestureDetector(
                                            onTap: () => storageController.addToCart(p),
                                            child: Container(
                                              width: 24,
                                              height: 24,
                                              decoration: const BoxDecoration(
                                                color: Colors.green,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(Icons.add,
                                                  size: 14, color: Colors.white),
                                            ),
                                          ),
                                        ],
                                      )
                                          : GestureDetector(
                                        onTap: () => storageController.addToCart(p),
                                        child: Container(
                                          width: 28,
                                          height: 28,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF0A5129),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.add,
                                              color: Colors.white, size: 18),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    onPressed: widget.onBack ?? () => Get.back(),
                  ),
                  Expanded(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3EF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              settingsController.isEnglish()
                                  ? product.name
                                  : product.nameArabic,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          const Icon(Icons.search, color: Colors.orange),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2))],
                ),
                child: Obx(() {
                  final quantity = storageController.getCartQuantity(product.id);

                  return quantity > 0
                      ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => storageController.removeFromCart(product.id),
                        child: Container(
                          width: 40,
                          height: 40,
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
                      const SizedBox(width: 12),
                      Text(
                        "$quantity",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () => storageController.addToCart(product),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  )
                      : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        storageController.addToCart(product);
                        isAddedToCart.value = true;
                      },
                      child: Text(
                        settingsController.isEnglish() ? "Add to Cart" : "أضف إلى السلة",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}