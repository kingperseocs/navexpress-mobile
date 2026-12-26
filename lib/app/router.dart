import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/session_controller.dart';
import '../features/home/presentation/coming_soon_page.dart';
import '../features/home/presentation/home_shell.dart';
import '../features/outbox/presentation/outbox_page.dart';
import '../features/products/presentation/new_product_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/receptions/presentation/reception_page.dart';
import '../features/receptions/presentation/reception_review_page.dart';
import '../features/receptions/presentation/receptions_page.dart';
import '../features/scanner/presentation/scan_page.dart';
import '../features/stock/presentation/stock_page.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const home = '/';
  static const receptions = '/receptions';
  static const transfers = '/transfers';
  static const outbox = '/outbox';
  static const scan = '/scan';
  static const newProduct = '/products/new';
  static const profile = '/profile';

  static String reception(String id) => '$receptions/$id';
  static String receptionReview(String id) => '$receptions/$id/review';
}

final routerProvider = Provider<GoRouter>((ref) {
  // Signing in or out re-runs the redirect; the router itself is kept.
  final sessionChanges = ValueNotifier(0);
  ref.listen(sessionProvider.select((s) => s.session != null), (_, _) => sessionChanges.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: sessionChanges,
    redirect: (context, state) {
      final signedIn = ref.read(sessionProvider).session != null;
      final atLogin = state.matchedLocation == AppRoutes.login;
      if (!signedIn) return atLogin ? null : AppRoutes.login;
      return atLogin ? AppRoutes.home : null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          _tab(AppRoutes.home, const StockPage()),
          _tab(AppRoutes.receptions, const ReceptionsPage()),
          _tab(
            AppRoutes.transfers,
            const ComingSoonPage(
              icon: Icons.local_shipping_outlined,
              title: 'Salidas',
              text: 'Aquí despacharás productos de Almacén-Home a tus puntos de venta.',
            ),
          ),
          _tab(AppRoutes.outbox, const OutboxPage()),
        ],
      ),
      GoRoute(path: AppRoutes.scan, builder: (context, state) => const ScanPage()),
      GoRoute(
        path: AppRoutes.newProduct,
        builder: (context, state) => NewProductPage(barcode: state.uri.queryParameters['code']!),
      ),
      GoRoute(
        path: '${AppRoutes.receptions}/:id',
        builder: (context, state) => ReceptionPage(state.pathParameters['id']!),
      ),
      GoRoute(
        path: '${AppRoutes.receptions}/:id/review',
        builder: (context, state) => ReceptionReviewPage(state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.profile, builder: (context, state) => const ProfilePage()),
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginPage()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    sessionChanges.dispose();
  });
  return router;
});

StatefulShellBranch _tab(String path, Widget page) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => page)],
);
