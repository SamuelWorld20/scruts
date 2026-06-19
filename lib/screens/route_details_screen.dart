import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../constants.dart';
import '../../../firestore_service.dart';
import '../../../models.dart';
import '../../../shared_widgets.dart';

class RouteDetailsScreen extends StatelessWidget {
  const RouteDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)!.settings.arguments as TransitRoute;
    final db = FirestoreService();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text('Select a Bus',
            style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
      ),
      body: Column(
        children: [
          // Route Summary
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(route.origin,
                          style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: 2),
                      Text('Origin',
                          style: GoogleFonts.inter(
                              fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                Column(
                  children: [
                    const Icon(Icons.arrow_forward_rounded,
                        color: AppColors.primary, size: 20),
                    Text('₦${route.fare.toStringAsFixed(0)}',
                        style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary)),
                  ],
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(route.destination,
                          style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: 2),
                      Text('Destination',
                          style: GoogleFonts.inter(
                              fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Available Buses',
                  style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<List<Bus>>(
              stream: db.busesForRouteStream(route.routeId),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final buses = snap.data ?? [];
                if (buses.isEmpty) {
                  return const EmptyState(
                    icon: Icons.directions_bus_outlined,
                    title: 'No buses assigned',
                    subtitle: 'No buses are currently assigned to this route.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: buses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _BusCard(bus: buses[i], route: route),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BusCard extends StatelessWidget {
  final Bus bus;
  final TransitRoute route;

  const _BusCard({required this.bus, required this.route});

  @override
  Widget build(BuildContext context) {
    final isFull = bus.availableSeats == 0;
    final percent = bus.capacity > 0
        ? (bus.capacity - bus.availableSeats) / bus.capacity
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isFull
                      ? const Color(0xFFF3F4F6)
                      : const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.directions_bus_rounded,
                    color: isFull ? AppColors.textMuted : AppColors.primary,
                    size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bus.plateNumber.isNotEmpty
                          ? bus.plateNumber
                          : 'BUS-${bus.busId.substring(0, 6).toUpperCase()}',
                      style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text('Capacity: ${bus.capacity} seats',
                        style: GoogleFonts.inter(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              InfoChip(
                label: isFull ? 'Full' : '${bus.availableSeats} left',
                color: isFull
                    ? const Color(0xFFF3F4F6)
                    : const Color(0xFFDCFCE7),
                textColor: isFull
                    ? AppColors.textMuted
                    : AppColors.seatAvailableBorder,
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Occupancy bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Occupancy',
                      style: GoogleFonts.inter(
                          fontSize: 12, color: AppColors.textMuted)),
                  Text('${(percent * 100).toStringAsFixed(0)}%',
                      style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percent,
                  backgroundColor: AppColors.divider,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    percent > 0.8 ? AppColors.danger : AppColors.primary,
                  ),
                  minHeight: 6,
                ),
              ),
            ],
          ),
          if (!isFull) ...[
            const SizedBox(height: 14),
            PrimaryButton(
              label: 'Select Seat',
              icon: Icons.event_seat_rounded,
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.seatSelection,
                arguments: {'bus': bus, 'route': route},
              ),
            ),
          ],
          if (isFull) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textMuted,
                  side: const BorderSide(color: AppColors.divider),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text('Bus is Full',
                    style: GoogleFonts.inter(fontSize: 14, color: AppColors.textMuted)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}