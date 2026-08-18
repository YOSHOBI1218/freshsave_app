import 'package:cloud_firestore/cloud_firestore.dart';

enum ReservationStatus {
  pending,
  confirmed,
  cancelled,
  completed,
}

/// Represents a user's reservation of a food listing.
/// Firestore collection: "reservations"
class Reservation {
  final String? id;

  /// Firebase Authentication UID of the user who made the reservation.
  final String consumerId;

  /// Listing document ID.
  final String listingId;

  /// Copy of listing information at reservation time.
  final String listingTitleSnapshot;
  final double priceSnapshot;

  final DateTime pickupTime;
  final ReservationStatus status;
  final DateTime createdAt;

  Reservation({
    this.id,
    required this.consumerId,
    required this.listingId,
    required this.listingTitleSnapshot,
    required this.priceSnapshot,
    required this.pickupTime,
    this.status = ReservationStatus.pending,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'consumerId': consumerId,
      'listingId': listingId,
      'listingTitleSnapshot': listingTitleSnapshot,
      'priceSnapshot': priceSnapshot,
      'pickupTime': Timestamp.fromDate(pickupTime),
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Reservation.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return Reservation(
      id: id,
      consumerId: map['consumerId']?.toString() ?? '',
      listingId: map['listingId']?.toString() ?? '',
      listingTitleSnapshot: map['listingTitleSnapshot']?.toString() ?? '',
      priceSnapshot: (map['priceSnapshot'] as num?)?.toDouble() ?? 0.0,
      pickupTime: _timestampToDateTime(
        map['pickupTime'],
      ),
      status: ReservationStatus.values.firstWhere(
        (status) => status.name == map['status'],
        orElse: () => ReservationStatus.pending,
      ),
      createdAt: _timestampToDateTime(
        map['createdAt'],
      ),
    );
  }

  Reservation copyWith({
    DateTime? pickupTime,
    ReservationStatus? status,
  }) {
    return Reservation(
      id: id,
      consumerId: consumerId,
      listingId: listingId,
      listingTitleSnapshot: listingTitleSnapshot,
      priceSnapshot: priceSnapshot,
      pickupTime: pickupTime ?? this.pickupTime,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  static DateTime _timestampToDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return DateTime.now();
  }
}
