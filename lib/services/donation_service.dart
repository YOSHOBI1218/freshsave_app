import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/donation.dart';

class DonationService {
  final CollectionReference _col =
      FirebaseFirestore.instance.collection('donations');

  // CREATE
  Future<String> createDonation(Donation donation) async {
    final doc = await _col.add(donation.toMap());
    return doc.id;
  }

  // DONOR:
  // Get only donations created by this donor.
  Stream<List<Donation>> streamVendorDonations(String vendorId) {
    return _col
        .where('vendorId', isEqualTo: vendorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (d) => Donation.fromMap(
                  d.id,
                  d.data() as Map<String, dynamic>,
                ),
              )
              .toList(),
        );
  }

  // NGO:
  // Get donations from all donors that are still available.
  Stream<List<Donation>> streamAvailableDonations() {
    return _col
        .where('status', isEqualTo: DonationStatus.scheduled.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (d) => Donation.fromMap(
                  d.id,
                  d.data() as Map<String, dynamic>,
                ),
              )
              .toList(),
        );
  }

  // UPDATE STATUS
  Future<void> updateDonationStatus(
    String donationId,
    DonationStatus status,
  ) async {
    await _col.doc(donationId).update({
      'status': status.name,
    });
  }

  // DELETE
  Future<void> deleteDonation(String donationId) async {
    await _col.doc(donationId).delete();
  }

  // UPDATE ALL DONATION FIELDS
  Future<void> updateDonation(Donation donation) async {
    if (donation.id == null) {
      throw Exception('Donation ID is missing');
    }

    await _col.doc(donation.id).update(
          donation.toMap(),
        );
  }
}
