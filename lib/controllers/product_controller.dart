import 'package:get/get.dart';
import 'package:tibatradeapp/controllers/settings_controller.dart';
import '../data/repositories/product_repository.dart';
import '../data/models/product_model.dart';

class ProductController extends GetxController {
  final ProductRepository _productRepo = ProductRepository();

  var products = <ProductModel>[].obs; // Observable list of products
  var filteredProducts = <ProductModel>[].obs; // Search results
  var isLoading = false.obs; // Loading indicator
  var hasMore = true.obs;
  int limit = 20;
  int lastFetchedIndex = 0;

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  // void fetchProducts() async {
  //   if (!hasMore.value) return;
  //   isLoading.value = true;
  //   var newProducts = await _productRepo.fetchProducts(lastFetchedIndex, limit);
  //   if (newProducts.isNotEmpty) {
  //     products.addAll(newProducts);
  //     lastFetchedIndex += newProducts.length;
  //   } else {
  //     hasMore.value = false;
  //   }
  //   isLoading.value = false;
  // }

  /// 🔹 **Fetch Products from backend API**
  Future<void> fetchProducts() async {
    final SettingsController settingsController =
        Get.find<SettingsController>();

    bool isEnglish = settingsController.isEnglish();

    try {
      isLoading.value = true;

      final fetchedProducts = await _productRepo.fetchProducts(limit: 400);
      products.assignAll(fetchedProducts);
      filteredProducts.assignAll(fetchedProducts);
    } catch (e) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        isEnglish ? "Failed to fetch products" : "لم نستطع جلب المنتجات",
      );
    } finally {
      isLoading.value = false;
    }
  }

  void searchProducts(String query) {
    if (query.isEmpty) {
      filteredProducts.assignAll(products);
    } else {
      filteredProducts.assignAll(
        products
            .where(
              (category) =>
                  category.name.toLowerCase().contains(query.toLowerCase()),
            )
            .toList(),
      );
    }
  }
}
