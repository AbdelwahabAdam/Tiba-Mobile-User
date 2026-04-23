import 'package:flutter/material.dart';
import '../data/models/offer_model.dart';
import 'package:cached_network_image/cached_network_image.dart';

class OfferCard extends StatelessWidget {
  final OffersModel offer;
  final VoidCallback onTap;

  const OfferCard({required this.offer, required this.onTap});

  Widget getImageWidget(String? imageUrl) {
    // Check if imageUrl is null, "None", or empty
    if (imageUrl == null || imageUrl.isEmpty || imageUrl.trim().toLowerCase() == "none") {
      return Image.asset(
        "assets/images/default_image.png", // Local fallback image
        height: 100,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    } else {
      return CachedNetworkImage(
        imageUrl:imageUrl,
        height: 100,
        width: double.infinity,
        fit: BoxFit.cover,
        errorWidget: (context, error, stackTrace) => Icon(Icons.broken_image, size: 80),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Display the image
            getImageWidget(offer.imageUrl),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offer.name,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  SizedBox(height: 4),
                  Text(
                    offer.body,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OfferCardsList extends StatelessWidget {
  final List<OffersModel> offers;

  const OfferCardsList({required this.offers});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal, // Enable horizontal scrolling
      itemCount: offers.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: OfferCard(
            offer: offers[index],
            onTap: () {
              // Handle tap on the card
// 0
            },
          ),
        );
      },
    );
  }
}