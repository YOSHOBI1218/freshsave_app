// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import '../../models/donation.dart';
// import '../../services/donation_service.dart';
// import 'donation_form_screen.dart';

// class DonationsScreen extends StatelessWidget {
//   final String role;

//   DonationsScreen({
//     super.key,
//     required this.role,
//     vendorId,
//   });

//   final DonationService _service = DonationService();

//   bool get isDonor => role.toLowerCase() == 'donor';

//   bool get isNgo => role.toLowerCase() == 'ngo';

//   Color _statusColor(DonationStatus status) {
//     switch (status) {
//       case DonationStatus.scheduled:
//         return Colors.orange;

//       case DonationStatus.pickedUp:
//         return Colors.blue;

//       case DonationStatus.confirmed:
//         return Colors.green;

//       case DonationStatus.cancelled:
//         return Colors.grey;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final currentUser = FirebaseAuth.instance.currentUser;

//     if (currentUser == null) {
//       return const Scaffold(
//         body: Center(
//           child: Text(
//             'Please login first.',
//           ),
//         ),
//       );
//     }

//     final uid = currentUser.uid;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           isDonor ? 'My Donations' : 'Available Donations',
//         ),
//       ),

//       body: StreamBuilder<List<Donation>>(
//         stream: isDonor
//             ? _service.streamVendorDonations(uid)
//             : _service.streamAvailableDonations(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(
//               child: CircularProgressIndicator(),
//             );
//           }

//           if (snapshot.hasError) {
//             return Center(
//               child: Text(
//                 'Error: ${snapshot.error}',
//               ),
//             );
//           }

//           final donations = snapshot.data ?? [];

//           if (donations.isEmpty) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     isDonor
//                         ? Icons.volunteer_activism_outlined
//                         : Icons.inbox_outlined,
//                     size: 70,
//                     color: Colors.grey,
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     isDonor ? 'No donations yet.' : 'No available donations.',
//                     style: const TextStyle(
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
//             itemCount: donations.length,
//             itemBuilder: (context, index) {
//               final donation = donations[index];

//               return Card(
//                 margin: const EdgeInsets.only(
//                   bottom: 12,
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(8),
//                   child: ListTile(
//                     contentPadding: const EdgeInsets.all(8),

//                     leading: CircleAvatar(
//                       backgroundColor: _statusColor(
//                         donation.status,
//                       ),
//                       child: const Icon(
//                         Icons.volunteer_activism,
//                         color: Colors.white,
//                       ),
//                     ),

//                     title: Text(
//                       donation.shelterName,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),

//                     subtitle: Padding(
//                       padding: const EdgeInsets.only(
//                         top: 8,
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             donation.foodDescription,
//                           ),
//                           const SizedBox(
//                             height: 4,
//                           ),
//                           Text(
//                             '${donation.estimatedMeals} meals',
//                           ),
//                           const SizedBox(
//                             height: 4,
//                           ),
//                           Text(
//                             'Pickup: ${DateFormat.yMMMd().add_jm().format(donation.pickupTime)}',
//                           ),
//                           const SizedBox(
//                             height: 6,
//                           ),
//                           Text(
//                             'Status: ${donation.status.name}',
//                             style: TextStyle(
//                               color: _statusColor(
//                                 donation.status,
//                               ),
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),

//                     // DONOR CONTROLS
//                     trailing: isDonor
//                         ? PopupMenuButton<String>(
//                             onSelected: (value) async {
//                               if (value == 'edit') {
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (_) => DonationFormScreen(
//                                       existingDonation: donation,
//                                     ),
//                                   ),
//                                 );
//                               }

//                               if (value == 'delete') {
//                                 await _service.deleteDonation(
//                                   donation.id!,
//                                 );
//                               }
//                             },
//                             itemBuilder: (_) => const [
//                               PopupMenuItem(
//                                 value: 'edit',
//                                 child: Text(
//                                   'Edit',
//                                 ),
//                               ),
//                               PopupMenuItem(
//                                 value: 'delete',
//                                 child: Text(
//                                   'Delete',
//                                 ),
//                               ),
//                             ],
//                           )

//                         // NGO CONTROLS
//                         : isNgo
//                             ? PopupMenuButton<String>(
//                                 onSelected: (value) async {
//                                   if (value == 'pickedUp') {
//                                     await _service.updateDonationStatus(
//                                       donation.id!,
//                                       DonationStatus.pickedUp,
//                                     );
//                                   }

//                                   if (value == 'confirmed') {
//                                     await _service.updateDonationStatus(
//                                       donation.id!,
//                                       DonationStatus.confirmed,
//                                     );
//                                   }
//                                 },
//                                 itemBuilder: (_) => const [
//                                   PopupMenuItem(
//                                     value: 'pickedUp',
//                                     child: Text(
//                                       'Mark Picked Up',
//                                     ),
//                                   ),
//                                   PopupMenuItem(
//                                     value: 'confirmed',
//                                     child: Text(
//                                       'Mark Confirmed',
//                                     ),
//                                   ),
//                                 ],
//                               )
//                             : null,
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),

//       // ONLY DONOR CAN CREATE DONATIONS
//       floatingActionButton: isDonor
//           ? FloatingActionButton(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => const DonationFormScreen(),
//                   ),
//                 );
//               },
//               child: const Icon(
//                 Icons.add,
//               ),
//             )
//           : null,
//     );
//   }
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/donation.dart';
import '../../services/donation_service.dart';
import 'donation_form_screen.dart';

class DonationsScreen extends StatelessWidget {
  final String role;

  DonationsScreen({
    super.key,
    required this.role,
    vendorId,
  });

  final DonationService _service = DonationService();

  bool get isDonor => role.toLowerCase() == 'donor';

  bool get isNgo => role.toLowerCase() == 'ngo';

  // ---------------------------------------------------------------------------
  // COLORS
  // ---------------------------------------------------------------------------

  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFE8F5E9);
  static const Color darkText = Color(0xFF1B1B1B);
  static const Color secondaryText = Color(0xFF6B7280);
  static const Color backgroundColor = Color(0xFFF7F9F7);

  // ---------------------------------------------------------------------------
  // STATUS COLOR
  // ---------------------------------------------------------------------------

  Color _statusColor(DonationStatus status) {
    switch (status) {
      case DonationStatus.scheduled:
        return const Color(0xFFF59E0B);

      case DonationStatus.pickedUp:
        return const Color(0xFF3B82F6);

      case DonationStatus.confirmed:
        return const Color(0xFF16A34A);

      case DonationStatus.cancelled:
        return const Color(0xFF6B7280);
    }
  }

  // ---------------------------------------------------------------------------
  // STATUS ICON
  // ---------------------------------------------------------------------------

  IconData _statusIcon(DonationStatus status) {
    switch (status) {
      case DonationStatus.scheduled:
        return Icons.schedule_rounded;

      case DonationStatus.pickedUp:
        return Icons.local_shipping_rounded;

      case DonationStatus.confirmed:
        return Icons.check_circle_rounded;

      case DonationStatus.cancelled:
        return Icons.cancel_rounded;
    }
  }

  // ---------------------------------------------------------------------------
  // STATUS LABEL
  // ---------------------------------------------------------------------------

  String _statusLabel(DonationStatus status) {
    switch (status) {
      case DonationStatus.scheduled:
        return 'Scheduled';

      case DonationStatus.pickedUp:
        return 'Picked Up';

      case DonationStatus.confirmed:
        return 'Confirmed';

      case DonationStatus.cancelled:
        return 'Cancelled';
    }
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 56,
                  color: primaryGreen,
                ),
                SizedBox(height: 18),
                Text(
                  'Login Required',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: darkText,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Please login first to continue.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final uid = currentUser.uid;

    return Scaffold(
      backgroundColor: backgroundColor,

      // ---------------------------------------------------------------------
      // APP BAR
      // ---------------------------------------------------------------------

      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isDonor ? 'My Donations' : 'Available Donations',
              style: const TextStyle(
                color: darkText,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              isDonor
                  ? 'Manage your food donations'
                  : 'Help rescue food from waste',
              style: const TextStyle(
                color: secondaryText,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(
          color: darkText,
        ),
      ),

      // ---------------------------------------------------------------------
      // BODY
      // ---------------------------------------------------------------------

      body: StreamBuilder<List<Donation>>(
        stream: isDonor
            ? _service.streamVendorDonations(uid)
            : _service.streamAvailableDonations(),
        builder: (context, snapshot) {
          // ---------------------------------------------------------------
          // LOADING
          // ---------------------------------------------------------------

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: primaryGreen,
              ),
            );
          }

          // ---------------------------------------------------------------
          // ERROR
          // ---------------------------------------------------------------

          if (snapshot.hasError) {
            return _buildErrorState(snapshot.error.toString());
          }

          final donations = snapshot.data ?? [];

          // ---------------------------------------------------------------
          // EMPTY
          // ---------------------------------------------------------------

          if (donations.isEmpty) {
            return _buildEmptyState();
          }

          // ---------------------------------------------------------------
          // DONATION LIST
          // ---------------------------------------------------------------

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              100,
            ),
            physics: const BouncingScrollPhysics(),
            itemCount: donations.length,
            itemBuilder: (context, index) {
              final donation = donations[index];

              return _buildDonationCard(
                context,
                donation,
              );
            },
          );
        },
      ),

      // ---------------------------------------------------------------------
      // DONOR ADD BUTTON
      // ---------------------------------------------------------------------

      floatingActionButton: isDonor
          ? FloatingActionButton.extended(
              backgroundColor: primaryGreen,
              foregroundColor: Colors.white,
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DonationFormScreen(),
                  ),
                );
              },
              icon: const Icon(
                Icons.add_rounded,
                size: 24,
              ),
              label: const Text(
                'Add Donation',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            )
          : null,
    );
  }

  // ---------------------------------------------------------------------------
  // DONATION CARD
  // ---------------------------------------------------------------------------

  Widget _buildDonationCard(
    BuildContext context,
    Donation donation,
  ) {
    final statusColor = _statusColor(donation.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.grey.shade100,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.045),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------------------------------------------------------
            // TOP ROW
            // ---------------------------------------------------------------

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Donation Icon
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: lightGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.volunteer_activism_rounded,
                    color: primaryGreen,
                    size: 27,
                  ),
                ),

                const SizedBox(width: 13),

                // Shelter Name + Food
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        donation.shelterName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: darkText,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        donation.foodDescription,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),

                // Menu
                if (isDonor || isNgo)
                  _buildPopupMenu(
                    context,
                    donation,
                  ),
              ],
            ),

            const SizedBox(height: 18),

            // ---------------------------------------------------------------
            // DIVIDER
            // ---------------------------------------------------------------

            Container(
              height: 1,
              color: Colors.grey.shade100,
            ),

            const SizedBox(height: 15),

            // ---------------------------------------------------------------
            // INFORMATION
            // ---------------------------------------------------------------

            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    icon: Icons.restaurant_rounded,
                    title: 'Meals',
                    value: '${donation.estimatedMeals}',
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: Colors.grey.shade200,
                ),
                Expanded(
                  child: _buildInfoItem(
                    icon: Icons.calendar_month_rounded,
                    title: 'Pickup',
                    value: DateFormat.yMMMd().format(
                      donation.pickupTime,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // ---------------------------------------------------------------
            // PICKUP TIME
            // ---------------------------------------------------------------

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAF8),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 18,
                    color: secondaryText,
                  ),

                  const SizedBox(width: 9),

                  Text(
                    DateFormat.jm().format(
                      donation.pickupTime,
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: darkText,
                    ),
                  ),

                  const SizedBox(width: 5),

                  const Text(
                    'Pickup time',
                    style: TextStyle(
                      fontSize: 12,
                      color: secondaryText,
                    ),
                  ),

                  const Spacer(),

                  // Status Chip
                  _buildStatusChip(
                    donation.status,
                    statusColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // INFO ITEM
  // ---------------------------------------------------------------------------

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F7F3),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 17,
            color: primaryGreen,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  color: secondaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: darkText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // STATUS CHIP
  // ---------------------------------------------------------------------------

  Widget _buildStatusChip(
    DonationStatus status,
    Color statusColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _statusIcon(status),
            size: 14,
            color: statusColor,
          ),
          const SizedBox(width: 5),
          Text(
            _statusLabel(status),
            style: TextStyle(
              color: statusColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // POPUP MENU
  // ---------------------------------------------------------------------------

  Widget _buildPopupMenu(
    BuildContext context,
    Donation donation,
  ) {
    if (isDonor) {
      return PopupMenuButton<String>(
        icon: const Icon(
          Icons.more_vert_rounded,
          color: secondaryText,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 5,
        onSelected: (value) async {
          if (value == 'edit') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DonationFormScreen(
                  existingDonation: donation,
                ),
              ),
            );
          }

          if (value == 'delete') {
            await _service.deleteDonation(
              donation.id!,
            );
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(
                  Icons.edit_rounded,
                  size: 19,
                  color: Colors.black87,
                ),
                SizedBox(width: 10),
                Text('Edit'),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: Colors.red,
                ),
                SizedBox(width: 10),
                Text(
                  'Delete',
                  style: TextStyle(
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (isNgo) {
      return PopupMenuButton<String>(
        icon: const Icon(
          Icons.more_vert_rounded,
          color: secondaryText,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 5,
        onSelected: (value) async {
          if (value == 'pickedUp') {
            await _service.updateDonationStatus(
              donation.id!,
              DonationStatus.pickedUp,
            );
          }

          if (value == 'confirmed') {
            await _service.updateDonationStatus(
              donation.id!,
              DonationStatus.confirmed,
            );
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: 'pickedUp',
            child: Row(
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 19,
                  color: Colors.blue,
                ),
                SizedBox(width: 10),
                Text('Mark Picked Up'),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'confirmed',
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 19,
                  color: Colors.green,
                ),
                SizedBox(width: 10),
                Text('Mark Confirmed'),
              ],
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  // ---------------------------------------------------------------------------
  // EMPTY STATE
  // ---------------------------------------------------------------------------

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 105,
              height: 105,
              decoration: BoxDecoration(
                color: lightGreen,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isDonor
                    ? Icons.volunteer_activism_outlined
                    : Icons.inventory_2_outlined,
                size: 50,
                color: primaryGreen,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isDonor ? 'No Donations Yet' : 'No Donations Available',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: darkText,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              isDonor
                  ? 'Start making a difference by sharing surplus food with people who need it.'
                  : 'New food donations will appear here when they become available.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: secondaryText,
              ),
            ),
            if (isDonor) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(
                  Icons.add_rounded,
                ),
                label: const Text(
                  'Create Donation',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ERROR STATE
  // ---------------------------------------------------------------------------

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.red.shade100,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 32,
                  color: Colors.red.shade600,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Something went wrong',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error,
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
