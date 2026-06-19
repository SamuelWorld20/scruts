import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../models.dart';

class FirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  final _uuid = const Uuid();
  
  // ═══════════════════════════════════════════════════════════════════════════
  // ROUTES
  // ═══════════════════════════════════════════════════════════════════════════

  Stream<List<TransitRoute>> routesStream() {
    return _db.collection('routes').snapshots().map((snap) =>
        snap.docs.map((d) => TransitRoute.fromMap(d.id, d.data())).toList());
  }

  Future<List<TransitRoute>> getRoutes() async {
    final snap = await _db.collection('routes').get();
    return snap.docs.map((d) => TransitRoute.fromMap(d.id, d.data())).toList();
  }

  Future<TransitRoute?> getRoute(String routeId) async {
    final doc = await _db.collection('routes').doc(routeId).get();
    if (!doc.exists) return null;
    return TransitRoute.fromMap(doc.id, doc.data()!);
  }

  Future<String> createRoute({
    required String origin,
    required String destination,
    required double fare,
  }) async {
    final id = _uuid.v4();
    final route = TransitRoute(
      routeId: id,
      origin: origin,
      destination: destination,
      fare: fare,
    );
    await _db.collection('routes').doc(id).set(route.toMap());
    return id;
  }

  Future<void> deleteRoute(String routeId) async {
    await _db.collection('routes').doc(routeId).delete();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // BUSES
  // ═══════════════════════════════════════════════════════════════════════════

  Stream<List<Bus>> busesForRouteStream(String routeId) {
    return _db
        .collection('buses')
        .where('routeId', isEqualTo: routeId)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Bus.fromMap(d.id, d.data())).toList());
  }

  Future<List<Bus>> getBusesForRoute(String routeId) async {
    final snap = await _db
        .collection('buses')
        .where('routeId', isEqualTo: routeId)
        .get();
    return snap.docs.map((d) => Bus.fromMap(d.id, d.data())).toList();
  }

  Future<Bus?> getBus(String busId) async {
    final doc = await _db.collection('buses').doc(busId).get();
    if (!doc.exists) return null;
    return Bus.fromMap(doc.id, doc.data()!);
  }

  Future<String> createBus({
    required String routeId,
    required int capacity,
    required String plateNumber,
  }) async {
    final id = _uuid.v4();
    final bus = Bus(
      busId: id,
      routeId: routeId,
      capacity: capacity,
      availableSeats: capacity,
      plateNumber: plateNumber,
    );
    await _db.collection('buses').doc(id).set(bus.toMap());
    return id;
  }

  Future<void> deleteBus(String busId) async {
    await _db.collection('buses').doc(busId).delete();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // BOOKINGS
  // ═══════════════════════════════════════════════════════════════════════════

  /// Returns list of already-booked seat numbers for a given bus
  Future<List<int>> getBookedSeats(String busId) async {
    final snap = await _db
        .collection('bookings')
        .where('busId', isEqualTo: busId)
        .get();
    return snap.docs
        .map((d) => (d.data()['seatNumber'] as num).toInt())
        .toList();
  }

  /// Atomically books a seat using a Firestore transaction
  Future<Booking> bookSeat({
    required String userId,
    required String userName,
    required String busId,
    required String routeId,
    required int seatNumber,
    required String origin,
    required String destination,
    required double fare,
    required String plateNumber,
  }) async {
    final bookingId = _uuid.v4();
    final busRef = _db.collection('buses').doc(busId);
    final bookingRef = _db.collection('bookings').doc(bookingId);

    await _db.runTransaction((txn) async {
      final busSnap = await txn.get(busRef);
      if (!busSnap.exists) throw Exception('Bus not found');

      final bus = Bus.fromMap(busSnap.id, busSnap.data()!);

      // Check seat is still available
      final existingBookings = await _db
          .collection('bookings')
          .where('busId', isEqualTo: busId)
          .where('seatNumber', isEqualTo: seatNumber)
          .get();

      if (existingBookings.docs.isNotEmpty) {
        throw Exception('Seat $seatNumber is already booked. Please choose another.');
      }

      if (bus.availableSeats <= 0) {
        throw Exception('No seats available on this bus.');
      }

      // Decrement available seats
      txn.update(busRef, {'availableSeats': bus.availableSeats - 1});

      // Create booking
      final booking = Booking(
        bookingId: bookingId,
        userId: userId,
        userName: userName,
        routeId: routeId,
        busId: busId,
        seatNumber: seatNumber,
        origin: origin,
        destination: destination,
        fare: fare,
        plateNumber: plateNumber,
      );
      txn.set(bookingRef, booking.toMap());
    });

    // Return the created booking
    final doc = await bookingRef.get();
    return Booking.fromMap(doc.id, doc.data()!);
  }

  Stream<List<Booking>> userBookingsStream(String userId) {
    return _db
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Booking.fromMap(d.id, d.data())).toList());
  }

  Stream<List<Booking>> allBookingsStream() {
    return _db
        .collection('bookings')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Booking.fromMap(d.id, d.data())).toList());
  }
}