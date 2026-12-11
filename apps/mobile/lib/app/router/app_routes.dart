/// Every route path in one place. Widgets use these, never string literals.
abstract final class AppRoutes {
  // Onboarding and auth
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const google = '/welcome/google';
  static const signup = '/signup';
  static const login = '/login';
  static const otp = '/signup/verify';
  static const forgot = '/forgot';
  static const forgotVerify = '/forgot/verify';
  static const forgotNew = '/forgot/new';
  static const location = '/location';
  static const manualAddress = '/location/manual';

  // Bottom-nav tabs
  static const home = '/home';
  static const myRides = '/my-rides';
  static const profile = '/profile';

  // Rider (08–15)
  static const search = '/search';
  static const results = '/results';
  static String ride(String id) => '/ride/$id';
  static String book(String id) => '/ride/$id/book';
  static String booking(String ref) => '/booking/$ref';
  static String trip(String ref) => '/trip/$ref';
  static String rate(String ref) => '/trip/$ref/rate';

  // Driver (D1–D3): parked, not in the router. The customer app comes first.
  static const offer = '/offer';
  static const offerPrice = '/offer/price';
  static const offerPublished = '/offer/published';

  /// Screens reachable while signed out. Signed-in users are redirected away from them.
  static const onboarding = {
    splash,
    welcome,
    google,
    signup,
    login,
    otp,
    forgot,
    forgotVerify,
    forgotNew,
    location,
    manualAddress,
  };
}
