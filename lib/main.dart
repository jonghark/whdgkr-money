import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:whdgkr/core/theme/app_theme.dart';
import 'package:whdgkr/core/utils/auth_logger.dart';
import 'package:whdgkr/presentation/screens/create_trip_screen.dart';
import 'package:whdgkr/presentation/screens/trip_detail_screen.dart';
import 'package:whdgkr/presentation/screens/settlement_screen.dart';
import 'package:whdgkr/presentation/screens/add_expense_screen.dart';
import 'package:whdgkr/presentation/screens/edit_expense_screen.dart';
import 'package:whdgkr/presentation/screens/friend_list_screen.dart';
import 'package:whdgkr/presentation/screens/friend_form_screen.dart';
import 'package:whdgkr/presentation/screens/debug_screen.dart';
import 'package:whdgkr/presentation/screens/statistics_screen.dart';
import 'package:whdgkr/presentation/screens/admin_screen.dart';
import 'package:whdgkr/presentation/screens/create_room_screen.dart';
import 'package:whdgkr/presentation/screens/join_room_screen.dart';
import 'package:whdgkr/presentation/screens/room_home_screen.dart';
import 'package:whdgkr/presentation/screens/room_detail_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthLogger.init();
  // [BOOT] 관측 신호 - 실행 경로 확인
  debugPrint(
      '[BOOT] main=lib/main.dart, flavor=debug, baseUrl=${_getBaseUrl()}');
  runApp(const ProviderScope(child: MyApp()));
}

String _getBaseUrl() {
  // AppConfig에서 baseUrl 가져오기
  return 'http://localhost:8080/api';
}

final _routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/create-room',
        builder: (context, state) => const CreateRoomScreen(),
      ),
      GoRoute(
        path: '/join-room',
        builder: (context, state) => const JoinRoomScreen(),
      ),
      GoRoute(
        path: '/room/:roomCode',
        builder: (context, state) {
          final roomCode = state.pathParameters['roomCode']!;
          return RoomDetailScreen(roomCode: roomCode);
        },
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const RoomHomeScreen(),
          ),
          GoRoute(
            path: '/friends',
            builder: (context, state) => const FriendListScreen(),
          ),
          if (kDebugMode)
            GoRoute(
              path: '/debug',
              builder: (context, state) => const DebugScreen(),
            ),
        ],
      ),
      GoRoute(
        path: '/create-trip',
        builder: (context, state) => const CreateTripScreen(),
      ),
      GoRoute(
        path: '/trip/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return TripDetailScreen(tripId: id);
        },
      ),
      GoRoute(
        path: '/trip/:id/settlement',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return SettlementScreen(tripId: id);
        },
      ),
      GoRoute(
        path: '/trip/:id/statistics',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return StatisticsScreen(tripId: id);
        },
      ),
      GoRoute(
        path: '/trip/:id/add-expense',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return AddExpenseScreen(tripId: id);
        },
      ),
      GoRoute(
        path: '/trip/:tripId/expense/:expenseId',
        builder: (context, state) {
          final tripId = int.parse(state.pathParameters['tripId']!);
          final expenseId = int.parse(state.pathParameters['expenseId']!);
          return EditExpenseScreen(tripId: tripId, expenseId: expenseId);
        },
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminScreen(),
      ),
      GoRoute(
        path: '/friends/add',
        builder: (context, state) => const FriendFormScreen(),
      ),
      GoRoute(
        path: '/friends/edit/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return FriendFormScreen(friendId: id);
        },
      ),
    ],
  );
});

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    // Room-based system - no authentication check needed
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(_routerProvider);

    return MaterialApp.router(
      title: '여행 정산',
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ko', 'KR'),
        Locale('en', 'US'),
      ],
      locale: const Locale('ko', 'KR'),
    );
  }
}

class MainShell extends ConsumerWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;

    int currentIndex;
    if (location == '/friends') {
      currentIndex = 1;
    } else if (location == '/debug') {
      currentIndex = 2;
    } else {
      currentIndex = 0;
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          if (index == 0) {
            context.go('/');
          } else if (index == 1) {
            context.go('/friends');
          } else if (index == 2 && kDebugMode) {
            context.go('/debug');
          }
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '홈',
          ),
          const NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: '친구',
          ),
          if (kDebugMode)
            NavigationDestination(
              icon: Icon(Icons.developer_mode_outlined,
                  color: Colors.red.shade300),
              selectedIcon: Icon(Icons.developer_mode, color: Colors.red),
              label: '개발',
            ),
        ],
      ),
    );
  }
}
