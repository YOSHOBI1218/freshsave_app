// import 'package:flutter/material.dart';

// import '../../models/food_listing.dart';
// import '../../services/listing_service.dart';

// class ListingFormScreen extends StatefulWidget {
//   final String vendorId;
//   final FoodListing? existingListing;

//   const ListingFormScreen({
//     super.key,
//     required this.vendorId,
//     this.existingListing,
//   });

//   @override
//   State<ListingFormScreen> createState() => _ListingFormScreenState();
// }

// class _ListingFormScreenState extends State<ListingFormScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final ListingService _service = ListingService();

//   late TextEditingController _titleCtrl;
//   late TextEditingController _descCtrl;
//   late TextEditingController _originalPriceCtrl;
//   late TextEditingController _discountedPriceCtrl;
//   late TextEditingController _quantityCtrl;

//   DateTime _pickupStart = DateTime.now().add(const Duration(hours: 1));

//   DateTime _pickupEnd = DateTime.now().add(const Duration(hours: 3));

//   bool _saving = false;

//   bool get _isEditing => widget.existingListing != null;

//   @override
//   void initState() {
//     super.initState();

//     final listing = widget.existingListing;

//     _titleCtrl = TextEditingController(
//       text: listing?.title ?? '',
//     );

//     _descCtrl = TextEditingController(
//       text: listing?.description ?? '',
//     );

//     _originalPriceCtrl = TextEditingController(
//       text: listing?.originalPrice.toString() ?? '',
//     );

//     _discountedPriceCtrl = TextEditingController(
//       text: listing?.discountedPrice.toString() ?? '',
//     );

//     _quantityCtrl = TextEditingController(
//       text: listing?.quantity.toString() ?? '',
//     );

//     if (listing != null) {
//       _pickupStart = listing.pickupWindowStart;
//       _pickupEnd = listing.pickupWindowEnd;
//     }
//   }

//   @override
//   void dispose() {
//     _titleCtrl.dispose();
//     _descCtrl.dispose();
//     _originalPriceCtrl.dispose();
//     _discountedPriceCtrl.dispose();
//     _quantityCtrl.dispose();

//     super.dispose();
//   }

//   Future<void> _pickDateTime({
//     required bool isStart,
//   }) async {
//     final initial = isStart ? _pickupStart : _pickupEnd;

//     final date = await showDatePicker(
//       context: context,
//       initialDate: initial,
//       firstDate: DateTime.now(),
//       lastDate: DateTime.now().add(const Duration(days: 30)),
//     );

//     if (date == null || !mounted) return;

//     final time = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.fromDateTime(initial),
//     );

//     if (time == null) return;

//     final selectedDateTime = DateTime(
//       date.year,
//       date.month,
//       date.day,
//       time.hour,
//       time.minute,
//     );

//     setState(() {
//       if (isStart) {
//         _pickupStart = selectedDateTime;
//       } else {
//         _pickupEnd = selectedDateTime;
//       }
//     });
//   }

//   Future<void> _save() async {
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }

//     // Make sure pickup times are correct.
//     if (!_pickupEnd.isAfter(_pickupStart)) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             'Pickup end time must be after start time.',
//           ),
//         ),
//       );
//       return;
//     }

//     setState(() {
//       _saving = true;
//     });

//     try {
//       final listing = FoodListing(
//         id: widget.existingListing?.id,

//         // IMPORTANT:
//         // This is the logged-in donor's ID.
//         vendorId: widget.vendorId,

//         title: _titleCtrl.text.trim(),

//         description: _descCtrl.text.trim(),

//         originalPrice: double.parse(_originalPriceCtrl.text.trim()),

//         discountedPrice: double.parse(_discountedPriceCtrl.text.trim()),

//         quantity: int.parse(_quantityCtrl.text.trim()),

//         pickupWindowStart: _pickupStart,

//         pickupWindowEnd: _pickupEnd,

//         isActive: widget.existingListing?.isActive ?? true,

//         createdAt: widget.existingListing?.createdAt,
//       );

//       if (_isEditing) {
//         await _service.updateListing(listing);
//       } else {
//         await _service.createListing(listing);
//       }

//       if (!mounted) return;

//       Navigator.pop(context);
//     } catch (e) {
//       if (!mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             'Failed to save listing: $e',
//           ),
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _saving = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           _isEditing ? 'Edit Listing' : 'Create Listing',
//         ),
//       ),
//       body: Form(
//         key: _formKey,
//         child: ListView(
//           padding: const EdgeInsets.all(16),
//           children: [
//             // ==================================================
//             // FOOD TITLE
//             // ==================================================

//             TextFormField(
//               controller: _titleCtrl,
//               decoration: const InputDecoration(
//                 labelText: 'Food item title',
//                 prefixIcon: Icon(
//                   Icons.restaurant,
//                 ),
//               ),
//               validator: (value) {
//                 if (value == null || value.trim().isEmpty) {
//                   return 'Please enter food title';
//                 }

//                 return null;
//               },
//             ),

//             const SizedBox(height: 16),

//             // ==================================================
//             // DESCRIPTION
//             // ==================================================

//             TextFormField(
//               controller: _descCtrl,
//               maxLines: 3,
//               decoration: const InputDecoration(
//                 labelText: 'Description',
//                 prefixIcon: Icon(
//                   Icons.description,
//                 ),
//               ),
//               validator: (value) {
//                 if (value == null || value.trim().isEmpty) {
//                   return 'Please enter description';
//                 }

//                 return null;
//               },
//             ),

//             const SizedBox(height: 16),

//             // ==================================================
//             // ORIGINAL PRICE
//             // ==================================================

//             TextFormField(
//               controller: _originalPriceCtrl,
//               keyboardType: const TextInputType.numberWithOptions(
//                 decimal: true,
//               ),
//               decoration: const InputDecoration(
//                 labelText: 'Original price',
//                 prefixIcon: Icon(
//                   Icons.money,
//                 ),
//               ),
//               validator: (value) {
//                 if (double.tryParse(value ?? '') == null) {
//                   return 'Enter a valid price';
//                 }

//                 return null;
//               },
//             ),

//             const SizedBox(height: 16),

//             // ==================================================
//             // DISCOUNTED PRICE
//             // ==================================================

//             TextFormField(
//               controller: _discountedPriceCtrl,
//               keyboardType: const TextInputType.numberWithOptions(
//                 decimal: true,
//               ),
//               decoration: const InputDecoration(
//                 labelText: 'Discounted price',
//                 prefixIcon: Icon(
//                   Icons.local_offer,
//                 ),
//               ),
//               validator: (value) {
//                 final price = double.tryParse(value ?? '');

//                 if (price == null) {
//                   return 'Enter a valid price';
//                 }

//                 return null;
//               },
//             ),

//             const SizedBox(height: 16),

//             // ==================================================
//             // QUANTITY
//             // ==================================================

//             TextFormField(
//               controller: _quantityCtrl,
//               keyboardType: TextInputType.number,
//               decoration: const InputDecoration(
//                 labelText: 'Quantity available',
//                 prefixIcon: Icon(
//                   Icons.inventory_2,
//                 ),
//               ),
//               validator: (value) {
//                 final quantity = int.tryParse(value ?? '');

//                 if (quantity == null || quantity <= 0) {
//                   return 'Enter a valid quantity';
//                 }

//                 return null;
//               },
//             ),

//             const SizedBox(height: 20),

//             // ==================================================
//             // PICKUP START
//             // ==================================================

//             ListTile(
//               contentPadding: EdgeInsets.zero,
//               leading: const Icon(
//                 Icons.access_time,
//               ),
//               title: const Text(
//                 'Pickup window start',
//               ),
//               subtitle: Text(
//                 _pickupStart.toString(),
//               ),
//               trailing: const Icon(
//                 Icons.edit_calendar,
//               ),
//               onTap: () {
//                 _pickDateTime(
//                   isStart: true,
//                 );
//               },
//             ),

//             // ==================================================
//             // PICKUP END
//             // ==================================================

//             ListTile(
//               contentPadding: EdgeInsets.zero,
//               leading: const Icon(
//                 Icons.access_time_filled,
//               ),
//               title: const Text(
//                 'Pickup window end',
//               ),
//               subtitle: Text(
//                 _pickupEnd.toString(),
//               ),
//               trailing: const Icon(
//                 Icons.edit_calendar,
//               ),
//               onTap: () {
//                 _pickDateTime(
//                   isStart: false,
//                 );
//               },
//             ),

//             const SizedBox(height: 24),

//             // ==================================================
//             // SAVE
//             // ==================================================

//             SizedBox(
//               height: 52,
//               child: FilledButton(
//                 onPressed: _saving ? null : _save,
//                 child: _saving
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                         ),
//                       )
//                     : Text(
//                         _isEditing ? 'Save Changes' : 'Create Listing',
//                       ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/food_listing.dart';
import '../../services/listing_service.dart';

class ListingFormScreen extends StatefulWidget {
  final String vendorId;
  final FoodListing? existingListing;

  const ListingFormScreen({
    super.key,
    required this.vendorId,
    this.existingListing,
  });

  @override
  State<ListingFormScreen> createState() => _ListingFormScreenState();
}

class _ListingFormScreenState extends State<ListingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ListingService _service = ListingService();

  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _originalPriceCtrl;
  late TextEditingController _discountedPriceCtrl;
  late TextEditingController _quantityCtrl;

  DateTime _pickupStart = DateTime.now().add(const Duration(hours: 1));

  DateTime _pickupEnd = DateTime.now().add(const Duration(hours: 3));

  bool _saving = false;

  bool get _isEditing => widget.existingListing != null;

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

  // ===========================================================================
  // INIT
  // ===========================================================================

  @override
  void initState() {
    super.initState();

    final listing = widget.existingListing;

    _titleCtrl = TextEditingController(
      text: listing?.title ?? '',
    );

    _descCtrl = TextEditingController(
      text: listing?.description ?? '',
    );

    _originalPriceCtrl = TextEditingController(
      text: listing?.originalPrice.toString() ?? '',
    );

    _discountedPriceCtrl = TextEditingController(
      text: listing?.discountedPrice.toString() ?? '',
    );

    _quantityCtrl = TextEditingController(
      text: listing?.quantity.toString() ?? '',
    );

    if (listing != null) {
      _pickupStart = listing.pickupWindowStart;
      _pickupEnd = listing.pickupWindowEnd;
    }

    _originalPriceCtrl.addListener(_refreshPricePreview);
    _discountedPriceCtrl.addListener(_refreshPricePreview);
  }

  @override
  void dispose() {
    _originalPriceCtrl.removeListener(_refreshPricePreview);
    _discountedPriceCtrl.removeListener(_refreshPricePreview);

    _titleCtrl.dispose();
    _descCtrl.dispose();
    _originalPriceCtrl.dispose();
    _discountedPriceCtrl.dispose();
    _quantityCtrl.dispose();

    super.dispose();
  }

  // ===========================================================================
  // PRICE PREVIEW
  // ===========================================================================

  void _refreshPricePreview() {
    if (mounted) {
      setState(() {});
    }
  }

  double get _discountPercentage {
    final original = double.tryParse(_originalPriceCtrl.text.trim());

    final discounted = double.tryParse(_discountedPriceCtrl.text.trim());

    if (original == null ||
        discounted == null ||
        original <= 0 ||
        discounted < 0 ||
        discounted >= original) {
      return 0;
    }

    return ((original - discounted) / original) * 100;
  }

  // ===========================================================================
  // PICK DATE & TIME
  // ===========================================================================

  Future<void> _pickDateTime({
    required bool isStart,
  }) async {
    final initial = isStart ? _pickupStart : _pickupEnd;

    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 30),
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryGreen,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: darkText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryGreen,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: darkText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time == null) return;

    final selectedDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    setState(() {
      if (isStart) {
        _pickupStart = selectedDateTime;
      } else {
        _pickupEnd = selectedDateTime;
      }
    });
  }

  // ===========================================================================
  // SAVE
  // ===========================================================================

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Make sure pickup times are correct.
    if (!_pickupEnd.isAfter(_pickupStart)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          backgroundColor: Colors.red.shade700,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: const Row(
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: Colors.white,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Pickup end time must be after start time.',
                ),
              ),
            ],
          ),
        ),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final listing = FoodListing(
        id: widget.existingListing?.id,

        // IMPORTANT:
        // This is the logged-in donor's ID.
        vendorId: widget.vendorId,

        title: _titleCtrl.text.trim(),

        description: _descCtrl.text.trim(),

        originalPrice: double.parse(
          _originalPriceCtrl.text.trim(),
        ),

        discountedPrice: double.parse(
          _discountedPriceCtrl.text.trim(),
        ),

        quantity: int.parse(
          _quantityCtrl.text.trim(),
        ),

        pickupWindowStart: _pickupStart,

        pickupWindowEnd: _pickupEnd,

        isActive: widget.existingListing?.isActive ?? true,

        createdAt: widget.existingListing?.createdAt,
      );

      if (_isEditing) {
        await _service.updateListing(listing);
      } else {
        await _service.createListing(listing);
      }

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          backgroundColor: Colors.red.shade700,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.white,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Failed to save listing: $e',
                ),
              ),
            ],
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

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
              _isEditing ? 'Edit Food Listing' : 'Create Food Listing',
              style: const TextStyle(
                color: darkText,
                fontSize: 21,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _isEditing
                  ? 'Update your food details'
                  : 'Share surplus food with your community',
              style: const TextStyle(
                color: secondaryText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),

      // -----------------------------------------------------------------------
      // BODY
      // -----------------------------------------------------------------------

      body: Form(
        key: _formKey,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            16,
            8,
            16,
            35,
          ),
          children: [
            // =================================================================
            // HEADER
            // =================================================================

            _buildHeader(),

            const SizedBox(height: 24),

            // =================================================================
            // FOOD INFORMATION
            // =================================================================

            _buildSectionTitle(
              icon: Icons.restaurant_menu_rounded,
              title: 'Food Information',
              subtitle: 'Tell people what food you are offering',
            ),

            const SizedBox(height: 12),

            _buildTextField(
              controller: _titleCtrl,
              label: 'Food item title',
              hint: 'e.g. Vegetable Rice & Curry',
              icon: Icons.restaurant_rounded,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter food title';
                }

                return null;
              },
            ),

            const SizedBox(height: 14),

            _buildTextField(
              controller: _descCtrl,
              label: 'Description',
              hint: 'Describe the food, portions, ingredients...',
              icon: Icons.description_outlined,
              maxLines: 4,
              textInputAction: TextInputAction.newline,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter description';
                }

                return null;
              },
            ),

            const SizedBox(height: 28),

            // =================================================================
            // PRICE & QUANTITY
            // =================================================================

            _buildSectionTitle(
              icon: Icons.sell_outlined,
              title: 'Price & Quantity',
              subtitle: 'Set your original and discounted price',
            ),

            const SizedBox(height: 12),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _originalPriceCtrl,
                    label: 'Original price',
                    hint: '0.00',
                    icon: Icons.payments_outlined,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    prefixText: 'Rs. ',
                    validator: (value) {
                      if (double.tryParse(
                            value ?? '',
                          ) ==
                          null) {
                        return 'Invalid price';
                      }

                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    controller: _discountedPriceCtrl,
                    label: 'Discounted price',
                    hint: '0.00',
                    icon: Icons.local_offer_outlined,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    prefixText: 'Rs. ',
                    validator: (value) {
                      final price = double.tryParse(value ?? '');

                      if (price == null) {
                        return 'Invalid price';
                      }

                      return null;
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            _buildTextField(
              controller: _quantityCtrl,
              label: 'Quantity available',
              hint: 'Number of portions',
              icon: Icons.inventory_2_outlined,
              keyboardType: TextInputType.number,
              suffixText: 'portions',
              validator: (value) {
                final quantity = int.tryParse(value ?? '');

                if (quantity == null || quantity <= 0) {
                  return 'Enter a valid quantity';
                }

                return null;
              },
            ),

            const SizedBox(height: 14),

            _buildDiscountPreview(),

            const SizedBox(height: 28),

            // =================================================================
            // PICKUP WINDOW
            // =================================================================

            _buildSectionTitle(
              icon: Icons.schedule_rounded,
              title: 'Pickup Window',
              subtitle: 'Choose when the food can be collected',
            ),

            const SizedBox(height: 12),

            _buildPickupCard(
              isStart: true,
              title: 'Pickup starts',
              dateTime: _pickupStart,
            ),

            const SizedBox(height: 10),

            _buildPickupCard(
              isStart: false,
              title: 'Pickup ends',
              dateTime: _pickupEnd,
            ),

            const SizedBox(height: 14),

            _buildPickupSummary(),

            const SizedBox(height: 30),

            // =================================================================
            // SAVE BUTTON
            // =================================================================

            SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: primaryGreen,
                  disabledBackgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 23,
                        width: 23,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isEditing
                                ? Icons.check_rounded
                                : Icons.add_circle_outline_rounded,
                            size: 21,
                          ),
                          const SizedBox(width: 9),
                          Text(
                            _isEditing ? 'Save Changes' : 'Create Listing',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 12),

            // =================================================================
            // FOOTER MESSAGE
            // =================================================================

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.eco_outlined,
                  size: 15,
                  color: primaryGreen,
                ),
                const SizedBox(width: 5),
                Text(
                  _isEditing
                      ? 'Keep your food information up to date'
                      : 'Every listing helps reduce food waste',
                  style: const TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // HEADER
  // ===========================================================================

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFE8F5E9),
            Color(0xFFF4FAF4),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: Colors.green.shade100,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: primaryGreen,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Share surplus food',
                  style: TextStyle(
                    color: darkGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Help good food reach people instead of going to waste.',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // SECTION TITLE
  // ===========================================================================

  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: lightGreen,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: primaryGreen,
            size: 20,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: darkText,
                  fontSize: 16,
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
      ],
    );
  }

  // ===========================================================================
  // TEXT FIELD
  // ===========================================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    int maxLines = 1,
    String? prefixText,
    String? suffixText,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(
        color: darkText,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: prefixText,
        suffixText: suffixText,
        prefixIcon: Icon(
          icon,
          color: primaryGreen,
          size: 21,
        ),
        labelStyle: const TextStyle(
          color: secondaryText,
          fontSize: 13,
        ),
        hintStyle: const TextStyle(
          color: Color(0xFFB0B5B0),
          fontSize: 13,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: primaryGreen,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Colors.red.shade300,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Colors.red.shade400,
            width: 1.5,
          ),
        ),
        errorStyle: const TextStyle(
          fontSize: 10.5,
        ),
      ),
    );
  }

  // ===========================================================================
  // DISCOUNT PREVIEW
  // ===========================================================================

  Widget _buildDiscountPreview() {
    final discount = _discountPercentage;

    if (discount <= 0) {
      return Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.grey.shade200,
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.local_offer_outlined,
              color: secondaryText,
              size: 19,
            ),
            SizedBox(width: 9),
            Expanded(
              child: Text(
                'Enter an original and discounted price to see your discount.',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFFFE6A6),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.local_offer_rounded,
              color: orange,
              size: 19,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Discount applied',
                  style: TextStyle(
                    color: Color(0xFF7A5A00),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${discount.toStringAsFixed(0)}% OFF',
                  style: const TextStyle(
                    color: Color(0xFF9A6F00),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFFB77900),
            size: 21,
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // PICKUP CARD
  // ===========================================================================

  Widget _buildPickupCard({
    required bool isStart,
    required String title,
    required DateTime dateTime,
  }) {
    return InkWell(
      onTap: () {
        _pickDateTime(
          isStart: isStart,
        );
      },
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                isStart ? Icons.login_rounded : Icons.logout_rounded,
                color: primaryGreen,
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
                    style: const TextStyle(
                      color: secondaryText,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat(
                      'EEE, MMM d • h:mm a',
                    ).format(dateTime),
                    style: const TextStyle(
                      color: darkText,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.edit_calendar_rounded,
                color: primaryGreen,
                size: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // PICKUP SUMMARY
  // ===========================================================================

  Widget _buildPickupSummary() {
    final valid = _pickupEnd.isAfter(_pickupStart);

    final duration = _pickupEnd.difference(_pickupStart);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: valid ? const Color(0xFFF0F8F1) : const Color(0xFFFFF1F1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            valid ? Icons.check_circle_rounded : Icons.error_outline_rounded,
            color: valid ? primaryGreen : Colors.red.shade600,
            size: 19,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              valid
                  ? 'Pickup window: ${duration.inMinutes} minutes'
                  : 'Pickup end must be after start time',
              style: TextStyle(
                color: valid ? primaryGreen : Colors.red.shade700,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
