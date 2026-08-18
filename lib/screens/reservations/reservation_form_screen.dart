import 'package:flutter/material.dart';

import '../../models/food_listing.dart';
import '../../models/reservation.dart';
import '../../services/reservation_service.dart';

class ReservationFormScreen extends StatefulWidget {
  final String consumerId;
  final FoodListing listing;

  const ReservationFormScreen({
    super.key,
    required this.consumerId,
    required this.listing,
  });

  @override
  State<ReservationFormScreen> createState() => _ReservationFormScreenState();
}

class _ReservationFormScreenState extends State<ReservationFormScreen> {
  final ReservationService _service = ReservationService();

  DateTime? _pickupTime;
  bool _saving = false;

  Future<void> _pickTime() async {
    final listing = widget.listing;

    final date = await showDatePicker(
      context: context,
      initialDate: listing.pickupWindowStart,
      firstDate: listing.pickupWindowStart,
      lastDate: listing.pickupWindowEnd,
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        listing.pickupWindowStart,
      ),
    );

    if (time == null || !mounted) return;

    final selectedDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    // Make sure selected time is inside the listing pickup window.
    if (selectedDateTime.isBefore(listing.pickupWindowStart) ||
        selectedDateTime.isAfter(listing.pickupWindowEnd)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a time within the available pickup window.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _pickupTime = selectedDateTime;
    });
  }

  Future<void> _confirmReservation() async {
    if (_pickupTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose a pickup time.'),
        ),
      );
      return;
    }

    if (widget.listing.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid listing.'),
        ),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final reservation = Reservation(
        listingId: widget.listing.id!,
        consumerId: widget.consumerId,
        listingTitleSnapshot: widget.listing.title,
        priceSnapshot: widget.listing.discountedPrice,
        pickupTime: _pickupTime!,
      );

      await _service.createReservation(reservation);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reservation created successfully.'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create reservation: $e'),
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

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reserve Food'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    if (listing.description.isNotEmpty)
                      Text(listing.description),
                    const SizedBox(height: 12),
                    Text(
                      'Rs. ${listing.discountedPrice.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Available quantity: ${listing.quantity}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Pickup Time',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              tileColor: Colors.grey.shade100,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: const Icon(
                Icons.calendar_month,
                color: Color(0xFF2E7D32),
              ),
              title: Text(
                _pickupTime == null
                    ? 'Select pickup time'
                    : _pickupTime.toString(),
              ),
              trailing: const Icon(Icons.edit_calendar),
              onTap: _pickTime,
            ),
            const SizedBox(height: 12),
            Text(
              'Pickup window:\n'
              '${listing.pickupWindowStart} - '
              '${listing.pickupWindowEnd}',
              style: TextStyle(
                color: Colors.grey.shade700,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _confirmReservation,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Confirm Reservation',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
