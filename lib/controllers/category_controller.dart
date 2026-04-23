import 'package:get/get.dart';
import 'package:tibatradeapp/controllers/settings_controller.dart';
import '../data/models/category_model.dart';
import '../data/models/sub_category_model.dart';
import '../data/repositories/category_repository.dart';

class CategoryController extends GetxController {
  final SettingsController settingsController = Get.find<SettingsController>();
  final CategoryRepository _categoryRepository = CategoryRepository();

  var subCategories = <SubCategoryModel>[].obs;
  var filteredSubCategories = <SubCategoryModel>[].obs;

  var categories = <CategoryModel>[].obs;
  var filteredCategories = <CategoryModel>[].obs;
  var isLoading = false.obs;

  /// 🔹 **Fetch Categories from Firebase**
  Future<void> fetchCategories() async {
    bool isEnglish = settingsController.isEnglish();

    try {
      isLoading.value = true;
      final fetchedCategories = await _categoryRepository.fetchCategories(
        limit: 400,
      );

      categories.assignAll(fetchedCategories);
      updateFilteredCategories();
    } catch (e) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        isEnglish ? "Failed to fetch categories" : "لم نستطع جلب الاصناف",
      );
    } finally {
      isLoading.value = false;
    }
  }

  SubCategoryModel? getSubCategoryById(String id) {
    try {
      return subCategories.firstWhere((sub) => sub.id == id);
    } catch (e) {
      return null;
    }
  }

  String getCategoryIdByName(String name) {
    try {
      final isArabic = settingsController.selectedLanguage.value == 'ar';
      return categories
          .firstWhere((c) => (isArabic ? c.nameArabic : c.name) == name)
          .id;
    } catch (_) {
      return '';
    }
  }

  Future<void> fetchSubCategories(String categoryId) async {
    bool isEnglish = settingsController.isEnglish();

    try {
      isLoading.value = true;

      final fetchedSubCategories = await _categoryRepository.fetchSubCategories(
        categoryId: categoryId,
        limit: 400,
      );

      subCategories.assignAll(fetchedSubCategories);
      updateFilteredSubCategories();
    } catch (e) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        isEnglish
            ? "Failed to fetch subcategories"
            : "لم نستطع جلب الاصناف الفرعية",
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔹 **Filter Categories Based on Language**
  void updateFilteredSubCategories() {
    filteredSubCategories.assignAll(
      subCategories
          .map(
            (category) => SubCategoryModel(
              id: category.id,
              name: category.name, // Use correct name
              nameArabic: category.nameArabic,
              main_cat: category.main_cat,
              imageUrl: category.imageUrl,
              approvedByAdmin: category.approvedByAdmin,
              main_cat_id: category.id,
            ),
          )
          .toList(),
    );
  }

  /// 🔹 **Search SubCategory**
  void searchSubCategory(String query) {
    final lowerQuery = query.trim().toLowerCase();

    filteredSubCategories.value = subCategories.where((sub) {
      final name = sub.name.trim().toLowerCase();
      final nameArabic = sub.nameArabic.trim().toLowerCase();

      return name.contains(lowerQuery) || nameArabic.contains(lowerQuery);
    }).toList();
  }

  /// 🔹 **Filter Categories Based on Language**
  void updateFilteredCategories() {
    bool isArabic = settingsController.selectedLanguage.value == 'ar';

    filteredCategories.assignAll(
      categories
          .map(
            (category) => CategoryModel(
              id: category.id,
              name: category.name, // ✅ Set correct name
              nameArabic: category.nameArabic,
              imageUrl: category.imageUrl,
              approvedByAdmin: category.approvedByAdmin,
              isArabic: isArabic,
            ),
          )
          .toList(),
    );
  }

  /// 🔹 **Search Category**
  void searchCategory(String query) {
    final lowerQuery = query.trim().toLowerCase();

    filteredCategories.assignAll(
      categories
          .where((category) {
            final name = category.name.trim().toLowerCase();
            final nameArabic = category.nameArabic.trim().toLowerCase();
            return name.contains(lowerQuery) || nameArabic.contains(lowerQuery);
          })
          .map(
            (category) => CategoryModel(
              id: category.id,
              name: category.name,
              nameArabic: category.nameArabic,
              imageUrl: category.imageUrl,
              approvedByAdmin: category.approvedByAdmin,
              isArabic: settingsController.selectedLanguage.value == 'ar',
            ),
          )
          .toList(),
    );
  }

  @override
  void onInit() {
    fetchCategories();

    // 🔹 Listen for language changes and update categories dynamically
    ever(settingsController.selectedLanguage, (_) {
      updateFilteredCategories();
      updateFilteredSubCategories();
    });

    super.onInit();
  }
}
