import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tibatradeapp/views/home/search_results_screen.dart';
import '../../controllers/address_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/offers_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../controllers/storage_controller.dart';
import '../../data/models/product_model.dart';
import '../../widgets/product_card.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../widgets/location_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/search_bar.dart';
import 'Product_details_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final HomeController homeController = Get.put(HomeController());
  final OffersController offerController = Get.put(OffersController());
  final SettingsController settingsController = Get.put(SettingsController());
  final AddressController addressController = Get.put(AddressController());

  bool isSearching = false;
  final ScrollController _scrollController = ScrollController();
  int _productsToShow = 30;
  final _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  final RxList<ProductModel> topPicks = <ProductModel>[].obs;
  final RxBool isTopPicksLoading = true.obs;

  final RxList<ProductModel> searchResults = <ProductModel>[].obs;
  final RxBool isSearchingProducts = false.obs;

  final RxList<String> searchHistory = <String>[].obs;
  bool _showSearchOverlay = false;

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? saved = prefs.getStringList('searchHistory');
    if (saved != null) {
      searchHistory.assignAll(saved);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
    _scrollController.addListener(_onScroll);

    _searchFocusNode.addListener(() {
      if (_searchFocusNode.hasFocus) {
        setState(() {
          _showSearchOverlay = true;
        });
      }
    });

    Future.delayed(Duration(milliseconds: 300), () async {
      final storageController = Get.find<StorageController>();

      isTopPicksLoading.value = true;

      await Future.doWhile(() async {
        await Future.delayed(Duration(milliseconds: 100));
        return homeController.isLoading.value;
      });

      final picks = await storageController.getTopPicks(homeController);
      topPicks.assignAll(picks);

      isTopPicksLoading.value = false;
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      final total = homeController.filteredProducts.length;
      if (_productsToShow < total) {
        setState(() {
          _productsToShow += 30;
        });
      }
    }
  }

  void _addToSearchHistory(String term) async {
    if (!searchHistory.contains(term)) {
      searchHistory.insert(0, term);
      if (searchHistory.length > 10) {
        searchHistory.removeLast();
      }

      final prefs = await SharedPreferences.getInstance();
      prefs.setStringList('searchHistory', searchHistory);
    }
  }

  void _clearSearchHistory() async {
    searchHistory.clear();
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('searchHistory');
    setState(() {});
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              if (!isSearching)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settingsController.isEnglish()
                                ? 'Delivery Address'
                                : 'عنوان التوصيل',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 146, 146, 146),
                            ),
                          ),
                          SizedBox(height: 4),
                          Obx(() {
                            if (addressController.addresses.isEmpty) {
                              return SizedBox(
                                width:
                                    MediaQuery.of(context).size.width /
                                    2, // or a fixed value
                                child: InkWell(
                                  onTap: _pickNewAddress,
                                  child: DottedBorder(
                                    color: Colors.green,
                                    strokeWidth: 1.5,
                                    borderType: BorderType.RRect,
                                    radius: Radius.circular(12),
                                    dashPattern: [6, 4],
                                    child: Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Color(0xFFF2F2F2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.add, color: Colors.green),
                                          SizedBox(width: 4),
                                          Text(
                                            settingsController.isEnglish()
                                                ? "Add New Shipping Address"
                                                : "أضف عنوان شحن جديد",
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF1A8442),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }

                            return Row(
                              children: [
                                DropdownButton<String>(
                                  value:
                                      addressController
                                          .selectedAddress
                                          .value?["title"] ??
                                      (addressController.addresses.isNotEmpty
                                          ? addressController
                                                .addresses
                                                .first["title"]
                                          : null),
                                  hint: Text(
                                    settingsController.isEnglish()
                                        ? 'Select Address'
                                        : 'اختر عنوان',
                                  ),
                                  items: addressController.addresses.map((
                                    address,
                                  ) {
                                    return DropdownMenuItem<String>(
                                      value: address["title"],
                                      child: Text(
                                        "${address["title"]}",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          fontStyle: FontStyle.normal,
                                          color: Color.fromARGB(255, 0, 72, 72),
                                          fontSize: 18,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (newValue) {
                                    final selected = addressController.addresses
                                        .firstWhere(
                                          (addr) => addr["title"] == newValue,
                                          orElse: () => {},
                                        );
                                    if (selected.isNotEmpty) {
                                      addressController.selectAddress(selected);
                                    }
                                  },
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: Icon(
                                    Icons.add,
                                    color: Colors.green,
                                    size: 30,
                                  ),
                                  onPressed: _pickNewAddress,
                                ),
                              ],
                            );
                          }),
                          // Obx(() {
                          //   final address = addressController.selectedAddress.value ??
                          //       (addressController.addresses.isNotEmpty
                          //           ? addressController.addresses.first
                          //           : null);
                          //   return Text(
                          //     address?["title"] ?? "Glim Alexandria - Egypt",
                          //     style: TextStyle(
                          //         fontSize: 20,
                          //         fontWeight: FontWeight.bold,
                          //         color: Colors.green
                          //     ),
                          //   );
                          // }),
                        ],
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: SearchBarWidget(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: (query) {
                      setState(() {}); // rebuild for ValueListenableBuilder
                      // 0
                      homeController.searchProducts(
                        query,
                      ); // ✅ This must be called
                    },
                  ),
                ),
              ),

              // Column(
              //   children: [
              //     ValueListenableBuilder<TextEditingValue>(
              //       valueListenable: _searchController,
              //       builder: (context, value, child) {
              //         final query = value.text;
              //         final results = homeController.filteredProducts;
              //
              //         if (query.isEmpty) {
              //           return SizedBox.shrink();
              //         }
              //
              //         return Container(
              //           margin: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              //           constraints: BoxConstraints(maxHeight: 300), // ✅ Fixed height
              //           padding: EdgeInsets.symmetric(vertical: 4),
              //           decoration: BoxDecoration(
              //             color: Colors.white,
              //             borderRadius: BorderRadius.circular(8),
              //             boxShadow: [
              //               BoxShadow(
              //                 color: Colors.black12,
              //                 blurRadius: 4,
              //                 offset: Offset(0, 2),
              //               ),
              //             ],
              //           ),
              //           child: results.isEmpty
              //               ? Center(
              //             child: Text(
              //               'No results found',
              //               style: TextStyle(color: Colors.grey[600]),
              //             ),
              //           )
              //               : ListView.separated(
              //             itemCount: results.length,
              //             separatorBuilder: (_, __) => Divider(),
              //             itemBuilder: (context, index) {
              //               final product = results[index];
              //               final queryLower = query.trim().toLowerCase();
              //               final isArabicQuery =
              //               RegExp(r'[\u0600-\u06FF]').hasMatch(queryLower);
              //               final displayName =
              //               isArabicQuery ? product.nameArabic : product.name;
              //               final displayNameLower = displayName.toLowerCase();
              //               final matchIndex = displayNameLower.indexOf(queryLower);
              //
              //               List<TextSpan> spans = [];
              //
              //               if (matchIndex != -1) {
              //                 final beforeMatch = displayName.substring(0, matchIndex);
              //                 final matchText = displayName.substring(
              //                     matchIndex, matchIndex + query.length);
              //                 final afterMatch =
              //                 displayName.substring(matchIndex + query.length);
              //
              //                 spans.add(TextSpan(
              //                   text: beforeMatch,
              //                   style: TextStyle(color: Colors.grey[400], fontSize: 14),
              //                 ));
              //                 spans.add(TextSpan(
              //                   text: matchText,
              //                   style: TextStyle(
              //                       color: Colors.black,
              //                       fontWeight: FontWeight.bold,
              //                       fontSize: 14),
              //                 ));
              //                 spans.add(TextSpan(
              //                   text: afterMatch,
              //                   style: TextStyle(color: Colors.grey[400], fontSize: 14),
              //                 ));
              //               } else {
              //                 spans.add(TextSpan(
              //                   text: displayName,
              //                   style: TextStyle(color: Colors.grey[400], fontSize: 14),
              //                 ));
              //               }
              //
              //               return ListTile(
              //                 leading: Icon(Icons.search, color: Colors.grey),
              //                 title: RichText(
              //                   text: TextSpan(children: spans),
              //                   textDirection:
              //                   isArabicQuery ? TextDirection.rtl : TextDirection.ltr,
              //                 ),
              //                 onTap: () {
              //                   _searchController.clear();
              //                   FocusScope.of(context).unfocus();
              //                   Get.to(() => ProductDetailPage(product: product));
              //                 },
              //               );
              //             },
              //           ),
              //         );
              //       },
              //     ),
              //
              //   ],
              // ),
              const SizedBox(height: 30),
              if (!isSearching) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Obx(() {
                    if (offerController.isBannerLoading.value) {
                      return const SizedBox(
                        height: 103,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (offerController.banners.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    final latestBanner = offerController.banners.reduce((
                      current,
                      next,
                    ) {
                      final currentDate = DateTime.tryParse(current.date);
                      final nextDate = DateTime.tryParse(next.date);
                      if (currentDate == null) return next;
                      if (nextDate == null) return current;
                      return nextDate.isAfter(currentDate) ? next : current;
                    });

                    return ClipRRect(
                      borderRadius: BorderRadius.circular(15.0),
                      child: CachedNetworkImage(
                        imageUrl: latestBanner.imageUrl,
                        fit: BoxFit.cover,
                        width: MediaQuery.of(context).size.width - 20,
                        height: 103,
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.broken_image, size: 80),
                        fadeInDuration: Duration(milliseconds: 300),
                        fadeOutDuration: Duration(milliseconds: 300),
                        placeholder: (context, url) => const SizedBox(
                          height: 103,
                          child: ColoredBox(color: Color(0xFFF2F2F2)),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 25),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Align(
                    alignment: settingsController.isEnglish()
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Text(
                      settingsController.isEnglish()
                          ? 'The Spotlight'
                          : 'اخر العروض',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.normal,
                        color: Color(0xFF1D1E20),
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Obx(() {
                  if (offerController.isLoading.value ||
                      offerController.isBannerLoading.value) {
                    return const SizedBox(
                      height: 100,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final offerImageUrls = offerController.offers
                      .map((offer) => offer.imageUrl.trim())
                      .where((url) => url.isNotEmpty)
                      .toList();

                  final bannerImageUrls = offerController.banners
                      .map((banner) => banner.imageUrl.trim())
                      .where((url) => url.isNotEmpty)
                      .toList();

                  final spotlightImageUrls = offerImageUrls.isNotEmpty
                      ? offerImageUrls
                      : bannerImageUrls;

                  if (spotlightImageUrls.isEmpty) {
                    return Center(
                      child: Text(
                        settingsController.isEnglish()
                            ? "No offers available"
                            : 'لا عروض الان',
                      ),
                    );
                  }

                  List<Widget> offerImages = spotlightImageUrls.map((imageUrl) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(15.0),
                      child: CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        height: 100,
                        width: 300,
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.broken_image, size: 80),
                        fadeInDuration: Duration(milliseconds: 300),
                        fadeOutDuration: Duration(milliseconds: 300),
                        placeholder: (context, url) => const SizedBox(
                          height: 100,
                          child: ColoredBox(color: Color(0xFFF2F2F2)),
                        ),
                      ),
                    );
                  }).toList();

                  return CarouselSlider(
                    items: offerImages,
                    options: CarouselOptions(
                      height: 100,
                      autoPlay: true,
                      autoPlayInterval: const Duration(seconds: 3),
                      autoPlayAnimationDuration: const Duration(
                        milliseconds: 900,
                      ),
                      autoPlayCurve: Curves.easeInOut,
                      scrollDirection: Axis.horizontal,
                      reverse: false,
                      enlargeCenterPage: false,
                      viewportFraction: 0.86,
                    ),
                  );
                }),
                const SizedBox(height: 30),
              ],
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Align(
                  alignment: settingsController.isEnglish()
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: Text(
                    settingsController.isEnglish()
                        ? 'Top Picks For You'
                        : 'مخصوص لك',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                      fontStyle: FontStyle.normal,
                      color: Color(0xFF1D1E20),
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Obx(() {
                  if (homeController.isLoading.value ||
                      isTopPicksLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final itemsToShow = topPicks;

                  if (itemsToShow.isEmpty) {
                    return Center(
                      child: Text(
                        settingsController.isEnglish()
                            ? "No recommendations yet"
                            : 'لا يوجد اقتراحات حالياً',
                      ),
                    );
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.7,
                    ),
                    itemCount: itemsToShow.length,
                    itemBuilder: (context, index) {
                      var product = itemsToShow[index];
                      return ProductCard(
                        product: product,
                        isEnglish: settingsController.isEnglish(),
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
        // 🔍 Floating Search Result Overlay
        // ✅ Floating Search Result Overlay
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _searchController,
          builder: (context, value, child) {
            final query = value.text.trim();
            final isFocused = _searchFocusNode.hasFocus;
            final isArabicQuery = RegExp(r'[\u0600-\u06FF]').hasMatch(query);

            if (!isFocused) return SizedBox.shrink();

            return Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  _searchFocusNode.unfocus();
                },
                child: Column(
                  children: [
                    SizedBox(
                      height:
                          MediaQuery.of(context).padding.top +
                          kToolbarHeight * 2 +
                          50,
                    ),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, -4),
                            ),
                          ],
                        ),
                        child: GestureDetector(
                          onTap: () {}, // prevent closing on inner tap
                          child: Obx(() {
                            final results = homeController.filteredProducts;

                            if (query.isEmpty && searchHistory.isNotEmpty) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          settingsController.isEnglish()
                                              ? "Search History"
                                              : "سجل البحث",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: _clearSearchHistory,
                                          child: Text(
                                            settingsController.isEnglish()
                                                ? "Clear All"
                                                : "مسح الكل",
                                            style: const TextStyle(
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: searchHistory.map((term) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          left: 9,
                                          right: 5,
                                        ),

                                        child: GestureDetector(
                                          onTap: () {
                                            _searchController.text = term;
                                            _searchController.selection =
                                                TextSelection.collapsed(
                                                  offset: term.length,
                                                );
                                            homeController.searchProducts(term);
                                          },
                                          child: Chip(
                                            label: Text(
                                              term,
                                              style: TextStyle(fontSize: 10),
                                            ),
                                            deleteIcon: const Icon(
                                              Icons.close,
                                              size: 16,
                                            ),
                                            onDeleted: () {
                                              setState(() {
                                                searchHistory.remove(term);
                                              });
                                            },
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              );
                            }

                            if (results.isEmpty) {
                              return Center(
                                child: Text(
                                  settingsController.isEnglish()
                                      ? 'No results found'
                                      : 'لا توجد نتائج',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }

                            return ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: results.length,
                              separatorBuilder: (_, __) => Divider(),
                              itemBuilder: (context, index) {
                                final product = results[index];
                                final displayName = isArabicQuery
                                    ? product.nameArabic
                                    : product.name;
                                final matchIndex = displayName
                                    .toLowerCase()
                                    .indexOf(query.toLowerCase());

                                List<TextSpan> spans = [];

                                if (matchIndex != -1) {
                                  spans.addAll([
                                    TextSpan(
                                      text: displayName.substring(
                                        0,
                                        matchIndex,
                                      ),
                                      style: TextStyle(
                                        color: Colors.grey[400],
                                        fontSize: 14,
                                      ),
                                    ),
                                    TextSpan(
                                      text: displayName.substring(
                                        matchIndex,
                                        matchIndex + query.length,
                                      ),
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    TextSpan(
                                      text: displayName.substring(
                                        matchIndex + query.length,
                                      ),
                                      style: TextStyle(
                                        color: Colors.grey[400],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ]);
                                } else {
                                  spans.add(
                                    TextSpan(
                                      text: displayName,
                                      style: TextStyle(
                                        color: Colors.grey[400],
                                        fontSize: 14,
                                      ),
                                    ),
                                  );
                                }

                                return ListTile(
                                  leading: const Icon(
                                    Icons.search,
                                    color: Colors.grey,
                                  ),
                                  title: RichText(
                                    text: TextSpan(children: spans),
                                    textDirection: isArabicQuery
                                        ? TextDirection.rtl
                                        : TextDirection.ltr,
                                  ),
                                  onTap: () {
                                    _addToSearchHistory(displayName);
                                    _searchController.clear();
                                    FocusScope.of(context).unfocus();
                                    Get.to(
                                      () => ProductDetailPage(product: product),
                                    );
                                  },
                                );
                              },
                            );
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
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
              } catch (e, st) {
                print('Get.back failed, falling back: $e\n$st');
              }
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
