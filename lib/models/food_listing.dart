import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents surplus food listed by a donor/vendor.
///
/// Firestore collection:
/// "listings"
class FoodListing {
  final String? id;

  /// Firebase Authentication UID of the user who created the listing.
  final String vendorId;

  final String title;
  final String description;

  final double originalPrice;
  final double discountedPrice;

  final int quantity;

  final DateTime pickupWindowStart;
  final DateTime pickupWindowEnd;

  final bool isActive;
  final DateTime createdAt;

  FoodListing({
    this.id,
    required this.vendorId,
    required this.title,
    required this.description,
    required this.originalPrice,
    required this.discountedPrice,
    required this.quantity,
    required this.pickupWindowStart,
    required this.pickupWindowEnd,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'vendorId': vendorId,
      'title': title,
      'description': description,
      'originalPrice': originalPrice,
      'discountedPrice': discountedPrice,
      'quantity': quantity,
      'pickupWindowStart': Timestamp.fromDate(pickupWindowStart),
      'pickupWindowEnd': Timestamp.fromDate(pickupWindowEnd),
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory FoodListing.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return FoodListing(
      id: id,
      vendorId: map['vendorId']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      originalPrice: (map['originalPrice'] as num?)?.toDouble() ?? 0.0,
      discountedPrice: (map['discountedPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      pickupWindowStart: _timestampToDateTime(
        map['pickupWindowStart'],
      ),
      pickupWindowEnd: _timestampToDateTime(
        map['pickupWindowEnd'],
      ),
      isActive: map['isActive'] as bool? ?? true,
      createdAt: _timestampToDateTime(
        map['createdAt'],
      ),
    );
  }

  FoodListing copyWith({
    String? title,
    String? description,
    double? originalPrice,
    double? discountedPrice,
    int? quantity,
    DateTime? pickupWindowStart,
    DateTime? pickupWindowEnd,
    bool? isActive,
  }) {
    return FoodListing(
      id: id,
      vendorId: vendorId,
      title: title ?? this.title,
      description: description ?? this.description,
      originalPrice: originalPrice ?? this.originalPrice,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      quantity: quantity ?? this.quantity,
      pickupWindowStart: pickupWindowStart ?? this.pickupWindowStart,
      pickupWindowEnd: pickupWindowEnd ?? this.pickupWindowEnd,
      isActive: isActive ?? this.isActive,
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
