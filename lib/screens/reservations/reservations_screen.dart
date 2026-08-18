// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import '../../models/reservation.dart';
// import '../../services/reservation_service.dart';

// class ReservationsScreen extends StatelessWidget {
//   final String consumerId;

//   ReservationsScreen({
//     super.key,
//     required this.consumerId,
//   });

//   final ReservationService _service = ReservationService();

//   Future<void> _reschedule(
//     BuildContext context,
//     Reservation reservation,
//   ) async {
//     final date = await showDatePicker(
//       context: context,
//       initialDate: reservation.pickupTime,
//       firstDate: DateTime.now(),
//       lastDate: DateTime.now().add(
//         const Duration(days: 14),
//       ),
//     );

//     if (date == null || !context.mounted) return;

//     final time = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.fromDateTime(
//         reservation.pickupTime,
//       ),
//     );

//     if (time == null || !context.mounted) return;

//     final newPickupTime = DateTime(
//       date.year,
//       date.month,
//       date.day,
//       time.hour,
//       time.minute,
//     );

//     try {
//       await _service.updateReservation(
//         reservation.copyWith(
//           pickupTime: newPickupTime,
//         ),
//       );

//       if (!context.mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Reservation updated.'),
//         ),
//       );
//     } catch (e) {
//       if (!context.mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to update reservation: $e'),
//         ),
//       );
//     }
//   }

//   Future<void> _cancel(
//     BuildContext context,
//     Reservation reservation,
//   ) async {
//     if (reservation.id == null) return;

//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text('Cancel Reservation'),
//           content: const Text(
//             'Are you sure you want to cancel this reservation?',
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context, false);
//               },
//               child: const Text('No'),
//             ),
//             FilledButton(
//               onPressed: () {
//                 Navigator.pop(context, true);
//               },
//               child: const Text('Yes, Cancel'),
//             ),
//           ],
//         );
//       },
//     );

//     if (confirmed != true || !context.mounted) return;

//     try {
//       await _service.cancelReservation(
//         reservation.id!,
//       );

//       if (!context.mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Reservation cancelled.'),
//         ),
//       );
//     } catch (e) {
//       if (!context.mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to cancel reservation: $e'),
//         ),
//       );
//     }
//   }

//   Color _statusColor(ReservationStatus status) {
//     switch (status) {
//       case ReservationStatus.pending:
//         return Colors.orange;
//       case ReservationStatus.confirmed:
//         return Colors.green;
//       case ReservationStatus.completed:
//         return Colors.blue;
//       case ReservationStatus.cancelled:
//         return Colors.red;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('My Reservations'),
//       ),
//       body: StreamBuilder<List<Reservation>>(
//         stream: _service.streamConsumerReservations(
//           consumerId,
//         ),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(
//               child: CircularProgressIndicator(),
//             );
//           }

//           if (snapshot.hasError) {
//             return Center(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Text(
//                   'Error loading reservations:\n${snapshot.error}',
//                   textAlign: TextAlign.center,
//                 ),
//               ),
//             );
//           }

//           final reservations = snapshot.data ?? [];

//           if (reservations.isEmpty) {
//             return const Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.shopping_bag_outlined,
//                     size: 70,
//                     color: Colors.grey,
//                   ),
//                   SizedBox(height: 16),
//                   Text(
//                     'No reservations yet.',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }

//           return ListView.builder(
//             padding: const EdgeInsets.all(12),
//             itemCount: reservations.length,
//             itemBuilder: (context, index) {
//               final reservation = reservations[index];

//               return Card(
//                 margin: const EdgeInsets.only(
//                   bottom: 12,
//                 ),
//                 child: ListTile(
//                   contentPadding: const EdgeInsets.all(12),
//                   leading: CircleAvatar(
//                     backgroundColor: _statusColor(
//                       reservation.status,
//                     ),
//                     child: const Icon(
//                       Icons.shopping_bag,
//                       color: Colors.white,
//                     ),
//                   ),
//                   title: Text(
//                     reservation.listingTitleSnapshot,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   subtitle: Padding(
//                     padding: const EdgeInsets.only(top: 8),
//                     child: Text(
//                       'Price: Rs. ${reservation.priceSnapshot.toStringAsFixed(2)}\n'
//                       'Pickup: ${DateFormat.yMMMd().add_jm().format(reservation.pickupTime)}\n'
//                       'Status: ${reservation.status.name}',
//                     ),
//                   ),
//                   isThreeLine: true,
//                   trailing: reservation.status == ReservationStatus.cancelled
//                       ? null
//                       : PopupMenuButton<String>(
//                           onSelected: (value) async {
//                             if (value == 'reschedule') {
//                               await _reschedule(
//                                 context,
//                                 reservation,
//                               );
//                             }

//                             if (value == 'cancel') {
//                               await _cancel(
//                                 context,
//                                 reservation,
//                               );
//                             }
//                           },
//                           itemBuilder: (_) => const [
//                             PopupMenuItem(
//                               value: 'reschedule',
//                               child: Text('Reschedule'),
//                             ),
//                             PopupMenuItem(
//                               value: 'cancel',
//                               child: Text('Cancel'),
//                             ),
//                           ],
//                         ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/reservation.dart';
import '../../services/reservation_service.dart';

class ReservationsScreen extends StatelessWidget {
  final String consumerId;

  ReservationsScreen({
    super.key,
    required this.consumerId,
  });

  final ReservationService _service = ReservationService();

  Future<void> _reschedule(
    BuildContext context,
    Reservation reservation,
  ) async {
    final date = await showDatePicker(
      context: context,
      initialDate: reservation.pickupTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 14),
      ),
    );

    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        reservation.pickupTime,
      ),
    );

    if (time == null || !context.mounted) return;

    final newPickupTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    try {
      await _service.updateReservation(
        reservation.copyWith(
          pickupTime: newPickupTime,
        ),
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reservation updated.'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update reservation: $e'),
        ),
      );
    }
  }

  Future<void> _cancel(
    BuildContext context,
    Reservation reservation,
  ) async {
    if (reservation.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Cancel Reservation',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to cancel this reservation?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('No'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Yes, Cancel'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await _service.cancelReservation(
        reservation.id!,
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reservation cancelled.'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to cancel reservation: $e'),
        ),
      );
    }
  }

  Color _statusColor(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.pending:
        return Colors.orange;
      case ReservationStatus.confirmed:
        return Colors.green;
      case ReservationStatus.completed:
        return Colors.blue;
      case ReservationStatus.cancelled:
        return Colors.red;
    }
  }

  IconData _statusIcon(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.pending:
        return Icons.schedule_rounded;
      case ReservationStatus.confirmed:
        return Icons.check_circle_outline_rounded;
      case ReservationStatus.completed:
        return Icons.done_all_rounded;
      case ReservationStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }

  String _statusLabel(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.pending:
        return 'Pending';
      case ReservationStatus.confirmed:
        return 'Confirmed';
      case ReservationStatus.completed:
        return 'Completed';
      case ReservationStatus.cancelled:
        return 'Cancelled';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: const Text(
          'My Reservations',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: StreamBuilder<List<Reservation>>(
        stream: _service.streamConsumerReservations(
          consumerId,
        ),
        builder: (context, snapshot) {
          // =====================================================
          // LOADING
          // =====================================================

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // =====================================================
          // ERROR
          // =====================================================

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.10),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.error_outline_rounded,
                          size: 34,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Something went wrong',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Error loading reservations:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final reservations = snapshot.data ?? [];

          // =====================================================
          // EMPTY STATE
          // =====================================================

          if (reservations.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(
                          0.10,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        size: 48,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'No reservations yet',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your food reservations will appear here once you reserve a listing.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // =====================================================
          // RESERVATION LIST
          // =====================================================

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              24,
            ),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final reservation = reservations[index];

              return _buildReservationCard(
                context,
                reservation,
              );
            },
          );
        },
      ),
    );
  }

  // ===========================================================
  // RESERVATION CARD
  // ===========================================================

  Widget _buildReservationCard(
    BuildContext context,
    Reservation reservation,
  ) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(
      reservation.status,
    );

    return Container(
      margin: const EdgeInsets.only(
        bottom: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =================================================
            // HEADER
            // =================================================

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: statusColor,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    reservation.listingTitleSnapshot,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ),
                if (reservation.status != ReservationStatus.cancelled)
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.more_vert_rounded,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onSelected: (value) async {
                      if (value == 'reschedule') {
                        await _reschedule(
                          context,
                          reservation,
                        );
                      }

                      if (value == 'cancel') {
                        await _cancel(
                          context,
                          reservation,
                        );
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'reschedule',
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_month_outlined,
                              size: 20,
                            ),
                            SizedBox(width: 12),
                            Text('Reschedule'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'cancel',
                        child: Row(
                          children: [
                            Icon(
                              Icons.cancel_outlined,
                              size: 20,
                              color: Colors.red,
                            ),
                            SizedBox(width: 12),
                            Text('Cancel'),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),

            const SizedBox(height: 18),

            // =================================================
            // STATUS
            // =================================================

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.10),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _statusIcon(
                      reservation.status,
                    ),
                    size: 16,
                    color: statusColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _statusLabel(
                      reservation.status,
                    ),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // =================================================
            // DETAILS
            // =================================================

            _buildInfoRow(
              icon: Icons.payments_outlined,
              label: 'Price',
              value: 'Rs. ${reservation.priceSnapshot.toStringAsFixed(2)}',
              valueStyle: const TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 14),

            _buildInfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Pickup date',
              value: DateFormat.yMMMd().format(
                reservation.pickupTime,
              ),
            ),

            const SizedBox(height: 14),

            _buildInfoRow(
              icon: Icons.access_time_rounded,
              label: 'Pickup time',
              value: DateFormat.jm().format(
                reservation.pickupTime,
              ),
            ),

            const SizedBox(height: 18),

            // =================================================
            // PICKUP HIGHLIGHT
            // =================================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(
                  0.06,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: theme.colorScheme.primary,
                    size: 21,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Pickup scheduled for ${DateFormat.yMMMd().add_jm().format(reservation.pickupTime)}',
                      style: TextStyle(
                        color: Colors.grey.shade800,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================
  // INFORMATION ROW
  // ===========================================================

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    TextStyle? valueStyle,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: 19,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: valueStyle ??
                TextStyle(
                  color: Colors.grey.shade900,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}
