import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibatradeapp/controllers/settings_controller.dart';
import '../data/models/product_model.dart';
import '../data/repositories/order_repository.dart';
import 'address_controller.dart';

import 'home_controller.dart';

class StorageController extends GetxController {
  final OrderRepository _orderRepository = OrderRepository();

  RxList<String> favorites = <String>[].obs;
  RxList<ProductModel> cart = <ProductModel>[].obs;
  RxDouble totalPrice = 0.0.obs;

  @override
  void onInit() {
    loadFavorites();
    loadCart();
    super.onInit();
  }

  Future<List<ProductModel>> getTopPicks(HomeController homeController) async {
    final settingsController = Get.find<SettingsController>();
    final userId = settingsController.currentUserId.value;

    if (userId != null) {
      final orders = await _orderRepository.fetchOrdersByUser(
        userId: userId,
        limit: 100,
      );

      final productIdSet = <String>{};

      for (final order in orders) {
        final items = order['items'];
        if (items is! List) continue;
        for (final item in items) {
          if (item is! Map<String, dynamic>) continue;
          final pid = item['product_id']?.toString();
          if (pid != null && pid.isNotEmpty) {
            productIdSet.add(pid);
          }
          if (productIdSet.length >= 10) break;
        }
        if (productIdSet.length >= 10) break;
      }

      final matched = homeController.products
          .where((p) => productIdSet.contains(p.id))
          .take(10)
          .toList();

      if (matched.isNotEmpty) {
        return matched;
      }
    }

    // fallback: random 10 products
    if (homeController.products.isEmpty) {
      // Wait until products load (max 2 seconds)
      int retries = 20;
      while (homeController.products.isEmpty && retries-- > 0) {
        await Future.delayed(Duration(milliseconds: 100));
      }
    }

    final shuffled = [...homeController.products]..shuffle();
    return shuffled.take(10).toList();
  }

  Future<void> checkout() async {
    final SettingsController settingsController =
        Get.find<SettingsController>();
    final AddressController addressController = Get.find<AddressController>();

    bool isEnglish = settingsController.isEnglish();
    final userId = settingsController.currentUserId.value;

    if (cart.isEmpty) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        isEnglish ? "Your cart is empty." : "عربة التسوق فارغة.",
      );
      return;
    }

    if (addressController.addresses.isEmpty) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        isEnglish
            ? "Please add a delivery address."
            : "يرجى إضافة عنوان توصيل.",
      );
      return;
    }

    if (userId == null) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        isEnglish ? "Please login first." : "يرجى تسجيل الدخول أولاً.",
      );
      return;
    }

    // Select the first address (or allow user to choose)
    final selectedAddress =
        addressController.selectedAddress.value ??
        addressController.addresses.first;
    final addressId = int.tryParse((selectedAddress['id'] ?? '').toString());
    if (addressId == null) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        isEnglish
            ? "Please select a valid delivery address."
            : "يرجى اختيار عنوان توصيل صالح.",
      );
      return;
    }

    final items = cart
        .map((item) {
          final productId = int.tryParse(item.id);
          if (productId == null) return null;
          return {
            'product_id': productId,
            'qty': item.quantity,
            'price': item.primaryPrice,
          };
        })
        .whereType<Map<String, dynamic>>()
        .toList();

    if (items.isEmpty) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        isEnglish
            ? "Cart contains invalid items."
            : "عربة التسوق تحتوي على عناصر غير صالحة.",
      );
      return;
    }

    try {
      await _orderRepository.createOrder(
        userId: userId,
        addressId: addressId,
        total: totalPrice.value,
        items: items,
      );

      // Clear cart after successful checkout
      cart.clear();
      saveCart();
      totalPrice.value = 0.0;
      await settingsController.fetchPendingOrderCount();

      Get.snackbar(
        isEnglish ? "Success" : "تم الطلب",
        isEnglish
            ? "Your order has been placed successfully!"
            : "تم إرسال طلبك بنجاح!",
      );
    } catch (e) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        isEnglish ? "Failed to place order." : "فشل في إرسال الطلب.",
      );
    }
  }

  // Load favorites from SharedPreferences
  Future<void> loadFavorites() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? storedFavorites = prefs.getStringList('favorites');
    if (storedFavorites != null) {
      favorites.assignAll(storedFavorites);
    }
  }

  // Toggle favorite status
  Future<void> toggleFavorite(ProductModel product) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (isFavorite(product.id)) {
      favorites.remove(product.id);
    } else {
      favorites.add(product.id);
      // 🔴 Store product details in SharedPreferences (optional)
      String productKey = 'product_${product.id}';
      await prefs.setString(productKey, jsonEncode(product.toJson()));
    }

    await prefs.setStringList('favorites', favorites);
  }

  // Check if a product is favorite
  bool isFavorite(String productId) {
    return favorites.contains(productId);
  }

  // Load cart from SharedPreferences
  Future<void> loadCart() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? cartData = prefs.getString('cart');

    if (cartData != null) {
      List<ProductModel> loadedCart = (jsonDecode(cartData) as List).map((
        item,
      ) {
        Map<String, dynamic> productJson = Map<String, dynamic>.from(item);
        // Make sure 'id' is present in the JSON
        return ProductModel.fromJson(productJson);
      }).toList();

      cart.assignAll(loadedCart);
      calculateTotal();
    }
  }

  // Add product to cart (if exists, increase quantity)
  Future<void> addToCart(ProductModel product) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    int index = cart.indexWhere((item) => item.id == product.id);
    if (index != -1) {
      cart[index].quantity++;
    } else {
      product.quantity = 1;
      cart.add(product);
    }
    cart.refresh(); // 🔥 Notify UI
    await prefs.setString(
      'cart',
      jsonEncode(cart.map((e) => e.toJson()).toList()),
    );
    calculateTotal();
  }

  // Remove product from cart or decrease quantity
  Future<void> removeFromCart(String productId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    int index = cart.indexWhere((item) => item.id == productId);
    if (index != -1) {
      if (cart[index].quantity > 1) {
        cart[index].quantity--;
      } else {
        cart.removeAt(index);
      }
    }
    cart.refresh(); // 🔥 Notify UI
    await prefs.setString(
      'cart',
      jsonEncode(cart.map((e) => e.toJson()).toList()),
    );
    calculateTotal();
  }

  bool isInCart(String productId) {
    return cart.any((item) => item.id == productId);
  }

  // Calculate total price
  void calculateTotal() {
    double total = 0.0;
    for (var item in cart) {
      total += item.primaryPrice * item.quantity;
    }
    totalPrice.value = total;
  }

  int getCartQuantity(String productId) {
    return cart.firstWhereOrNull((item) => item.id == productId)?.quantity ?? 0;
  }

  // Increase quantity of a product
  Future<void> increaseQuantity(ProductModel product) async {
    int index = cart.indexWhere((item) => item.id == product.id);
    if (index != -1) {
      cart[index].quantity++;
      await saveCart();
    }
  }

  // Decrease quantity of a product (remove if quantity is 1)
  Future<void> decreaseQuantity(ProductModel product) async {
    int index = cart.indexWhere((item) => item.id == product.id);
    if (index != -1) {
      if (cart[index].quantity > 1) {
        cart[index].quantity--;
      } else {
        cart.removeAt(index); // Remove item if quantity reaches 0
      }
      await saveCart();
    }
  }

  // Get quantity of a product
  int getQuantity(ProductModel product) {
    int index = cart.indexWhere((item) => item.id == product.id);
    return (index != -1) ? cart[index].quantity : 0;
  }

  // Get subtotal (total price of products in cart)
  double getSubtotal() {
    return cart.fold(
      0,
      (sum, item) => sum + (item.primaryPrice * item.quantity),
    );
  }

  // Get total price (subtotal + fixed shipping)
  double getTotal() {
    return getSubtotal() + 50; // Fixed shipping fee
  }

  // Save cart to SharedPreferences
  Future<void> saveCart() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'cart',
      jsonEncode(cart.map((e) => e.toJson()).toList()),
    );
  }
}
