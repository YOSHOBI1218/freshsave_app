import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/food_listing.dart';

class ListingService {
  final CollectionReference _col =
      FirebaseFirestore.instance.collection('listings');

  // ============================================================
  // CREATE
  // ============================================================

  Future<String> createListing(FoodListing listing) async {
    final doc = await _col.add(listing.toMap());
    return doc.id;
  }

  // ============================================================
  // NGO - VIEW ALL ACTIVE FOOD LISTINGS
  // ============================================================

  Stream<List<FoodListing>> streamActiveListings() {
    return _col
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (d) => FoodListing.fromMap(
                  d.id,
                  d.data() as Map<String, dynamic>,
                ),
              )
              .toList(),
        );
  }

  // ============================================================
  // DONOR - VIEW ONLY HIS/HER OWN LISTINGS
  // ============================================================

  Stream<List<FoodListing>> streamVendorListings(String vendorId) {
    return _col
        .where('vendorId', isEqualTo: vendorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (d) => FoodListing.fromMap(
                  d.id,
                  d.data() as Map<String, dynamic>,
                ),
              )
              .toList(),
        );
  }

  // ============================================================
  // UPDATE
  // ============================================================

  Future<void> updateListing(FoodListing listing) async {
    if (listing.id == null) {
      throw ArgumentError('Listing id is required to update.');
    }

    await _col.doc(listing.id).update(listing.toMap());
  }

  // ============================================================
  // DELETE
  // ============================================================

  Future<void> deleteListing(String listingId) async {
    await _col.doc(listingId).delete();
  }

  // ============================================================
  // MARK SOLD OUT
  // ============================================================

  Future<void> deactivateListing(String listingId) async {
    await _col.doc(listingId).update({
      'isActive': false,
    });
  }

  // ============================================================
  // ACTIVATE AGAIN
  // ============================================================

  Future<void> activateListing(String listingId) async {
    await _col.doc(listingId).update({
      'isActive': true,
    });
  }
}
