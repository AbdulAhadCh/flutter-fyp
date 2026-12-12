import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/life_theme.dart';
import 'core/motion.dart';
import 'screens/debrief_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screens.dart';
import 'screens/scenario_screens.dart';
import 'screens/settings_screen.dart';
import 'sim/sim_screens.dart';
import 'state/app_state.dart';

CustomTransitionPage<void> _lifePage(
  BuildContext context,
  GoRouterState routeState,
  Widget child,
) {
  final location = routeState.matchedLocation;
  final tabRoute = {'/home', '/profile', '/settings'}.contains(location);
  final storyRoute = location == '/story' || location.startsWith('/debrief/');
  final reduceMotion = reduceMotionOf(context);
  final duration = reduceMotion
      ? Duration.zero
      : tabRoute
      ? Motion.fast
      : Motion.medium;

  return CustomTransitionPage<void>(
    key: routeState.pageKey,
    child: child,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Motion.enter,
        reverseCurve: Curves.easeInCubic,
      );
      final fade = FadeTransition(opacity: curved, child: child);

      if (reduceMotion) return fade;
      if (tabRoute) return fade;
      if (storyRoute) {
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            alignment: Alignment.center,
            scale: Tween<double>(begin: 0.97, end: 1).animate(curved),
            child: child,
          ),
        );
      }

      final slide = Tween<Offset>(
        begin: const Offset(0, 0.04),
        end: Offset.zero,
      ).animate(curved);
      return SlideTransition(position: slide, child: fade);
    },
  );
}

class LifeIqApp extends StatefulWidget {
  const LifeIqApp({super.key});

  @override
  State<LifeIqApp> createState() => _LifeIqAppState();
}

class _LifeIqAppState extends State<LifeIqApp> {
  late final GoRouter _router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) =>
            _lifePage(context, state, const SplashScreen()),
      ),
      GoRoute(
        path: '/welcome',
        pageBuilder: (context, state) =>
            _lifePage(context, state, const WelcomeScreen()),
      ),
      GoRoute(
        path: '/auth',
        pageBuilder: (context, state) =>
            _lifePage(context, state, const AuthScreen()),
      ),
      GoRoute(
        path: '/profile-setup',
        pageBuilder: (context, state) =>
            _lifePage(context, state, const ProfileSetupScreen()),
      ),
      GoRoute(
        path: '/home',
        pageBuilder: (context, state) =>
            _lifePage(context, state, const HomeScreen()),
      ),
      GoRoute(
        path: '/profile',
        pageBuilder: (context, state) =>
            _lifePage(context, state, const ProfileScreen()),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) =>
            _lifePage(context, state, const SettingsScreen()),
      ),
      GoRoute(
        path: '/intro/:id',
        pageBuilder: (context, state) => _lifePage(
          context,
          state,
          ScenarioIntroScreen(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/sim/:id',
        redirect: (context, state) =>
            state.pathParameters['id'] == 's3' ? null : '/home',
        pageBuilder: (context, state) =>
            _lifePage(context, state, const SimBriefingScreen()),
      ),
      GoRoute(
        path: '/sim/:id/play',
        redirect: (context, state) =>
            state.pathParameters['id'] == 's3' ? null : '/home',
        pageBuilder: (context, state) =>
            _lifePage(context, state, const SimPlayScreen()),
      ),
      GoRoute(
        path: '/sim/:id/result',
        redirect: (context, state) =>
            state.pathParameters['id'] == 's3' ? null : '/home',
        pageBuilder: (context, state) =>
            _lifePage(context, state, const SimResultScreen()),
      ),
      GoRoute(
        path: '/story',
        pageBuilder: (context, state) =>
            _lifePage(context, state, const SimulationScreen()),
      ),
      GoRoute(
        path: '/debrief/:id/:score',
        pageBuilder: (context, state) => _lifePage(
          context,
          state,
          DebriefScreen(
            id: state.pathParameters['id']!,
            score: int.tryParse(state.pathParameters['score']!) ?? 0,
          ),
        ),
      ),
      GoRoute(
        path: '/paywall',
        pageBuilder: (context, state) =>
            _lifePage(context, state, const PaywallScreen()),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp.router(
      title: 'LifeIQ',
      debugShowCheckedModeBanner: false,
      theme: buildLifeTheme(),
      themeMode: ThemeMode.light,
      locale: state.isUrdu ? const Locale('ur') : const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('ur')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: lifeSystemUiOverlay,
        child: child ?? const SizedBox.shrink(),
      ),
      routerConfig: _router,
    );
  }
}
