import 'package:cloud_firestore/cloud_firestore.dart';

enum DonationStatus {
  scheduled,
  pickedUp,
  confirmed,
  cancelled,
}

/// Represents a food donation.
///
/// Firestore collection:
/// "donations"
class Donation {
  final String? id;

  /// Firebase Authentication UID of the user who created the donation.
  final String vendorId;

  final String shelterName;
  final String foodDescription;
  final int estimatedMeals;

  final DateTime pickupTime;
  final DonationStatus status;
  final DateTime createdAt;

  Donation({
    this.id,
    required this.vendorId,
    required this.shelterName,
    required this.foodDescription,
    required this.estimatedMeals,
    required this.pickupTime,
    this.status = DonationStatus.scheduled,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'vendorId': vendorId,
      'shelterName': shelterName,
      'foodDescription': foodDescription,
      'estimatedMeals': estimatedMeals,
      'pickupTime': Timestamp.fromDate(pickupTime),
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Donation.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return Donation(
      id: id,
      vendorId: map['vendorId']?.toString() ?? '',
      shelterName: map['shelterName']?.toString() ?? '',
      foodDescription: map['foodDescription']?.toString() ?? '',
      estimatedMeals: (map['estimatedMeals'] as num?)?.toInt() ?? 0,
      pickupTime: _timestampToDateTime(
        map['pickupTime'],
      ),
      status: DonationStatus.values.firstWhere(
        (status) => status.name == map['status'],
        orElse: () => DonationStatus.scheduled,
      ),
      createdAt: _timestampToDateTime(
        map['createdAt'],
      ),
    );
  }

  Donation copyWith({
    DonationStatus? status,
  }) {
    return Donation(
      id: id,
      vendorId: vendorId,
      shelterName: shelterName,
      foodDescription: foodDescription,
      estimatedMeals: estimatedMeals,
      pickupTime: pickupTime,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  static DateTime _timestampToDateTime(
    dynamic value,
  ) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return DateTime.now();
  }
}
