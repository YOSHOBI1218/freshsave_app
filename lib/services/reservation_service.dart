// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../models/reservation.dart';

// /// Handles all CRUD operations for the "reservations" collection.
// class ReservationService {
//   final CollectionReference _col =
//       FirebaseFirestore.instance.collection('reservations');

//   // CREATE
//   Future<String> createReservation(Reservation reservation) async {
//     final doc = await _col.add(reservation.toMap());
//     return doc.id;
//   }

//   // READ (all reservations for one consumer)
//   Stream<List<Reservation>> streamConsumerReservations(String consumerId) {
//     return _col
//         .where('consumerId', isEqualTo: consumerId)
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snap) => snap.docs
//             .map((d) =>
//                 Reservation.fromMap(d.id, d.data() as Map<String, dynamic>))
//             .toList());
//   }

//   // UPDATE (e.g. change pickup time or status)
//   Future<void> updateReservation(Reservation reservation) async {
//     if (reservation.id == null) {
//       throw ArgumentError('Reservation id is required to update.');
//     }
//     await _col.doc(reservation.id).update(reservation.toMap());
//   }

//   // DELETE (cancel reservation)
//   Future<void> cancelReservation(String reservationId) async {
//     await _col.doc(reservationId).update({'status': 'cancelled'});
//   }

//   // Hard delete, if truly needed
//   Future<void> deleteReservation(String reservationId) async {
//     await _col.doc(reservationId).delete();
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/reservation.dart';

class ReservationService {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('reservations');

  // CREATE
  Future<String> createReservation(
    Reservation reservation,
  ) async {
    final doc = await _col.add(
      reservation.toMap(),
    );

    return doc.id;
  }

  // READ - reservations belonging to one user
  Stream<List<Reservation>> streamConsumerReservations(
    String consumerId,
  ) {
    return _col
        .where(
          'consumerId',
          isEqualTo: consumerId,
        )
        .orderBy(
          'createdAt',
          descending: true,
        )
        .snapshots()
        .map(
      (snapshot) {
        return snapshot.docs
            .map(
              (doc) => Reservation.fromMap(
                doc.id,
                doc.data(),
              ),
            )
            .toList();
      },
    );
  }

  // UPDATE
  Future<void> updateReservation(
    Reservation reservation,
  ) async {
    if (reservation.id == null) {
      throw ArgumentError(
        'Reservation ID is required for update.',
      );
    }

    await _col.doc(reservation.id).update(
          reservation.toMap(),
        );
  }

  // CANCEL
  Future<void> cancelReservation(
    String reservationId,
  ) async {
    await _col.doc(reservationId).update(
      {
        'status': ReservationStatus.cancelled.name,
      },
    );
  }

  // HARD DELETE
  Future<void> deleteReservation(
    String reservationId,
  ) async {
    await _col.doc(reservationId).delete();
  }
}
