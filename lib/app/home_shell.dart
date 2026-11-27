import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/domain/entities/user.dart';
import '../features/auth/presentation/auth_providers.dart';
import '../features/reports/presentation/report_providers.dart';
import 'router/app_routes.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  List<_TabDestination> _buildTabs(User user) {
    final reportsTitle = switch (user.rol) {
      UserRole.admin => 'Historial general',
      UserRole.tecnico => 'Mi bandeja',
      UserRole.usuario => 'Mis reportes',
    };

    if (user.rol != UserRole.usuario) {
      return [
        _TabDestination(
          branchIndex: 0,
          title: reportsTitle,
          icon: user.rol == UserRole.tecnico
              ? Icons.inbox_outlined
              : Icons.list_alt_outlined,
          selectedIcon: user.rol == UserRole.tecnico
              ? Icons.inbox_rounded
              : Icons.list_alt_rounded,
        ),
        const _TabDestination(
          branchIndex: 2,
          title: 'Mi perfil',
          icon: Icons.person_outline,
          selectedIcon: Icons.person_rounded,
        ),
      ];
    }

    return [
      _TabDestination(
        branchIndex: 0,
        title: reportsTitle,
        icon: Icons.list_alt_outlined,
        selectedIcon: Icons.list_alt_rounded,
      ),
      const _TabDestination(
        branchIndex: 1,
        title: 'Nuevo reporte',
        icon: Icons.add_circle_outline,
        selectedIcon: Icons.add_circle_rounded,
      ),
      const _TabDestination(
        branchIndex: 2,
        title: 'Mi perfil',
        icon: Icons.person_outline,
        selectedIcon: Icons.person_rounded,
      ),
    ];
  }

  Future<void> _openAssistant(BuildContext context, User user) async {
    final result = await context.pushNamed<String>(AppRouteNames.assistant);
    if (result == 'create_report' && user.rol == UserRole.usuario) {
      navigationShell.goBranch(1);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).asData?.value;
    if (user == null) {
      return const SizedBox.shrink();
    }

    final tabs = _buildTabs(user);
    final selectedIndex = tabs.indexWhere(
      (tab) => tab.branchIndex == navigationShell.currentIndex,
    );
    final safeSelectedIndex = selectedIndex < 0 ? 0 : selectedIndex;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tabs[safeSelectedIndex].title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              user.nombre,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Asistente',
            onPressed: () => _openAssistant(context, user),
            icon: const Icon(Icons.support_agent_rounded),
          ),
          if (navigationShell.currentIndex == 0)
            IconButton(
              tooltip: 'Actualizar',
              onPressed: () => ref.invalidate(reportsProvider),
              icon: const Icon(Icons.refresh_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeSelectedIndex,
        onDestinationSelected: (uiIndex) {
          final targetBranch = tabs[uiIndex].branchIndex;
          navigationShell.goBranch(
            targetBranch,
            initialLocation: targetBranch == navigationShell.currentIndex,
          );
        },
        destinations: tabs
            .map(
              (tab) => NavigationDestination(
                icon: Icon(tab.icon),
                selectedIcon: Icon(tab.selectedIcon),
                label: tab.title,
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}

class _TabDestination {
  const _TabDestination({
    required this.branchIndex,
    required this.title,
    required this.icon,
    required this.selectedIcon,
  });

  final int branchIndex;
  final String title;
  final IconData icon;
  final IconData selectedIcon;
}
