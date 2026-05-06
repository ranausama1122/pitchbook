import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../auth/services/auth_provider.dart';
import '../models/ground_model.dart';
import '../models/booking_model.dart';
import '../services/ground_service.dart';
import '../services/booking_service.dart';
import 'payment_screen.dart';

class BookingScreen extends StatefulWidget {
  final GroundModel ground;
  const BookingScreen({super.key, required this.ground});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final GroundService _groundService = GroundService();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedSlot;
  String? _selectedStartTime;
  String? _selectedEndTime;
  List<String> _bookedSlots = [];
  bool _loadingSlots = false;

  // All possible time slots in a day
  final List<Map<String, String>> _allSlots = [
    {'label': '6:00 AM', 'start': '06:00', 'end': '08:00'},
    {'label': '8:00 AM', 'start': '08:00', 'end': '10:00'},
    {'label': '10:00 AM', 'start': '10:00', 'end': '12:00'},
    {'label': '12:00 PM', 'start': '12:00', 'end': '14:00'},
    {'label': '2:00 PM', 'start': '14:00', 'end': '16:00'},
    {'label': '4:00 PM', 'start': '16:00', 'end': '18:00'},
    {'label': '6:00 PM', 'start': '18:00', 'end': '20:00'},
    {'label': '8:00 PM', 'start': '20:00', 'end': '22:00'},
    {'label': '10:00 PM', 'start': '22:00', 'end': '24:00'},
  ];

  @override
  void initState() {
    super.initState();
    _loadBookedSlots();
  }

  Future<void> _loadBookedSlots() async {
    setState(() => _loadingSlots = true);
    final booked = await _groundService.getBookedSlots(
      groundId: widget.ground.id,
      date: _selectedDate,
    );
    if (mounted) {
      setState(() {
        _bookedSlots = booked;
        _selectedSlot = null;
        _loadingSlots = false;
      });
    }
  }

  bool _isSlotBooked(String startTime) {
    return _bookedSlots.contains(startTime);
  }

  double get _totalAmount => widget.ground.pricePerHour * 2;

  void _proceedToPayment() {
    if (_selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a time slot'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    final user = context.read<AuthProvider>().currentUser!;

    // Build the booking object to pass to payment
    final booking = BookingModel(
      id: '',
      userId: user.uid,
      userName: user.fullName,
      userPhone: user.phone,
      groundId: widget.ground.id,
      groundName: widget.ground.name,
      groundArea: widget.ground.area,
      ownerId: widget.ground.ownerId,
      bookingDate: _selectedDate,
      timeSlot: _selectedSlot!,
      startTime: _selectedStartTime!,
      endTime: _selectedEndTime!,
      durationHours: 2,
      totalAmount: _totalAmount,
      status: BookingStatus.pending,
      paymentMethod: '',
      createdAt: DateTime.now(),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          ground: widget.ground,
          booking: booking,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGroundInfo(),
                  const SizedBox(height: 24),
                  _buildCalendar(),
                  const SizedBox(height: 24),
                  _buildSlotsSection(),
                  const SizedBox(height: 24),
                  if (_selectedSlot != null) _buildSummaryCard(),
                ],
              ),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A3322), Color(0xFF1A7F5A)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Select Date & Slot',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroundInfo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Text('🏟️', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.ground.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F1F15),
                  ),
                ),
                Text(
                  widget.ground.location,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '₨${widget.ground.pricePerHour.toInt()}/hr',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Date',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F1F15),
          ),
        ),
        const SizedBox(height: 12),
        // Horizontal date picker — next 14 days
        SizedBox(
          height: 72,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 14,
            itemBuilder: (context, index) {
              final date = DateTime.now().add(Duration(days: index + 1));
              final isSelected = _isSameDay(date, _selectedDate);
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedDate = date);
                  _loadBookedSlots();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 56,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFFF0F4F0),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _dayName(date),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white.withOpacity(0.8)
                              : AppColors.textHint,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSlotsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Available Slots',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F1F15),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '2-hour slots · Each slot = ₨${_totalAmount.toInt()}',
          style: TextStyle(fontSize: 12, color: AppColors.textHint),
        ),
        const SizedBox(height: 12),
        if (_loadingSlots)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 2.2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: _allSlots.length,
            itemBuilder: (context, index) {
              final slot = _allSlots[index];
              final isBooked = _isSlotBooked(slot['start']!);
              final isSelected = _selectedSlot == slot['label'];

              return GestureDetector(
                onTap: isBooked
                    ? null
                    : () {
                  setState(() {
                    _selectedSlot = slot['label'];
                    _selectedStartTime = slot['start'];
                    _selectedEndTime = slot['end'];
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isBooked
                        ? const Color(0xFFF0F4F0)
                        : isSelected
                        ? AppColors.primary
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isBooked
                          ? Colors.transparent
                          : isSelected
                          ? AppColors.primary
                          : const Color(0x1F1A7F5A),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        slot['label']!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isBooked
                              ? AppColors.textHint
                              : isSelected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        isBooked ? 'Booked' : '₨${_totalAmount.toInt()}',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: isBooked
                              ? AppColors.textHint
                              : isSelected
                              ? Colors.white70
                              : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _summaryRow('Ground', widget.ground.name),
          _summaryRow(
            'Date',
            '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
          ),
          _summaryRow('Slot', _selectedSlot ?? ''),
          _summaryRow('Duration', '2 Hours'),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F1F15),
                ),
              ),
              Text(
                '₨${_totalAmount.toInt()}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            key,
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F1F15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0x1F1A7F5A))),
      ),
      child: PrimaryButton(
        text: 'Proceed to Payment',
        onPressed: _proceedToPayment,
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _dayName(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }
}