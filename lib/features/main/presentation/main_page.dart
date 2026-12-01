import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/dependency_injection.dart';
import '../../../core/router/app_routes.dart';
import '../../dashboard_analytics/presentation/dashboard_page.dart';
import '../../iam/domain/role.dart';
import '../../iam/presentation/session_state.dart';
import '../../iam/presentation/session_view_model.dart';
import '../../monitoring/presentation/monitoring_page.dart';
import '../../property_communication/domain/push_message.dart';
import '../../property_communication/domain/push_notifications_repository.dart';
import '../../property_communication/presentation/notifications_page.dart';
import '../../safety/domain/safety_repository.dart';
import '../../safety/presentation/alert_detail_page.dart';
import '../../safety/presentation/alerts_page.dart';
import '../../subscriptions_payments/presentation/subscription_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  final _pushNotifications = getIt<PushNotificationsRepository>();
  final List<StreamSubscription<PushMessage>> _pushSubscriptions = [];

  @override
  void initState() {
    super.initState();
    final session = context.read<SessionViewModel>().state;
    if (session is SessionAuthenticated && session.user.isTenant) {
      _startPushNotifications();
    }
  }

  @override
  void dispose() {
    for (final subscription in _pushSubscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  Future<void> _startPushNotifications() async {
    try {
      await _pushNotifications.enable();
    } catch (_) {
      return;
    }
    _pushSubscriptions
      ..add(_pushNotifications.received.listen(_showPushMessage))
      ..add(_pushNotifications.opened.listen(_openPushMessage));
    final initial = await _pushNotifications.initialMessage();
    if (initial != null) _openPushMessage(initial);
  }

  void _showPushMessage(PushMessage message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('${message.title}\n${message.body}'),
          action: SnackBarAction(
            label: 'Ver',
            onPressed: () => _openPushMessage(message),
          ),
        ),
      );
  }

  Future<void> _openPushMessage(PushMessage message) async {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (message.opensAlert) {
      try {
        final alert = await getIt<SafetyRepository>().getAlert(
          message.referenceId!,
        );
        await navigator.push(
          MaterialPageRoute(builder: (_) => AlertDetailPage(alert: alert)),
        );
        return;
      } catch (_) {}
    }
    await navigator.push(
      MaterialPageRoute(builder: (_) => const NotificationsPage()),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final sessionViewModel = context.read<SessionViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.logout),
        title: const Text('Cerrar sesión'),
        content: const Text('¿Deseas cerrar tu sesión en StorePulse?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;
    try {
      await _pushNotifications.disable();
    } catch (_) {}
    await sessionViewModel.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final role = context.select<SessionViewModel, Role>(
      (viewModel) => switch (viewModel.state) {
        SessionAuthenticated(:final user) => user.role,
        _ => Role.tenant,
      },
    );
    final isAdmin = role == Role.galleryAdministrator;
    final currentRole = role.value;

    final pages = [
      DashboardPage(
        key: ValueKey('dashboard_$currentRole'),
        currentRole: currentRole,
      ),
      MonitoringPage(key: ValueKey('monitoring_$currentRole')),
      AlertsPage(key: ValueKey('alerts_$currentRole'), isAdmin: isAdmin),
      SubscriptionPage(
        key: ValueKey('subscriptions_$currentRole'),
        currentRole: currentRole,
      ),
    ];

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/storepulse_logo.png',
              width: 30,
              height: 30,
              fit: BoxFit.contain,
              semanticLabel: 'Logo de StorePulse',
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'StorePulse IoT',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    isAdmin
                        ? 'Administrador de Galería'
                        : 'Inquilino de Local Comercial',
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (!isAdmin)
            IconButton(
              tooltip: 'Notificaciones',
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsPage()),
              ),
            ),
          IconButton(
            tooltip: 'Mi perfil',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmSignOut(context),
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.analytics_outlined),
            selectedIcon: const Icon(Icons.analytics),
            label: isAdmin ? 'Dashboard Galería' : 'Dashboard Local',
          ),
          const NavigationDestination(
            icon: Icon(Icons.sensors_outlined),
            selectedIcon: Icon(Icons.sensors),
            label: 'Monitoreo',
          ),
          const NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Alertas',
          ),
          NavigationDestination(
            icon: const Icon(Icons.workspace_premium_outlined),
            selectedIcon: const Icon(Icons.workspace_premium),
            label: isAdmin ? 'Suscripción y Pagos' : 'Cobertura IoT',
          ),
        ],
      ),
    );
  }
}
