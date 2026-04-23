import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../widgets/location_picker.dart';
import '../../controllers/settings_controller.dart';
import '../data/repositories/address_repository.dart';

class AddressController extends GetxController {
  RxList<Map<String, dynamic>> addresses = <Map<String, dynamic>>[].obs;
  Rx<Map<String, dynamic>?> selectedAddress = Rx<Map<String, dynamic>?>(null);
  final AddressRepository _addressRepository = AddressRepository();
  final SettingsController settingsController = Get.find<SettingsController>();

  @override
  void onInit() {
    super.onInit();
    fetchAddresses();
  }

  void selectAddress(Map<String, dynamic> address) {
    selectedAddress.value = address;
  }

  Future<int?> _ensureUserId() async {
    if (settingsController.currentUserId.value != null) {
      return settingsController.currentUserId.value;
    }

    await settingsController.fetchUserData();
    return settingsController.currentUserId.value;
  }

  Future<void> fetchAddresses() async {
    final userId = await _ensureUserId();
    if (userId == null) return;

    final fetched = await _addressRepository.fetchAddressesByUser(
      userId: userId,
    );

    final normalized = fetched.map((address) {
      final details = (address['details'] ?? '').toString();
      final city = (address['city'] ?? '').toString();
      final displayName = [
        details,
        city,
      ].where((part) => part.trim().isNotEmpty).join(' - ');

      return {
        'id': address['id'],
        'title': address['title']?.toString() ?? '',
        'name': displayName,
        'details': details,
        'city': city,
        'latitude':
            double.tryParse((address['latitude'] ?? '').toString()) ?? 0.0,
        'longitude':
            double.tryParse((address['longitude'] ?? '').toString()) ?? 0.0,
        'is_default': (address['is_default'] ?? false) == true,
      };
    }).toList();

    addresses.assignAll(normalized);
    if (addresses.isNotEmpty && selectedAddress.value == null) {
      selectedAddress.value = addresses.first;
    }
  }

  Future<void> deleteAddress(Map<String, dynamic> address) async {
    final id = int.tryParse((address['id'] ?? '').toString());
    if (id == null) return;

    await _addressRepository.deleteAddress(id);

    addresses.remove(address);
    if (selectedAddress.value?["title"] == address["title"]) {
      selectedAddress.value = null;
    }
    Get.snackbar(
      settingsController.isEnglish() ? "Deleted" : "تم الحذف",
      settingsController.isEnglish()
          ? "Address removed successfully"
          : "تم حذف العنوان بنجاح",
    );
  }

  Future<void> saveAddress(PickedLocationData location) async {
    final double lat = location.latLong.latitude;
    final double lng = location.latLong.longitude;
    final String resolvedAddress = location.address;

    if (resolvedAddress.startsWith("<html>") ||
        resolvedAddress.trim().isEmpty) {
      Get.snackbar(
        settingsController.isEnglish() ? "Error" : "خطأ",
        settingsController.isEnglish()
            ? "Unable to retrieve address details. Try again later."
            : "تعذر جلب تفاصيل العنوان، حاول مرة أخرى.",
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    final parts = resolvedAddress.split(',');
    final details = parts.isNotEmpty ? parts.first.trim() : resolvedAddress;
    final city = parts.length > 1 ? parts[1].trim() : details;
    final isEnglish = settingsController.isEnglish();
    final presetTitles = isEnglish
        ? ['Home', 'Work', 'Office', 'Family']
        : ['المنزل', 'العمل', 'المكتب', 'العائلة'];

    await Get.bottomSheet(
      _SaveAddressSheet(
        isEnglish: isEnglish,
        resolvedAddress: resolvedAddress,
        presetTitles: presetTitles,
        onSave: (title) async {
          final created = await _addressRepository.createAddress(
            title: title,
            details: details,
            city: city,
            latitude: lat,
            longitude: lng,
          );

          final mapped = {
            'id': created['id'],
            'title': title,
            'name': resolvedAddress,
            'details': details,
            'city': city,
            'latitude': lat,
            'longitude': lng,
            'is_default': created['is_default'] ?? false,
          };

          addresses.add(mapped);
          selectAddress(mapped);
          Get.back();
          Get.snackbar(
            isEnglish ? 'Success' : 'نجاح',
            isEnglish
                ? 'Address added successfully'
                : 'تمت إضافة العنوان بنجاح',
          );
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

class _SaveAddressSheet extends StatefulWidget {
  const _SaveAddressSheet({
    required this.isEnglish,
    required this.resolvedAddress,
    required this.presetTitles,
    required this.onSave,
  });

  final bool isEnglish;
  final String resolvedAddress;
  final List<String> presetTitles;
  final Future<void> Function(String title) onSave;

  @override
  State<_SaveAddressSheet> createState() => _SaveAddressSheetState();
}

class _SaveAddressSheetState extends State<_SaveAddressSheet> {
  late final TextEditingController titleController;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController();
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0x1A1A8442),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.location_on_outlined,
                    color: Color(0xFF1A8442),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isEnglish ? 'Save address' : 'حفظ العنوان',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF103B22),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.isEnglish
                            ? 'Add a short label so you can find this address quickly.'
                            : 'أضف اسماً مختصراً ليسهل العثور على هذا العنوان لاحقاً.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F7F3),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E7DD)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isEnglish ? 'Selected location' : 'الموقع المحدد',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A8442),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.resolvedAddress,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: Color(0xFF103B22),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: titleController,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: widget.isEnglish ? 'Address title' : 'اسم العنوان',
                hintText: widget.isEnglish
                    ? 'Example: Home or Work'
                    : 'مثال: المنزل أو العمل',
                prefixIcon: const Icon(Icons.edit_location_alt_outlined),
                filled: true,
                fillColor: const Color(0xFFF9FAF7),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: widget.presetTitles.map((title) {
                return ActionChip(
                  label: Text(title),
                  backgroundColor: const Color(0xFFFDF4EA),
                  side: const BorderSide(color: Color(0xFFF1C793)),
                  labelStyle: const TextStyle(
                    color: Color(0xFF8A4D00),
                    fontWeight: FontWeight.w600,
                  ),
                  onPressed: () {
                    titleController.text = title;
                    titleController.selection = TextSelection.fromPosition(
                      TextPosition(offset: titleController.text.length),
                    );
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: isSaving ? null : () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF103B22),
                      side: const BorderSide(color: Color(0xFFD1D9CB)),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(widget.isEnglish ? 'Cancel' : 'إلغاء'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            final title = titleController.text.trim();
                            if (title.isEmpty) {
                              Get.snackbar(
                                widget.isEnglish ? 'Error' : 'خطأ',
                                widget.isEnglish
                                    ? 'Please enter a title'
                                    : 'الرجاء إدخال اسم للعنوان',
                              );
                              return;
                            }

                            setState(() {
                              isSaving = true;
                            });

                            try {
                              await widget.onSave(title);
                            } finally {
                              if (mounted) {
                                setState(() {
                                  isSaving = false;
                                });
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A8442),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            widget.isEnglish ? 'Save address' : 'حفظ العنوان',
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
