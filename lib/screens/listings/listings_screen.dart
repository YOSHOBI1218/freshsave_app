// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import '../../models/food_listing.dart';
// import '../../services/listing_service.dart';
// import '../reservations/reservation_form_screen.dart';
// import 'listing_form_screen.dart';

// class ListingsScreen extends StatelessWidget {
//   final String userId;
//   final String role;

//   ListingsScreen({
//     super.key,
//     required this.userId,
//     required this.role,
//   });

//   final ListingService _service = ListingService();

//   bool get isDonor => role.toLowerCase() == 'donor';

//   bool get isNgo => role.toLowerCase() == 'ngo';

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           isDonor ? 'My Food Listings' : 'Available Food',
//         ),
//       ),

//       body: StreamBuilder<List<FoodListing>>(
//         stream: isDonor
//             ? _service.streamVendorListings(userId)
//             : _service.streamActiveListings(),
//         builder: (context, snapshot) {
//           // ----------------------------------------------------
//           // LOADING
//           // ----------------------------------------------------

//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(
//               child: CircularProgressIndicator(),
//             );
//           }

//           // ----------------------------------------------------
//           // ERROR
//           // ----------------------------------------------------

//           if (snapshot.hasError) {
//             return Center(
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Text(
//                   'Error loading listings:\n${snapshot.error}',
//                   textAlign: TextAlign.center,
//                 ),
//               ),
//             );
//           }

//           final listings = snapshot.data ?? [];

//           // ----------------------------------------------------
//           // EMPTY
//           // ----------------------------------------------------

//           if (listings.isEmpty) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     isDonor ? Icons.restaurant_menu : Icons.search_off,
//                     size: 60,
//                     color: Colors.grey,
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     isDonor
//                         ? 'You have no food listings yet.'
//                         : 'No food available right now.',
//                     textAlign: TextAlign.center,
//                   ),
//                   if (isDonor) ...[
//                     const SizedBox(height: 8),
//                     const Text(
//                       'Tap + to add food.',
//                       style: TextStyle(color: Colors.grey),
//                     ),
//                   ],
//                 ],
//               ),
//             );
//           }

//           // ----------------------------------------------------
//           // LIST
//           // ----------------------------------------------------

//           return ListView.builder(
//             padding: const EdgeInsets.all(12),
//             itemCount: listings.length,
//             itemBuilder: (context, i) {
//               final listing = listings[i];

//               return _buildListingCard(
//                 context,
//                 listing,
//               );
//             },
//           );
//         },
//       ),

//       // ========================================================
//       // DONOR ONLY - CREATE LISTING BUTTON
//       // ========================================================

//       floatingActionButton: isDonor
//           ? FloatingActionButton(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => ListingFormScreen(
//                       vendorId: userId,
//                     ),
//                   ),
//                 );
//               },
//               child: const Icon(Icons.add),
//             )
//           : null,
//     );
//   }

//   // ============================================================
//   // LISTING CARD
//   // ============================================================

//   Widget _buildListingCard(
//     BuildContext context,
//     FoodListing listing,
//   ) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // --------------------------------------------------
//             // TITLE
//             // --------------------------------------------------

//             Text(
//               listing.title,
//               maxLines: 2,
//               overflow: TextOverflow.ellipsis,
//               style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                     fontWeight: FontWeight.bold,
//                   ),
//             ),

//             const SizedBox(height: 8),

//             // --------------------------------------------------
//             // DESCRIPTION
//             // --------------------------------------------------

//             if (listing.description.isNotEmpty)
//               Text(
//                 listing.description,
//                 maxLines: 3,
//                 overflow: TextOverflow.ellipsis,
//               ),

//             const SizedBox(height: 10),

//             // --------------------------------------------------
//             // PRICE
//             // --------------------------------------------------

//             Row(
//               children: [
//                 Text(
//                   'Rs. ${listing.discountedPrice.toStringAsFixed(2)}',
//                   style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                         fontWeight: FontWeight.bold,
//                       ),
//                 ),
//                 const SizedBox(width: 10),
//                 Text(
//                   'Rs. ${listing.originalPrice.toStringAsFixed(2)}',
//                   style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                         decoration: TextDecoration.lineThrough,
//                         color: Colors.grey,
//                       ),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 8),

//             // --------------------------------------------------
//             // QUANTITY
//             // --------------------------------------------------

//             Text(
//               'Quantity: ${listing.quantity}',
//             ),

//             const SizedBox(height: 6),

//             // --------------------------------------------------
//             // PICKUP
//             // --------------------------------------------------

//             Text(
//               'Pickup: '
//               '${DateFormat.jm().format(listing.pickupWindowStart)}'
//               ' - '
//               '${DateFormat.jm().format(listing.pickupWindowEnd)}',
//             ),

//             const SizedBox(height: 10),

//             // --------------------------------------------------
//             // STATUS
//             // --------------------------------------------------

//             Row(
//               children: [
//                 Icon(
//                   listing.isActive ? Icons.check_circle : Icons.cancel,
//                   size: 18,
//                   color: listing.isActive ? Colors.green : Colors.red,
//                 ),
//                 const SizedBox(width: 6),
//                 Text(
//                   listing.isActive ? 'Available' : 'Sold out',
//                   style: TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: listing.isActive ? Colors.green : Colors.red,
//                   ),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 12),

//             // ==================================================
//             // DONOR BUTTONS
//             // ==================================================

//             if (isDonor)
//               _buildDonorButtons(
//                 context,
//                 listing,
//               ),

//             // ==================================================
//             // NGO BUTTON
//             // ==================================================

//             if (isNgo)
//               _buildNgoButton(
//                 context,
//                 listing,
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============================================================
//   // DONOR BUTTONS
//   // ============================================================

//   Widget _buildDonorButtons(
//     BuildContext context,
//     FoodListing listing,
//   ) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         if (constraints.maxWidth < 450) {
//           return Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               OutlinedButton.icon(
//                 onPressed: () {
//                   _editListing(
//                     context,
//                     listing,
//                   );
//                 },
//                 icon: const Icon(Icons.edit),
//                 label: const Text('Edit'),
//               ),
//               const SizedBox(height: 8),
//               OutlinedButton.icon(
//                 onPressed: () {
//                   _showActions(
//                     context,
//                     listing,
//                   );
//                 },
//                 icon: const Icon(Icons.more_vert),
//                 label: const Text('More'),
//               ),
//             ],
//           );
//         }

//         return Wrap(
//           spacing: 8,
//           runSpacing: 8,
//           children: [
//             OutlinedButton.icon(
//               onPressed: () {
//                 _editListing(
//                   context,
//                   listing,
//                 );
//               },
//               icon: const Icon(Icons.edit),
//               label: const Text('Edit'),
//             ),
//             OutlinedButton.icon(
//               onPressed: () {
//                 _showActions(
//                   context,
//                   listing,
//                 );
//               },
//               icon: const Icon(Icons.more_vert),
//               label: const Text('More'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   // ============================================================
//   // NGO BUTTON
//   // ============================================================

//   Widget _buildNgoButton(
//     BuildContext context,
//     FoodListing listing,
//   ) {
//     return SizedBox(
//       width: double.infinity,
//       child: FilledButton.icon(
//         onPressed: listing.quantity > 0 && listing.isActive
//             ? () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => ReservationFormScreen(
//                       consumerId: userId,
//                       listing: listing,
//                     ),
//                   ),
//                 );
//               }
//             : null,
//         icon: const Icon(
//           Icons.shopping_cart,
//         ),
//         label: const Text(
//           'Reserve Food',
//         ),
//       ),
//     );
//   }

//   // ============================================================
//   // EDIT
//   // ============================================================

//   void _editListing(
//     BuildContext context,
//     FoodListing listing,
//   ) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ListingFormScreen(
//           vendorId: userId,
//           existingListing: listing,
//         ),
//       ),
//     );
//   }

//   // ============================================================
//   // MORE ACTIONS
//   // ============================================================

//   Future<void> _showActions(
//     BuildContext context,
//     FoodListing listing,
//   ) async {
//     final action = await showModalBottomSheet<String>(
//       context: context,
//       builder: (context) {
//         return SafeArea(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // EDIT
//               ListTile(
//                 leading: const Icon(Icons.edit),
//                 title: const Text('Edit'),
//                 onTap: () {
//                   Navigator.pop(
//                     context,
//                     'edit',
//                   );
//                 },
//               ),

//               // SOLD OUT
//               ListTile(
//                 leading: const Icon(Icons.inventory_2),
//                 title: Text(
//                   listing.isActive ? 'Mark sold out' : 'Make available',
//                 ),
//                 onTap: () {
//                   Navigator.pop(
//                     context,
//                     listing.isActive ? 'deactivate' : 'activate',
//                   );
//                 },
//               ),

//               // DELETE
//               ListTile(
//                 leading: const Icon(
//                   Icons.delete,
//                   color: Colors.red,
//                 ),
//                 title: const Text('Delete'),
//                 onTap: () {
//                   Navigator.pop(
//                     context,
//                     'delete',
//                   );
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );

//     if (!context.mounted || action == null) {
//       return;
//     }

//     try {
//       // --------------------------------------------------------
//       // EDIT
//       // --------------------------------------------------------

//       if (action == 'edit') {
//         _editListing(
//           context,
//           listing,
//         );
//       }

//       // --------------------------------------------------------
//       // SOLD OUT
//       // --------------------------------------------------------

//       else if (action == 'deactivate') {
//         await _service.deactivateListing(
//           listing.id!,
//         );
//       }

//       // --------------------------------------------------------
//       // ACTIVATE
//       // --------------------------------------------------------

//       else if (action == 'activate') {
//         await _service.activateListing(
//           listing.id!,
//         );
//       }

//       // --------------------------------------------------------
//       // DELETE
//       // --------------------------------------------------------

//       else if (action == 'delete') {
//         await _service.deleteListing(
//           listing.id!,
//         );
//       }
//     } catch (e) {
//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               'Action failed: $e',
//             ),
//           ),
//         );
//       }
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/food_listing.dart';
import '../../services/listing_service.dart';
import '../reservations/reservation_form_screen.dart';
import 'listing_form_screen.dart';

class ListingsScreen extends StatelessWidget {
  final String userId;
  final String role;

  ListingsScreen({
    super.key,
    required this.userId,
    required this.role,
  });

  final ListingService _service = ListingService();

  bool get isDonor => role.toLowerCase() == 'donor';

  bool get isNgo => role.toLowerCase() == 'ngo';

  // ===========================================================================
  // COLORS
  // ===========================================================================

  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color darkGreen = Color(0xFF1B5E20);
  static const Color lightGreen = Color(0xFFE8F5E9);
  static const Color backgroundColor = Color(0xFFF7F9F7);
  static const Color darkText = Color(0xFF1B1B1B);
  static const Color secondaryText = Color(0xFF6B7280);
  static const Color orange = Color(0xFFF59E0B);
  static const Color red = Color(0xFFD32F2F);

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // -----------------------------------------------------------------------
      // APP BAR
      // -----------------------------------------------------------------------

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
              isDonor ? 'My Food Listings' : 'Available Food',
              style: const TextStyle(
                color: darkText,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              isDonor
                  ? 'Manage your surplus food'
                  : 'Discover food available near you',
              style: const TextStyle(
                color: secondaryText,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),

      // -----------------------------------------------------------------------
      // BODY
      // -----------------------------------------------------------------------

      body: StreamBuilder<List<FoodListing>>(
        stream: isDonor
            ? _service.streamVendorListings(userId)
            : _service.streamActiveListings(),
        builder: (context, snapshot) {
          // -------------------------------------------------------------------
          // LOADING
          // -------------------------------------------------------------------

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryGreen,
                strokeWidth: 3,
              ),
            );
          }

          // -------------------------------------------------------------------
          // ERROR
          // -------------------------------------------------------------------

          if (snapshot.hasError) {
            return _buildErrorState(
              snapshot.error.toString(),
            );
          }

          final listings = snapshot.data ?? [];

          // -------------------------------------------------------------------
          // EMPTY
          // -------------------------------------------------------------------

          if (listings.isEmpty) {
            return _buildEmptyState();
          }

          // -------------------------------------------------------------------
          // LIST
          // -------------------------------------------------------------------

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              100,
            ),
            itemCount: listings.length,
            itemBuilder: (context, i) {
              final listing = listings[i];

              return _buildListingCard(
                context,
                listing,
              );
            },
          );
        },
      ),

      // -----------------------------------------------------------------------
      // DONOR CREATE BUTTON
      // -----------------------------------------------------------------------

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
                    builder: (_) => ListingFormScreen(
                      vendorId: userId,
                    ),
                  ),
                );
              },
              icon: const Icon(
                Icons.add_rounded,
              ),
              label: const Text(
                'Add Food',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            )
          : null,
    );
  }

  // ===========================================================================
  // LISTING CARD
  // ===========================================================================

  Widget _buildListingCard(
    BuildContext context,
    FoodListing listing,
  ) {
    final discount = listing.originalPrice > 0
        ? ((listing.originalPrice - listing.discountedPrice) /
                listing.originalPrice *
                100)
            .round()
        : 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.grey.shade100,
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
            // -----------------------------------------------------------------
            // TOP ROW
            // -----------------------------------------------------------------

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Food icon
                Container(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    color: lightGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.restaurant_rounded,
                    color: primaryGreen,
                    size: 28,
                  ),
                ),

                const SizedBox(width: 13),

                // Title + description
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        listing.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: darkText,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      if (listing.description.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          listing.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: secondaryText,
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 6),

                // More menu for donor
                if (isDonor)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: secondaryText,
                    ),
                    onPressed: () {
                      _showActions(
                        context,
                        listing,
                      );
                    },
                  ),
              ],
            ),

            const SizedBox(height: 17),

            // -----------------------------------------------------------------
            // PRICE SECTION
            // -----------------------------------------------------------------

            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAF8),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Rs. ${listing.discountedPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: primaryGreen,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Text(
                          'Rs. ${listing.originalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: secondaryText,
                            fontSize: 12,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (discount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4D6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$discount% OFF',
                        style: const TextStyle(
                          color: Color(0xFFB77900),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // -----------------------------------------------------------------
            // INFORMATION ROW
            // -----------------------------------------------------------------

            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    icon: Icons.inventory_2_outlined,
                    title: 'Quantity',
                    value: '${listing.quantity}',
                  ),
                ),
                Container(
                  width: 1,
                  height: 38,
                  color: Colors.grey.shade200,
                ),
                Expanded(
                  child: _buildInfoItem(
                    icon: Icons.access_time_rounded,
                    title: 'Pickup',
                    value:
                        '${DateFormat.jm().format(listing.pickupWindowStart)}'
                        ' - '
                        '${DateFormat.jm().format(listing.pickupWindowEnd)}',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // -----------------------------------------------------------------
            // AVAILABILITY
            // -----------------------------------------------------------------

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: listing.isActive
                    ? const Color(0xFFF0F9F1)
                    : const Color(0xFFFFF1F1),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  Icon(
                    listing.isActive
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 18,
                    color: listing.isActive ? primaryGreen : red,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    listing.isActive
                        ? 'Available for reservation'
                        : 'Currently sold out',
                    style: TextStyle(
                      color: listing.isActive ? primaryGreen : red,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // -----------------------------------------------------------------
            // DONOR BUTTONS
            // -----------------------------------------------------------------

            if (isDonor)
              _buildDonorButtons(
                context,
                listing,
              ),

            // -----------------------------------------------------------------
            // NGO BUTTON
            // -----------------------------------------------------------------

            if (isNgo)
              _buildNgoButton(
                context,
                listing,
              ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // INFORMATION ITEM
  // ===========================================================================

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F7F3),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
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
                  color: secondaryText,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: darkText,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // DONOR BUTTONS
  // ===========================================================================

  Widget _buildDonorButtons(
    BuildContext context,
    FoodListing listing,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 450) {
          return Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _editListing(
                      context,
                      listing,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryGreen,
                    side: const BorderSide(
                      color: primaryGreen,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  icon: const Icon(
                    Icons.edit_rounded,
                    size: 18,
                  ),
                  label: const Text(
                    'Edit',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _showActions(
                      context,
                      listing,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: secondaryText,
                    side: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    size: 19,
                  ),
                  label: const Text(
                    'More',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  _editListing(
                    context,
                    listing,
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryGreen,
                  side: const BorderSide(
                    color: primaryGreen,
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                icon: const Icon(
                  Icons.edit_rounded,
                  size: 18,
                ),
                label: const Text(
                  'Edit',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  _showActions(
                    context,
                    listing,
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: secondaryText,
                  side: BorderSide(
                    color: Colors.grey.shade300,
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  size: 19,
                ),
                label: const Text(
                  'More',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ===========================================================================
  // NGO BUTTON
  // ===========================================================================

  Widget _buildNgoButton(
    BuildContext context,
    FoodListing listing,
  ) {
    final canReserve = listing.quantity > 0 && listing.isActive;

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton.icon(
        onPressed: canReserve
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReservationFormScreen(
                      consumerId: userId,
                      listing: listing,
                    ),
                  ),
                );
              }
            : null,
        style: FilledButton.styleFrom(
          backgroundColor: primaryGreen,
          disabledBackgroundColor: Colors.grey.shade200,
          disabledForegroundColor: Colors.grey.shade500,
          foregroundColor: Colors.white,
          elevation: canReserve ? 2 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        icon: Icon(
          canReserve ? Icons.shopping_bag_rounded : Icons.block_rounded,
          size: 20,
        ),
        label: Text(
          canReserve ? 'Reserve Food' : 'Currently Unavailable',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // EDIT
  // ===========================================================================

  void _editListing(
    BuildContext context,
    FoodListing listing,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ListingFormScreen(
          vendorId: userId,
          existingListing: listing,
        ),
      ),
    );
  }

  // ===========================================================================
  // MORE ACTIONS
  // ===========================================================================

  Future<void> _showActions(
    BuildContext context,
    FoodListing listing,
  ) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(26),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                18,
                12,
                18,
                10,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // -----------------------------------------------------------
                  // HANDLE
                  // -----------------------------------------------------------

                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // -----------------------------------------------------------
                  // TITLE
                  // -----------------------------------------------------------

                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: lightGreen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.restaurant_rounded,
                          color: primaryGreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Listing Actions',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: darkText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              listing.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // -----------------------------------------------------------
                  // EDIT
                  // -----------------------------------------------------------

                  _buildActionTile(
                    icon: Icons.edit_rounded,
                    iconColor: primaryGreen,
                    title: 'Edit Listing',
                    subtitle: 'Update food details',
                    onTap: () {
                      Navigator.pop(
                        context,
                        'edit',
                      );
                    },
                  ),

                  // -----------------------------------------------------------
                  // ACTIVATE / DEACTIVATE
                  // -----------------------------------------------------------

                  _buildActionTile(
                    icon: listing.isActive
                        ? Icons.inventory_2_outlined
                        : Icons.check_circle_outline_rounded,
                    iconColor: listing.isActive ? orange : primaryGreen,
                    title:
                        listing.isActive ? 'Mark Sold Out' : 'Make Available',
                    subtitle: listing.isActive
                        ? 'Temporarily hide this food'
                        : 'Make this food available',
                    onTap: () {
                      Navigator.pop(
                        context,
                        listing.isActive ? 'deactivate' : 'activate',
                      );
                    },
                  ),

                  // -----------------------------------------------------------
                  // DELETE
                  // -----------------------------------------------------------

                  _buildActionTile(
                    icon: Icons.delete_outline_rounded,
                    iconColor: red,
                    title: 'Delete Listing',
                    subtitle: 'Permanently remove this listing',
                    isDestructive: true,
                    onTap: () {
                      Navigator.pop(
                        context,
                        'delete',
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (!context.mounted || action == null) {
      return;
    }

    try {
      // -----------------------------------------------------------------------
      // EDIT
      // -----------------------------------------------------------------------

      if (action == 'edit') {
        _editListing(
          context,
          listing,
        );
      }

      // -----------------------------------------------------------------------
      // SOLD OUT
      // -----------------------------------------------------------------------

      else if (action == 'deactivate') {
        await _service.deactivateListing(
          listing.id!,
        );
      }

      // -----------------------------------------------------------------------
      // ACTIVATE
      // -----------------------------------------------------------------------

      else if (action == 'activate') {
        await _service.activateListing(
          listing.id!,
        );
      }

      // -----------------------------------------------------------------------
      // DELETE
      // -----------------------------------------------------------------------

      else if (action == 'delete') {
        await _service.deleteListing(
          listing.id!,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            backgroundColor: red,
            content: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.white,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Action failed: $e',
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
  }

  // ===========================================================================
  // ACTION TILE
  // ===========================================================================

  Widget _buildActionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 7,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 21,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isDestructive ? red : darkText,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: secondaryText,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // EMPTY STATE
  // ===========================================================================

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: const BoxDecoration(
                color: lightGreen,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isDonor
                    ? Icons.restaurant_menu_rounded
                    : Icons.search_off_rounded,
                size: 50,
                color: primaryGreen,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isDonor ? 'No Food Listings Yet' : 'No Food Available',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: darkText,
                fontSize: 21,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              isDonor
                  ? 'Share your surplus food and help reduce food waste.'
                  : 'There is no food available right now. Please check again later.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: secondaryText,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            if (isDonor) ...[
              const SizedBox(height: 8),
              const Text(
                'Tap + below to add your first listing.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // ERROR STATE
  // ===========================================================================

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
                  color: red,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Unable to Load Listings',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: darkText,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error,
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
