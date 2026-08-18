// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// import '../../models/donation.dart';
// import '../../services/donation_service.dart';

// class DonationFormScreen extends StatefulWidget {
//   final Donation? existingDonation;

//   const DonationFormScreen({
//     super.key,
//     this.existingDonation,
//   });

//   @override
//   State<DonationFormScreen> createState() => _DonationFormScreenState();
// }

// class _DonationFormScreenState extends State<DonationFormScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _service = DonationService();

//   late TextEditingController _shelterCtrl;
//   late TextEditingController _descCtrl;
//   late TextEditingController _mealsCtrl;

//   DateTime _pickupTime = DateTime.now().add(const Duration(hours: 2));

//   bool _saving = false;

//   bool get _isEditing => widget.existingDonation != null;

//   @override
//   void initState() {
//     super.initState();

//     final d = widget.existingDonation;

//     _shelterCtrl = TextEditingController(
//       text: d?.shelterName ?? '',
//     );

//     _descCtrl = TextEditingController(
//       text: d?.foodDescription ?? '',
//     );

//     _mealsCtrl = TextEditingController(
//       text: d?.estimatedMeals.toString() ?? '',
//     );

//     if (d != null) {
//       _pickupTime = d.pickupTime;
//     }
//   }

//   @override
//   void dispose() {
//     _shelterCtrl.dispose();
//     _descCtrl.dispose();
//     _mealsCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _pickTime() async {
//     final date = await showDatePicker(
//       context: context,
//       initialDate: _pickupTime,
//       firstDate: DateTime.now(),
//       lastDate: DateTime.now().add(
//         const Duration(days: 14),
//       ),
//     );

//     if (date == null || !mounted) return;

//     final time = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.fromDateTime(
//         _pickupTime,
//       ),
//     );

//     if (time == null) return;

//     setState(() {
//       _pickupTime = DateTime(
//         date.year,
//         date.month,
//         date.day,
//         time.hour,
//         time.minute,
//       );
//     });
//   }

//   Future<void> _save() async {
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }

//     // Get logged-in Firebase user.
//     final currentUser = FirebaseAuth.instance.currentUser;

//     if (currentUser == null) {
//       _showMessage(
//         'Please login before creating a donation.',
//         isError: true,
//       );
//       return;
//     }

//     setState(() {
//       _saving = true;
//     });

//     try {
//       final donation = Donation(
//         id: widget.existingDonation?.id,

//         // IMPORTANT:
//         // Always use the real Firebase UID.
//         vendorId: currentUser.uid,

//         shelterName: _shelterCtrl.text.trim(),

//         foodDescription: _descCtrl.text.trim(),

//         estimatedMeals: int.parse(
//           _mealsCtrl.text.trim(),
//         ),

//         pickupTime: _pickupTime,

//         status: widget.existingDonation?.status ?? DonationStatus.scheduled,

//         createdAt: widget.existingDonation?.createdAt,
//       );

//       if (_isEditing) {
//         // Update all fields.
//         await _service.updateDonation(donation);
//       } else {
//         // Create new donation.
//         await _service.createDonation(donation);
//       }

//       if (!mounted) return;

//       _showMessage(
//         _isEditing
//             ? 'Donation updated successfully'
//             : 'Donation created successfully',
//       );

//       Navigator.pop(context);
//     } catch (e) {
//       if (mounted) {
//         _showMessage(
//           'Error saving donation: $e',
//           isError: true,
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _saving = false;
//         });
//       }
//     }
//   }

//   void _showMessage(
//     String message, {
//     bool isError = false,
//   }) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: isError ? Colors.redAccent : null,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           _isEditing ? 'Edit Donation' : 'Create Donation',
//         ),
//       ),
//       body: Form(
//         key: _formKey,
//         child: ListView(
//           padding: const EdgeInsets.all(16),
//           children: [
//             TextFormField(
//               controller: _shelterCtrl,
//               decoration: const InputDecoration(
//                 labelText: 'Shelter / Charity Name',
//                 prefixIcon: Icon(
//                   Icons.home_work_outlined,
//                 ),
//               ),
//               validator: (value) {
//                 if (value == null || value.trim().isEmpty) {
//                   return 'Please enter shelter/charity name';
//                 }

//                 return null;
//               },
//             ),
//             const SizedBox(height: 16),
//             TextFormField(
//               controller: _descCtrl,
//               decoration: const InputDecoration(
//                 labelText: 'Food Description',
//                 prefixIcon: Icon(
//                   Icons.restaurant_outlined,
//                 ),
//               ),
//               maxLines: 3,
//               validator: (value) {
//                 if (value == null || value.trim().isEmpty) {
//                   return 'Please enter food description';
//                 }

//                 return null;
//               },
//             ),
//             const SizedBox(height: 16),
//             TextFormField(
//               controller: _mealsCtrl,
//               decoration: const InputDecoration(
//                 labelText: 'Estimated Meals',
//                 prefixIcon: Icon(
//                   Icons.people_outline,
//                 ),
//               ),
//               keyboardType: TextInputType.number,
//               validator: (value) {
//                 final meals = int.tryParse(value ?? '');

//                 if (meals == null || meals <= 0) {
//                   return 'Enter a valid number of meals';
//                 }

//                 return null;
//               },
//             ),
//             const SizedBox(height: 20),
//             Card(
//               child: ListTile(
//                 leading: const Icon(
//                   Icons.calendar_month,
//                 ),
//                 title: const Text(
//                   'Pickup Time',
//                 ),
//                 subtitle: Text(
//                   _pickupTime.toString(),
//                 ),
//                 trailing: const Icon(
//                   Icons.edit_calendar,
//                 ),
//                 onTap: _pickTime,
//               ),
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               height: 52,
//               child: FilledButton(
//                 onPressed: _saving ? null : _save,
//                 child: _saving
//                     ? const SizedBox(
//                         height: 22,
//                         width: 22,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                         ),
//                       )
//                     : Text(
//                         _isEditing ? 'Save Changes' : 'Create Donation',
//                       ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/donation.dart';
import '../../services/donation_service.dart';

class DonationFormScreen extends StatefulWidget {
  final Donation? existingDonation;

  const DonationFormScreen({
    super.key,
    this.existingDonation,
  });

  @override
  State<DonationFormScreen> createState() => _DonationFormScreenState();
}

class _DonationFormScreenState extends State<DonationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = DonationService();

  late TextEditingController _shelterCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _mealsCtrl;

  DateTime _pickupTime = DateTime.now().add(
    const Duration(hours: 2),
  );

  bool _saving = false;

  bool get _isEditing => widget.existingDonation != null;

  // ---------------------------------------------------------------------------
  // COLORS
  // ---------------------------------------------------------------------------

  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFE8F5E9);
  static const Color darkText = Color(0xFF1B1B1B);
  static const Color secondaryText = Color(0xFF6B7280);
  static const Color backgroundColor = Color(0xFFF7F9F7);

  // ---------------------------------------------------------------------------
  // INIT
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();

    final d = widget.existingDonation;

    _shelterCtrl = TextEditingController(
      text: d?.shelterName ?? '',
    );

    _descCtrl = TextEditingController(
      text: d?.foodDescription ?? '',
    );

    _mealsCtrl = TextEditingController(
      text: d?.estimatedMeals.toString() ?? '',
    );

    if (d != null) {
      _pickupTime = d.pickupTime;
    }
  }

  // ---------------------------------------------------------------------------
  // DISPOSE
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _shelterCtrl.dispose();
    _descCtrl.dispose();
    _mealsCtrl.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // PICK DATE + TIME
  // ---------------------------------------------------------------------------

  Future<void> _pickTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _pickupTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 14),
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryGreen,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _pickupTime,
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryGreen,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time == null) return;

    setState(() {
      _pickupTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // SAVE
  // ---------------------------------------------------------------------------

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Get logged-in Firebase user.
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      _showMessage(
        'Please login before creating a donation.',
        isError: true,
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final donation = Donation(
        id: widget.existingDonation?.id,

        // IMPORTANT:
        // Always use the real Firebase UID.
        vendorId: currentUser.uid,

        shelterName: _shelterCtrl.text.trim(),

        foodDescription: _descCtrl.text.trim(),

        estimatedMeals: int.parse(
          _mealsCtrl.text.trim(),
        ),

        pickupTime: _pickupTime,

        status: widget.existingDonation?.status ?? DonationStatus.scheduled,

        createdAt: widget.existingDonation?.createdAt,
      );

      if (_isEditing) {
        // Update all fields.
        await _service.updateDonation(donation);
      } else {
        // Create new donation.
        await _service.createDonation(donation);
      }

      if (!mounted) return;

      _showMessage(
        _isEditing
            ? 'Donation updated successfully'
            : 'Donation created successfully',
      );

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        _showMessage(
          'Error saving donation: $e',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  // ---------------------------------------------------------------------------
  // SNACKBAR
  // ---------------------------------------------------------------------------

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(
          16,
          0,
          16,
          20,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        backgroundColor: isError ? const Color(0xFFD32F2F) : primaryGreen,
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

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
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: darkText,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? 'Edit Donation' : 'Create Donation',
              style: const TextStyle(
                color: darkText,
                fontSize: 21,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _isEditing
                  ? 'Update your donation details'
                  : 'Share surplus food with those in need',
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

      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              30,
            ),
            children: [
              // ---------------------------------------------------------------
              // HEADER CARD
              // ---------------------------------------------------------------

              _buildHeaderCard(),

              const SizedBox(height: 22),

              // ---------------------------------------------------------------
              // FOOD INFORMATION
              // ---------------------------------------------------------------

              _buildSectionTitle(
                icon: Icons.restaurant_menu_rounded,
                title: 'Food Information',
                subtitle: 'Tell us about the food you want to donate',
              ),

              const SizedBox(height: 12),

              _buildInputCard(
                child: Column(
                  children: [
                    TextFormField(
                      controller: _shelterCtrl,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: darkText,
                      ),
                      decoration: _inputDecoration(
                        label: 'Shelter / Charity Name',
                        hint: 'Enter shelter or charity name',
                        icon: Icons.home_work_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter shelter/charity name';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descCtrl,
                      textInputAction: TextInputAction.newline,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: darkText,
                      ),
                      decoration: _inputDecoration(
                        label: 'Food Description',
                        hint: 'Example: Rice, vegetables and curry',
                        icon: Icons.restaurant_outlined,
                      ),
                      maxLines: 4,
                      minLines: 3,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter food description';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _mealsCtrl,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: darkText,
                      ),
                      decoration: _inputDecoration(
                        label: 'Estimated Meals',
                        hint: 'Example: 50',
                        icon: Icons.people_outline_rounded,
                      ),
                      validator: (value) {
                        final meals = int.tryParse(value ?? '');

                        if (meals == null || meals <= 0) {
                          return 'Enter a valid number of meals';
                        }

                        return null;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ---------------------------------------------------------------
              // PICKUP SECTION
              // ---------------------------------------------------------------

              _buildSectionTitle(
                icon: Icons.calendar_month_rounded,
                title: 'Pickup Schedule',
                subtitle: 'Choose when the donation will be collected',
              ),

              const SizedBox(height: 12),

              _buildPickupCard(),

              const SizedBox(height: 28),

              // ---------------------------------------------------------------
              // SAVE BUTTON
              // ---------------------------------------------------------------

              SizedBox(
                height: 56,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryGreen,
                    disabledBackgroundColor: Colors.grey.shade300,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shadowColor: primaryGreen.withOpacity(0.25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 24,
                          width: 24,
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
                                  ? Icons.save_rounded
                                  : Icons.volunteer_activism_rounded,
                              size: 21,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _isEditing ? 'Save Changes' : 'Create Donation',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 14),

              // ---------------------------------------------------------------
              // FOOTER INFORMATION
              // ---------------------------------------------------------------

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_outline_rounded,
                    size: 15,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Every donation helps reduce food waste',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HEADER CARD
  // ---------------------------------------------------------------------------

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE8F5E9),
            Color(0xFFF3FAF3),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFD8EED9),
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
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: primaryGreen,
              size: 30,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Update Donation' : 'Make a Difference',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _isEditing
                      ? 'Keep your donation information up to date.'
                      : 'Your surplus food can become someone’s meal.',
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SECTION TITLE
  // ---------------------------------------------------------------------------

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
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: secondaryText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // INPUT CARD
  // ---------------------------------------------------------------------------

  Widget _buildInputCard({
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.shade100,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  // ---------------------------------------------------------------------------
  // INPUT DECORATION
  // ---------------------------------------------------------------------------

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(
        color: secondaryText,
        fontSize: 13,
      ),
      hintStyle: TextStyle(
        color: Colors.grey.shade400,
        fontSize: 13,
      ),
      prefixIcon: Container(
        margin: const EdgeInsets.only(
          left: 6,
          right: 8,
        ),
        child: Icon(
          icon,
          color: primaryGreen,
          size: 21,
        ),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAF8),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: primaryGreen,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.5,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PICKUP CARD
  // ---------------------------------------------------------------------------

  Widget _buildPickupCard() {
    final formattedDate = DateFormat(
      'EEE, MMM d, yyyy',
    ).format(_pickupTime);

    final formattedTime = DateFormat(
      'h:mm a',
    ).format(_pickupTime);

    return InkWell(
      onTap: _pickTime,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.grey.shade100,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.event_available_rounded,
                color: primaryGreen,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pickup Date & Time',
                    style: TextStyle(
                      fontSize: 12,
                      color: secondaryText,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    formattedDate,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: primaryGreen,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        formattedTime,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F7F3),
                borderRadius: BorderRadius.circular(11),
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
}
