import 'package:get/get.dart';
import 'package:tibatradeapp/controllers/settings_controller.dart';
import '../data/models/offer_model.dart';
import '../data/repositories/offers_repository.dart';

class OffersController extends GetxController {
  final OffersRepository _offersRepository = OffersRepository();

  // Observable lists for offers and banners
  var offers = <OffersModel>[].obs; // Observable list of offers
  var filteredOffers = <OffersModel>[].obs; // Search results for offers
  var banners = <BannerModel>[].obs; // Observable list of banners
  var filteredBanners = <BannerModel>[].obs; // Search results for banners

  // Loading indicators
  var isLoading = false.obs; // Loading indicator for offers
  var isBannerLoading = false.obs; // Loading indicator for banners

  var hasMore = true.obs;
  int limit = 20;
  int lastFetchedIndex = 0;

  @override
  void onInit() {
    super.onInit();
    fetchOffers(); // Fetch offers on initialization
    fetchBanners(); // Fetch banners on initialization
  }

  /// 🔹 **Fetch Offers from Firebase in Real-time**
  Future<void> fetchOffers() async {
    final SettingsController settingsController =
        Get.find<SettingsController>();
    bool isEnglish = settingsController.isEnglish();

    try {
      isLoading.value = true;
      final fetchedOffers = await _offersRepository.fetchOffers(limit: 100);
      offers.assignAll(fetchedOffers);
      filteredOffers.assignAll(fetchedOffers);
    } catch (e) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        isEnglish ? "Failed to fetch offers" : "لم نستطع جلب العروض",
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔹 **Fetch Banners from Firebase in Real-time**
  Future<void> fetchBanners() async {
    try {
      isBannerLoading.value = true;
      final fetchedBanners = await _offersRepository.fetchBanners();
      banners.assignAll(fetchedBanners);
      filteredBanners.assignAll(fetchedBanners);
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch banners: $e");
    } finally {
      isBannerLoading.value = false;
    }
  }
}
