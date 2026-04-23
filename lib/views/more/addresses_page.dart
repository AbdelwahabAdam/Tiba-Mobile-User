import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../widgets/location_picker.dart';
import '../../controllers/address_controller.dart';
import '../../controllers/settings_controller.dart';
import 'package:latlong2/latlong.dart';
import 'package:dotted_border/dotted_border.dart';

class AddressesPage extends StatelessWidget {
  final AddressController addressController = Get.put(AddressController());
  final SettingsController settingsController = Get.find<SettingsController>();

  AddressesPage({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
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
                  'assets/images/side_image_3.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            top: screenHeight / 2,
            right: screenWidth - 100,
            child: Transform.rotate(
              angle: 0 * (pi / 180),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/side_image_1.png',
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      BackButton(color: Colors.black),
                      SizedBox(width: 10),
                      Text(
                        settingsController.isEnglish()
                            ? "Addresses"
                            : "العناوين",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Obx(() {
                    if (addressController.addresses.isEmpty) {
                      return _buildNoAddressView();
                    } else {
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: addressController.addresses.length,
                        itemBuilder: (context, index) {
                          var address = addressController.addresses[index];
                          return _buildAddressCard(address);
                        },
                      );
                    }
                  }),
                  SizedBox(height: 25),
                  InkWell(
                    onTap: _pickNewAddress,
                    child: DottedBorder(
                      color: Colors.green,
                      strokeWidth: 1.5,
                      borderType: BorderType.RRect,
                      radius: Radius.circular(12),
                      dashPattern: [6, 4],
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        // margin: EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Color(0xFFF2F2F2), // 🔹 inner background color
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add, color: Colors.green),
                            SizedBox(width: 8),
                            Text(
                              settingsController.isEnglish()
                                  ? "Add New Shipping Address"
                                  : "أضف عنوان شحن جديد",
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF1A8442),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoAddressView() {
    return Center(
      child: Column(
        children: [
          SizedBox(height: 100),
          Image.asset("assets/images/address_illustration.png", height: 200),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  // Widget _buildAddressCard(Map<String, dynamic> address) {
  //   final lat = address["latitude"] ?? 30.0444;
  //   final lng = address["longitude"] ?? 31.2357;
  //
  //   return Dismissible(
  //     key: Key(address["id"] ?? DateTime.now().toString()),
  //     direction: DismissDirection.endToStart,
  //     background: Container(
  //       alignment: Alignment.centerRight,
  //       padding: EdgeInsets.only(right: 20),
  //       color: Colors.red.shade100,
  //       child: Icon(Icons.delete, color: Colors.red, size: 30),
  //     ),
  //     onDismissed: (direction) {
  //       addressController.deleteAddress(address);
  //       Get.snackbar("Deleted", "Address removed successfully", snackPosition: SnackPosition.BOTTOM);
  //     },
  //     child: Padding(
  //       padding: const EdgeInsets.symmetric(vertical: 8),
  //       child: Row(
  //         children: [
  //           // Static map
  //           ClipRRect(
  //             borderRadius: BorderRadius.circular(8),
  //             child: Container(
  //               width: 100,
  //               height: 100,
  //               child: FlutterMap(
  //                 options: MapOptions(
  //                   initialCenter: LatLng(lat, lng),
  //                   initialZoom: 13.0,
  //                   interactionOptions: InteractionOptions(
  //                     flags: InteractiveFlag.none,
  //                   ),
  //                 ),
  //                 children: [
  //                   TileLayer(
  //                     urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
  //                     userAgentPackageName: 'tiba.trade.com.tibatradeapp',
  //                   ),
  //                   MarkerLayer(
  //                     markers: [
  //                       Marker(
  //                         point: LatLng(lat, lng),
  //                         width: 30,
  //                         height: 30,
  //                         child: Icon(Icons.location_pin, color: Colors.red, size: 30),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //
  //           // Address text
  //           Expanded(
  //             child: Padding(
  //               padding: const EdgeInsets.symmetric(horizontal: 10),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(
  //                     address["title"] ?? (settingsController.isEnglish() ? "Unknown" : "غير معروف"),
  //                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
  //                   ),
  //                   const SizedBox(height: 4),
  //                   Text(
  //                     address["name"] ?? (settingsController.isEnglish() ? "No Address" : "لا يوجد عنوان"),
  //                     style: TextStyle(fontSize: 14),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     )
  //   );
  // }

  Widget _buildAddressCard(Map<String, dynamic> address) {
    return Obx(() {
      bool isSelected =
          addressController.selectedAddress.value?["title"] == address["title"];

      return Column(
        children: [
          Dismissible(
            key: Key(
              (address["id"] ?? DateTime.now().millisecondsSinceEpoch)
                  .toString(),
            ),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: EdgeInsets.only(right: 20),
              color: Colors.red.shade100,
              child: Icon(Icons.delete, color: Colors.red, size: 30),
            ),
            onDismissed: (direction) {
              addressController.deleteAddress(address);
              Get.snackbar(
                settingsController.isEnglish() ? "Deleted" : "تم الحذف",
                settingsController.isEnglish()
                    ? "Address removed successfully"
                    : "تم حذف العنوان بنجاح",
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              leading: Icon(
                Icons.location_on_outlined,
                color: Colors.green,
                size: 35,
              ),
              title: Text(
                address["title"] ?? '',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Text(
                address["name"] ?? '',
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
              trailing: isSelected
                  ? Icon(
                      Icons.radio_button_checked,
                      color: Colors.green,
                      size: 30,
                    )
                  : Icon(Icons.radio_button_off, color: Colors.grey, size: 30),
              onTap: () {
                addressController.selectAddress(address);
              },
            ),
          ),
          Divider(thickness: 1, height: 0),
        ],
      );
    });
  }

  Future<void> _pickNewAddress() async {
    final result = await Get.to(
      () => Scaffold(
        appBar: AppBar(
          title: Text(
            settingsController.isEnglish() ? "Pick a Location" : "اختر موقع",
          ),
        ),
        body: LocationPickerWidget(
          initPosition: LatLng(30.0444, 31.2357),
          selectLocationButtonText: settingsController.isEnglish()
              ? "Select Location"
              : "تحديد الموقع",
          onPicked: (PickedLocationData location) {
            final ctx = Get.context;
            if (ctx != null && Navigator.canPop(ctx)) {
              Navigator.of(
                ctx,
              ).pop(location); // safe: doesn't call Get's snackbar logic
            } else {
              // fallback to Get.back but guard with try/catch
              try {
                Get.back(result: location);
              } catch (_) {}
            }
          },
        ),
      ),
    );

    if (result != null) {
      await addressController.saveAddress(result);
    }
  }
}
