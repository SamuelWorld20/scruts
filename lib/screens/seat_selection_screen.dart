import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../constants.dart';
import '../../../firestore_service.dart';
import '../../../auth_provider.dart';
import '../../../models.dart';
import '../../../shared_widgets.dart';

class SeatSelectionScreen extends StatefulWidget {
  const SeatSelectionScreen({super.key});

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final FirestoreService _db = FirestoreService();
  int? _selectedSeat;
  List<int> _bookedSeats = [];
  bool _loadingSeats = true;
  bool _booking = false;

  late Bus _bus;
  late TransitRoute _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    _bus = args['bus'] as Bus;
    _route = args['route'] as TransitRoute;
    _loadBookedSeats();
  }

  Future<void> _loadBookedSeats() async {
    setState(() => _loadingSeats = true);
    _bookedSeats = await _db.getBookedSeats(_bus.busId);
    setState(() => _loadingSeats = false);
  }

  Future<void> _confirmBooking() async {
    if (_selectedSeat == null) return;
    final auth = context.read<AuthProvider>();
    final user = auth.user!;

    setState(() => _booking = true);
    try {
      final booking = await _db.bookSeat(
        userId: user.uid,
        userName: user.name,
        busId: _bus.busId,
        routeId: _route.routeId,
        seatNumber: _selectedSeat!,
        origin: _route.origin,
        destination: _route.destination,
        fare: _route.fare,
        plateNumber: _bus.plateNumber,
      );
      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.bookingConfirmation,
          arguments: booking,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
        // Refresh seats in case of double-booking attempt
        await _loadBookedSeats();
        setState(() => _selectedSeat = null);
      }
    } finally {
      if (mounted) setState(() => _booking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text('Choose Your Seat',
            style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
      ),
      body: _loadingSeats
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Route info strip
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.directions_bus_rounded,
                          color: AppColors.primary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        _bus.plateNumber.isNotEmpty
                            ? _bus.plateNumber
                            : 'BUS-${_bus.busId.substring(0, 6).toUpperCase()}',
                        style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 14, color: AppColors.textMuted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${_route.origin} → ${_route.destination}',
                          style: GoogleFonts.inter(
                              fontSize: 12, color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                // Legend
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _LegendItem(color: AppColors.seatAvailable, label: 'Available'),
                      SizedBox(width: 16),
                      _LegendItem(color: AppColors.seatSelected, label: 'Selected', isLight: false),
                      SizedBox(width: 16),
                      _LegendItem(color: AppColors.seatBooked, label: 'Booked'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Bus front indicator
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.drive_eta_rounded,
                            color: AppColors.primary, size: 16),
                        const SizedBox(width: 6),
                        Text('Front of Bus',
                            style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primary)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Seat Grid
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _SeatGrid(
                      capacity: _bus.capacity,
                      bookedSeats: _bookedSeats,
                      selectedSeat: _selectedSeat,
                      onSeatTap: (seat) {
                        if (!_bookedSeats.contains(seat)) {
                          setState(() => _selectedSeat = seat);
                        }
                      },
                    ),
                  ),
                ),
                // Bottom booking panel
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: AppColors.divider),
                    ),
                  ),
                  child: Column(
                    children: [
                      if (_selectedSeat != null) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Seat ${_selectedSeat!} selected',
                                    style: GoogleFonts.inter(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary)),
                                Text('Fare: ₦${_route.fare.toStringAsFixed(0)}',
                                    style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: AppColors.textSecondary)),
                              ],
                            ),
                            Text('₦${_route.fare.toStringAsFixed(0)}',
                                style: GoogleFonts.inter(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary)),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                      PrimaryButton(
                        label: _selectedSeat == null
                            ? 'Select a seat to continue'
                            : 'Book Seat ${_selectedSeat!}',
                        onPressed: _selectedSeat == null ? null : _confirmBooking,
                        isLoading: _booking,
                        icon: _selectedSeat != null ? Icons.check_circle_outline : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _SeatGrid extends StatelessWidget {
  final int capacity;
  final List<int> bookedSeats;
  final int? selectedSeat;
  final void Function(int) onSeatTap;

  const _SeatGrid({
    required this.capacity,
    required this.bookedSeats,
    required this.selectedSeat,
    required this.onSeatTap,
  });

  @override
  Widget build(BuildContext context) {
    // 4 seats per row (2 + aisle + 2)
    const seatsPerRow = 4;
    final rows = (capacity / seatsPerRow).ceil();

    return Column(
      children: List.generate(rows, (rowIndex) {
        final leftStart = rowIndex * seatsPerRow + 1;
        final rightStart = leftStart + 2;

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              // Row label
              SizedBox(
                width: 24,
                child: Text('${rowIndex + 1}',
                    style: GoogleFonts.inter(
                        fontSize: 11, color: AppColors.textMuted),
                    textAlign: TextAlign.center),
              ),
              const SizedBox(width: 4),
              // Left two seats
              ...List.generate(2, (i) {
                final seatNum = leftStart + i;
                if (seatNum > capacity) return const SizedBox.shrink();
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _SeatTile(
                      number: seatNum,
                      isBooked: bookedSeats.contains(seatNum),
                      isSelected: selectedSeat == seatNum,
                      onTap: () => onSeatTap(seatNum),
                    ),
                  ),
                );
              }),
              // Aisle
              const SizedBox(width: 20),
              // Right two seats
              ...List.generate(2, (i) {
                final seatNum = rightStart + i;
                if (seatNum > capacity) {
                  return const Expanded(child: SizedBox.shrink());
                }
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _SeatTile(
                      number: seatNum,
                      isBooked: bookedSeats.contains(seatNum),
                      isSelected: selectedSeat == seatNum,
                      onTap: () => onSeatTap(seatNum),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      }),
    );
  }
}

class _SeatTile extends StatelessWidget {
  final int number;
  final bool isBooked;
  final bool isSelected;
  final VoidCallback onTap;

  const _SeatTile({
    required this.number,
    required this.isBooked,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color textColor;
    if (isSelected) {
      bg = AppColors.seatSelected;
      border = AppColors.seatSelected;
      textColor = Colors.white;
    } else if (isBooked) {
      bg = AppColors.seatBooked;
      border = AppColors.seatBookedBorder;
      textColor = AppColors.textMuted;
    } else {
      bg = AppColors.seatAvailable;
      border = AppColors.seatAvailableBorder;
      textColor = AppColors.seatAvailableBorder;
    }

    return GestureDetector(
      onTap: isBooked ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 44,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isBooked ? Icons.person_rounded : Icons.event_seat_rounded,
              size: 14,
              color: textColor,
            ),
            const SizedBox(height: 2),
            Text('$number',
                style: GoogleFonts.inter(
                    fontSize: 10, fontWeight: FontWeight.w600, color: textColor)),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool isLight;

  const _LegendItem({
    required this.color,
    required this.label,
    this.isLight = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: isLight ? Border.all(color: AppColors.divider) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}