import 'package:cloud_firestore/cloud_firestore.dart';

// ─── User Model ───────────────────────────────────────────────────────────────
class AppUser {
  final String uid;
  final String name;
  final String email;
  final String role; // "passenger" | "admin"

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
  });

  bool get isAdmin => role == 'admin';

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        uid: map['uid'] ?? '',
        name: map['name'] ?? '',
        email: map['email'] ?? '',
        role: map['role'] ?? 'passenger',
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'role': role,
      };
}

// ─── Route Model ──────────────────────────────────────────────────────────────
class TransitRoute {
  final String routeId;
  final String origin;
  final String destination;
  final double fare;

  TransitRoute({
    required this.routeId,
    required this.origin,
    required this.destination,
    required this.fare,
  });

  factory TransitRoute.fromMap(String id, Map<String, dynamic> map) =>
      TransitRoute(
        routeId: id,
        origin: map['origin'] ?? '',
        destination: map['destination'] ?? '',
        fare: (map['fare'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toMap() => {
        'routeId': routeId,
        'origin': origin,
        'destination': destination,
        'fare': fare,
      };
}

// ─── Bus Model ────────────────────────────────────────────────────────────────
class Bus {
  final String busId;
  final String routeId;
  final int capacity;
  final int availableSeats;
  final String plateNumber;

  Bus({
    required this.busId,
    required this.routeId,
    required this.capacity,
    required this.availableSeats,
    this.plateNumber = '',
  });

  factory Bus.fromMap(String id, Map<String, dynamic> map) => Bus(
        busId: id,
        routeId: map['routeId'] ?? '',
        capacity: (map['capacity'] as num?)?.toInt() ?? 0,
        availableSeats: (map['availableSeats'] as num?)?.toInt() ?? 0,
        plateNumber: map['plateNumber'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'busId': busId,
        'routeId': routeId,
        'capacity': capacity,
        'availableSeats': availableSeats,
        'plateNumber': plateNumber,
      };
}

// ─── Booking Model ────────────────────────────────────────────────────────────
class Booking {
  final String bookingId;
  final String userId;
  final String userName;
  final String routeId;
  final String busId;
  final int seatNumber;
  final DateTime? timestamp;
  final String origin;
  final String destination;
  final double fare;
  final String plateNumber;

  Booking({
    required this.bookingId,
    required this.userId,
    required this.userName,
    required this.routeId,
    required this.busId,
    required this.seatNumber,
    this.timestamp,
    this.origin = '',
    this.destination = '',
    this.fare = 0,
    this.plateNumber = '',
  });

  factory Booking.fromMap(String id, Map<String, dynamic> map) => Booking(
        bookingId: id,
        userId: map['userId'] ?? '',
        userName: map['userName'] ?? '',
        routeId: map['routeId'] ?? '',
        busId: map['busId'] ?? '',
        seatNumber: (map['seatNumber'] as num?)?.toInt() ?? 0,
        timestamp: (map['timestamp'] as Timestamp?)?.toDate(),
        origin: map['origin'] ?? '',
        destination: map['destination'] ?? '',
        fare: (map['fare'] as num?)?.toDouble() ?? 0.0,
        plateNumber: map['plateNumber'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'bookingId': bookingId,
        'userId': userId,
        'userName': userName,
        'routeId': routeId,
        'busId': busId,
        'seatNumber': seatNumber,
        'timestamp': FieldValue.serverTimestamp(),
        'origin': origin,
        'destination': destination,
        'fare': fare,
        'plateNumber': plateNumber,
      };
}