import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/login_screen.dart';
import '../features/home/home_screen.dart';
import '../features/transactions/transaction_list_screen.dart';
import '../features/transactions/add_transaction_sheet.dart';
import '../features/accounts/accounts_screen.dart';
import '../features/categories/categories_screen.dart';
import '../core/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoading = authState == AuthStatus.loading;
      final isAuthenticated = authState == AuthStatus.authenticated;
      final isLoginPage = state.matchedLocation == '/login';

      if (isLoading) return null;
      if (!isAuthenticated && !isLoginPage) return '/login';
      if (isAuthenticated && isLoginPage) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (_, __) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'transactions',
            builder: (_, __) => const TransactionListScreen(),
          ),
          GoRoute(
            path: 'transactions/add',
            pageBuilder: (_, __) => const NoTransitionPage(
              child: _AddTransactionPage(),
            ),
          ),
          GoRoute(
            path: 'accounts',
            builder: (_, __) => const AccountsScreen(),
          ),
          GoRoute(
            path: 'categories',
            builder: (_, __) => const CategoriesScreen(),
          ),
        ],
      ),
    ],
  );
});

class _AddTransactionPage extends StatelessWidget {
  const _AddTransactionPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        onTap: () => context.pop(),
        child: Container(
          color: Colors.black54,
          alignment: Alignment.bottomCenter,
          child: GestureDetector(
            onTap: () {},
            child: const AddTransactionSheet(),
          ),
        ),
      ),
    );
  }
}
