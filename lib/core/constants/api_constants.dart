class ApiConstants {
  static const String baseUrl = 'https://ff-2026-backend-819593952150.us-central1.run.app';
  static const String imgBaseUrl = 'https://ff-2026-backend-819593952150.us-central1.run.app/img/';

  // Auth
  static const String login = '/login';
  static const String signup = '/signup';
  static const String verifyOtp = '/verify-otp';
  static const String verifyToken = '/verify-token';

  // User
  static const String profile = '/profile';
  static const String transactions = '/transactions';
  static const String myTournaments = '/my-tournaments';
  static const String withdraw = '/user/withdraw';

  // Tournaments
  static const String tournaments = '/tournaments';
  static String tournamentRegister(String id) => '/tournaments/$id/register';
  static String userRegistration(String id) => '/user/registration/$id';
  static const String banners = '/banners';
  static const String stats = '/stats';

  // Payments
  static const String getRazorpayKey = '/get-razorpay-key';
  static const String createPaymentOrder = '/create-payment-order';
  static const String verifyPayment = '/verify-payment';

  // Admin
  static const String adminLogin = '/admin/login';
  static const String adminVerifyOtp = '/admin/verify-otp';
  static const String adminVerifyToken = '/admin/verify-token';
  static const String adminDashboardStats = '/admin/dashboard-stats';
  static const String adminUsers = '/admin/users';
  static const String adminTournaments = '/admin/tournaments';
  static String adminTournamentRegistrations(String id) => '/admin/tournaments/$id/registrations';
  static String adminTournamentStats(String id) => '/admin/tournaments/$id/stats';
}
