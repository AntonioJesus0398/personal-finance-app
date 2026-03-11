import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mis_finanzas/features/categories/presentation/screens/categories_screen.dart';
import 'package:mis_finanzas/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:mis_finanzas/features/exchange_agents/presentation/screens/exchange_agents_screen.dart';
import 'package:mis_finanzas/features/employers/presentation/screens/employers_screen.dart';
import 'package:mis_finanzas/features/transactions/presentation/screens/transactions_screen.dart';

/// Application route names.
class AppRoutes {
  AppRoutes._();

  static const dashboard = '/';
  static const transactions = '/transactions';
  static const categories = '/categories';
  static const employers = '/employers';
  static const agents = '/agents';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.dashboard,
  routes: [
    ShellRoute(
      builder: (context, state, child) => _AppShell(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: AppRoutes.transactions,
          builder: (context, state) => const TransactionsScreen(),
        ),
        GoRoute(
          path: AppRoutes.categories,
          builder: (context, state) => const CategoriesScreen(),
        ),
        GoRoute(
          path: AppRoutes.employers,
          builder: (context, state) => const EmployersScreen(),
        ),
        GoRoute(
          path: AppRoutes.agents,
          builder: (context, state) => const ExchangeAgentsScreen(),
        ),
      ],
    ),
  ],
);

class _AppShell extends StatelessWidget {
  final Widget child;

  const _AppShell({required this.child});

  int _locationToIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith(AppRoutes.transactions)) return 1;
    if (location.startsWith(AppRoutes.categories)) return 2;
    if (location.startsWith(AppRoutes.employers)) return 3;
    if (location.startsWith(AppRoutes.agents)) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _locationToIndex(context),
            onDestinationSelected: (index) {
              switch (index) {
                case 0:
                  context.go(AppRoutes.dashboard);
                case 1:
                  context.go(AppRoutes.transactions);
                case 2:
                  context.go(AppRoutes.categories);
                case 3:
                  context.go(AppRoutes.employers);
                case 4:
                  context.go(AppRoutes.agents);
              }
            },
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: Text('Resumen'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: Text('Transacciones'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.category_outlined),
                selectedIcon: Icon(Icons.category),
                label: Text('Categorías'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.business_outlined),
                selectedIcon: Icon(Icons.business),
                label: Text('Empleadores'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.currency_exchange_outlined),
                selectedIcon: Icon(Icons.currency_exchange),
                label: Text('Agentes'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}
