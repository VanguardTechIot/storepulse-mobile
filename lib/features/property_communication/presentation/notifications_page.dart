import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/dependency_injection.dart';
import '../../safety/domain/safety_repository.dart';
import '../../safety/presentation/alert_detail_page.dart';
import '../domain/tenant_notification.dart';
import 'notifications_state.dart';
import 'notifications_view_model.dart';

String _two(int value) => value.toString().padLeft(2, '0');

String _formatDateTime(DateTime instant) {
  final local = instant.toLocal();
  return '${_two(local.day)}/${_two(local.month)}/${local.year} '
      '${_two(local.hour)}:${_two(local.minute)}';
}

IconData _notificationIcon(String type) => switch (type) {
  'EMERGENCY_ALERT' => Icons.warning_amber_rounded,
  'INCIDENT' => Icons.report_outlined,
  'UTILITY_BILL_ISSUED' => Icons.receipt_long_outlined,
  'CONVERSATION_STARTED' || 'MESSAGE_RECEIVED' => Icons.forum_outlined,
  'ASSIGNMENT_CREATED' => Icons.storefront_outlined,
  'ANNOUNCEMENT' => Icons.campaign_outlined,
  _ => Icons.notifications_outlined,
};

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<NotificationsViewModel>()..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Notificaciones')),
        body: BlocBuilder<NotificationsViewModel, NotificationsState>(
          builder: (context, state) {
            if (state is NotificationsLoading ||
                state is NotificationsInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is NotificationsError) {
              return _ErrorView(message: state.message);
            }

            final loaded = state as NotificationsLoaded;

            return RefreshIndicator(
              onRefresh: () => context.read<NotificationsViewModel>().load(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    loaded.unreadCount == 0
                        ? 'No tienes notificaciones sin leer.'
                        : loaded.unreadCount == 1
                        ? 'Tienes 1 notificación sin leer.'
                        : 'Tienes ${loaded.unreadCount} notificaciones sin leer.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  if (loaded.notifications.isEmpty)
                    const _EmptyView()
                  else
                    for (final notification in loaded.notifications) ...[
                      _NotificationCard(notification: notification),
                      const SizedBox(height: 10),
                    ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final TenantNotification notification;

  const _NotificationCard({required this.notification});

  Future<void> _open(BuildContext context) async {
    final viewModel = context.read<NotificationsViewModel>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await viewModel.markAsRead(notification);
    final alertId = notification.referenceId;
    if (!notification.isEmergencyAlert || alertId == null) return;
    try {
      final alert = await getIt<SafetyRepository>().getAlert(alertId);
      await navigator.push(
        MaterialPageRoute(builder: (_) => AlertDetailPage(alert: alert)),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el incidente.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = notification.isEmergencyAlert
        ? colorScheme.error
        : colorScheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      color: notification.read ? null : colorScheme.primaryContainer,
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: accent.withValues(alpha: 0.12),
                foregroundColor: accent,
                child: Icon(_notificationIcon(notification.type)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: notification.read
                            ? FontWeight.w500
                            : FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(notification.body, style: textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      _formatDateTime(notification.createdAt),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!notification.read)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 4),
                  child: Icon(Icons.circle, size: 10, color: accent),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(
              Icons.notifications_none,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('Aún no tienes notificaciones.')),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;

  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => context.read<NotificationsViewModel>().load(),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
