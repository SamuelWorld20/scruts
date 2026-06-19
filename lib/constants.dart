import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF1A56DB);
  static const primaryDark = Color(0xFF1342B0);
  static const secondary = Color(0xFF0EA5E9);
  static const accent = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
  static const surface = Color(0xFFF8FAFC);
  static const card = Colors.white;
  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);
  static const textMuted = Color(0xFF94A3B8);
  static const divider = Color(0xFFE2E8F0);
  static const seatAvailable = Color(0xFFDCFCE7);
  static const seatAvailableBorder = Color(0xFF16A34A);
  static const seatSelected = Color(0xFF1A56DB);
  static const seatBooked = Color(0xFFE2E8F0);
  static const seatBookedBorder = Color(0xFF94A3B8);
}

class AppStrings {
  static const appName = 'SCRUTS';
  static const tagline = 'Smart Commuter Routing';
  static const loginTitle = 'Welcome back';
  static const registerTitle = 'Create account';
}

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const passengerHome = '/home';
  static const routeDetails = '/route-details';
  static const seatSelection = '/seat-selection';
  static const bookingConfirmation = '/booking-confirmation';
  static const adminDashboard = '/admin';
  static const adminCreateRoute = '/admin/create-route';
  static const adminCreateBus = '/admin/create-bus';
  static const adminBookings = '/admin/bookings';
}