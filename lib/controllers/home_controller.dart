import 'package:get/get.dart';
import 'package:tibatradeapp/controllers/settings_controller.dart';
import '../data/models/product_model.dart';
import '../data/repositories/product_repository.dart';

class HomeController extends GetxController {
  final SettingsController settingsController = Get.find();
  final ProductRepository _productRepository = ProductRepository();

  var products = <ProductModel>[].obs; // Full product list
  var filteredProducts = <ProductModel>[].obs; // Search results
  var isLoading = false.obs; // Loading indicator
  var currentIndex = 0.obs; // Bottom nav index
  DateTime? _lastFetchedAt;

  /// 🔹 **Fetch Products from Firebase**
  Future<void> fetchProducts() async {
    bool isEnglish = settingsController.isEnglish();

    try {
      isLoading.value = true;

      final fetchedProducts = await _productRepository.fetchProducts(
        limit: 400,
      );
      products.assignAll(fetchedProducts);
      filteredProducts.assignAll(fetchedProducts); // ✅ Initial copy for search
      _lastFetchedAt = DateTime.now(); // ✅ Update timestamp
    } catch (e) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        isEnglish ? "Failed to fetch products" : "لم نستطع جلب المنتجات",
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔹 Check if products need re-fetching (older than 10 minutes)
  bool get isFetchStale {
    if (_lastFetchedAt == null) return true;
    return DateTime.now().difference(_lastFetchedAt!) > Duration(minutes: 10);
  }

  /// 🔹 **Search Products**
  Future<void> searchProducts(String query) async {
    final lowerQuery = query.trim().toLowerCase();

    if (query.isEmpty) {
      filteredProducts.assignAll(products);
      return;
    }

    if (isFetchStale) {
      await fetchProducts();
    }

    filteredProducts.assignAll(
      products
          .where((product) {
            final nameEn = product.name.toLowerCase();
            final nameAr = product.nameArabic.toLowerCase();
            return nameEn.contains(lowerQuery) || nameAr.contains(lowerQuery);
          })
          .take(50)
          .toList(),
    );
  }

  /// 🔹 **Change Bottom Navigation Tab**
  void changeTab(int index) {
    currentIndex.value = index;
  }

  @override
  void onInit() {
    fetchProducts();
    super.onInit();
  }
}
