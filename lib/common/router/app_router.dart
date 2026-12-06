import 'package:ekrili/core/configs/services/storage/storage_service.dart';
import 'package:ekrili/core/di/service_locator/service_locator.dart';
import 'package:ekrili/features/auth/presentation/providers/auth_shell_check.dart';
import 'package:ekrili/features/auth/presentation/screens/auth_screen.dart';
import 'package:ekrili/features/auth/presentation/screens/login_otp_verification_screen.dart';
import 'package:ekrili/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:ekrili/features/marketplace/presentation/screens/marketplace_home_screen.dart';
import 'package:ekrili/features/marketplace/presentation/screens/marketplace_flow_screens.dart';
import 'package:ekrili/features/home/domain/entity/scooter/scooter.dart';
import 'package:ekrili/features/marketplace/data/marketplace_store.dart';
import 'package:ekrili/features/marketplace/domain/modeles.dart';
import 'package:ekrili/features/marketplace/presentation/screens/mes_reservations_screen.dart';
import 'package:ekrili/features/onboarding/presentation/welcome_screen.dart';
import 'package:ekrili/features/profile/presentation/screens/profile_screen.dart';
import 'package:ekrili/features/ride_history/presentation/screen/ride_history_screen.dart';
import 'package:ekrili/features/rides/data/model/ride_model.dart';
import 'package:ekrili/features/rides/presentation/screens/active_ride_screen.dart';
import 'package:ekrili/features/payment/presentation/screen/ride_payment_screen.dart';
import 'package:ekrili/features/scanner/presentation/screens/qr_scanner.dart';
import 'package:ekrili/features/wallet/presentation/screens/wallet_screen.dart';
import 'package:ekrili/utils/logger.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

export 'package:ekrili/common/extensions/router_auth_extension.dart';

/// Clé de navigation globale utilisée par GoRouter.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class AppPaths {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String auth = '/auth';
  static const String authOtp = 'otp';
  static const String profileSetup = '/auth/profile-setup';
  static const String home = '/home';
  static const String scanner = '/scanner';

  static const String activeRide = '/active-ride';
  static const String rideHistory = '/ride-history';
  static const String wallet = '/wallet';
  static const String profile = '/profile';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String ridePayment = '/ride-payment';
}

class AppRouter {
  static final authNotifier = AuthNotifier(getIt<StorageService>());

  static final router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: AppPaths.splash,
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final isLoggedIn = authNotifier.isAuthenticated;
      final isSplashRoute = state.matchedLocation == AppPaths.splash;
      final isAuthRoute = state.matchedLocation.startsWith('/auth');

      // Initial app load
      if (isSplashRoute) {
        return isLoggedIn ? AppPaths.home : null;
      }

      // Auth flow protection
      if (isLoggedIn && isAuthRoute) return AppPaths.home;
      if (!isLoggedIn && !isAuthRoute) return AppPaths.auth;

      return null;
    },
    routes: [
      GoRoute(
        path: AppPaths.splash,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppPaths.home,
        builder: (context, state) => const MarketplaceHomeScreen(),
      ),
      GoRoute(
        path: MarketplacePaths.listing,
        builder: (context, state) => _avecVehicule(
          state,
          (vehicule) => ListingDetailScreen(vehicule: vehicule),
        ),
      ),
      GoRoute(
        path: MarketplacePaths.booking,
        builder: (context, state) => _avecVehicule(
          state,
          (vehicule) => BookingSlotScreen(vehicule: vehicule),
        ),
      ),
      GoRoute(
        path: MarketplacePaths.bookingSent,
        builder: (context, state) => _avecReservation(
          state,
          (reservation) => BookingSentScreen(reservation: reservation),
        ),
      ),
      GoRoute(
        path: MarketplacePaths.owner,
        builder: (context, state) => const OwnerDashboardScreen(),
      ),
      GoRoute(
        path: MarketplacePaths.handover,
        builder: (context, state) => _avecReservation(
          state,
          (reservation) => VehicleHandoverScreen(reservation: reservation),
        ),
      ),
      GoRoute(
        path: MarketplacePaths.contract,
        builder: (context, state) => _avecReservation(
          state,
          (reservation) => RentalContractScreen(reservation: reservation),
        ),
      ),
      GoRoute(
        path: MarketplacePaths.active,
        builder: (context, state) => _avecReservation(
          state,
          (reservation) => RentalInProgressScreen(reservation: reservation),
        ),
      ),
      GoRoute(
        path: MarketplacePaths.rentalReturn,
        builder: (context, state) => _avecReservation(
          state,
          (reservation) => RentalReturnScreen(reservation: reservation),
        ),
      ),
      GoRoute(
        path: MarketplacePaths.publish,
        builder: (context, state) => const PublishListingScreen(),
      ),
      GoRoute(
        path: MarketplacePaths.reservations,
        builder: (context, state) => const MesReservationsScreen(),
      ),
      GoRoute(
        path: MarketplacePaths.admin,
        builder: (context, state) => const MarketplaceAdminScreen(),
      ),
      GoRoute(
        path: AppPaths.scanner,
        builder: (context, state) => const QRScannerScreen(),
      ),
      GoRoute(
        path: AppPaths.auth,
        builder: (context, state) => const AuthScreen(),
        routes: [
          GoRoute(
            path: 'otp',
            builder: (context, state) {
              final params = state.extra;
              AppLogger.log(
                'OTP Route Params: ${params?.runtimeType}, value: $params',
              );

              // Add null check
              if (params == null) {
                // Handle the case when no params are provided
                return const Scaffold(
                  body: Center(child: Text('Missing verification parameters')),
                );
              }

              // Then cast and continue...
              try {
                final paramsMap = params as Map<String, dynamic>;
                final phoneNumber = paramsMap['phoneNumber']?.toString() ?? '';
                final verificationId = paramsMap['verificationId']?.toString();

                if (phoneNumber.isEmpty) {
                  return const Scaffold(
                    body: Center(
                      child: Text('Invalid verification parameters'),
                    ),
                  );
                }

                return OtpVerificationScreen(
                  phoneNumber: phoneNumber,
                  verificationId: verificationId ?? '',
                );
              } catch (e) {
                AppLogger.error('Error parsing OTP route parameters: $e');
                return Scaffold(body: Center(child: Text('Error: $e')));
              }
            },
          ),
          GoRoute(
            path: 'login-otp',
            builder: (context, state) {
              final params = state.extra;
              if (params is! Map<String, dynamic>) {
                return const Scaffold(
                  body: Center(child: Text('Missing verification parameters')),
                );
              }
              return LoginOtpVerificationScreen(
                phoneNumber: params['phoneNumber'].toString(),
                verificationId: params['verificationId'].toString(),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: AppPaths.activeRide,
        builder: (context, state) => const ActiveRideScreen(),
      ),
      GoRoute(
        path: AppPaths.rideHistory,
        builder: (context, state) => const RideHistoryScreen(),
      ),
      GoRoute(
        path: AppPaths.wallet,
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: AppPaths.profile,
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: AppPaths.ridePayment,
        builder: (context, state) {
          AppLogger.log('Building RidePaymentScreen');
          final ride = state.extra;
          if (ride is! Ride) {
            return const Scaffold(
              body: Center(child: Text('Missing ride information')),
            );
          }
          return RidePaymentScreen(ride: ride);
        },
      ),
    ],
  );

  // Make authNotifier accessible
  static AuthNotifier get getAuthNotifier => authNotifier;
}

/// Les écrans reçoivent l'annonce ou la réservation par `extra`. Après un
/// rechargement de la page web, `extra` est perdu : on affiche alors un
/// message clair au lieu d'un écran cassé.
Widget _avecVehicule(GoRouterState state, Widget Function(Vehicule) ecran) {
  final extra = state.extra;
  if (extra is Vehicule) return ecran(extra);
  if (extra is Scooter) {
    return ecran(MarketplaceStore.instance.vehiculePourScooter(extra));
  }
  return const _MissingListingScreen();
}

Widget _avecReservation(
  GoRouterState state,
  Widget Function(Reservation) ecran,
) {
  final extra = state.extra;
  if (extra is Reservation) return ecran(extra);
  return const _MissingListingScreen();
}

class _MissingListingScreen extends StatelessWidget {
  const _MissingListingScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Cette page a besoin d’une annonce ou d’une réservation.'),
          TextButton(
            onPressed: () => context.go(AppPaths.home),
            child: const Text('Retour à l’accueil'),
          ),
        ],
      ),
    ),
  );
}
