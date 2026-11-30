import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/dependency_injection.dart';
import '../domain/alert.dart';
import 'alert_detail_page.dart';
import 'alert_labels.dart';
import 'alerts_state.dart';
import 'alerts_view_model.dart';

class AlertsPage extends StatelessWidget {
  final bool isAdmin;

  const AlertsPage({super.key, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AlertsViewModel>()..load(),
      child: BlocBuilder<AlertsViewModel, AlertsState>(
        builder: (context, state) {
          if (state is AlertsLoading || state is AlertsInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AlertsError) {
            return _ErrorView(message: state.message);
          }

          final loaded = state as AlertsLoaded;
          final visible = loaded.visible;

          return RefreshIndicator(
            onRefresh: () => context.read<AlertsViewModel>().load(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  isAdmin ? 'Alertas de la galería' : 'Alertas del local',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  loaded.openCount == 0
                      ? 'No tienes alertas abiertas.'
                      : loaded.openCount == 1
                      ? 'Tienes 1 alerta abierta.'
                      : 'Tienes ${loaded.openCount} alertas abiertas.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                SegmentedButton<AlertFilter>(
                  segments: const [
                    ButtonSegment(
                      value: AlertFilter.open,
                      label: Text('Abiertas'),
                      icon: Icon(Icons.notifications_active_outlined),
                    ),
                    ButtonSegment(
                      value: AlertFilter.all,
                      label: Text('Historial'),
                      icon: Icon(Icons.history),
                    ),
                  ],
                  selected: {loaded.filter},
                  onSelectionChanged: (selection) =>
                      context.read<AlertsViewModel>().showOnly(selection.first),
                ),
                const SizedBox(height: 16),
                if (visible.isEmpty)
                  _EmptyView(filter: loaded.filter, isAdmin: isAdmin)
                else
                  for (final alert in visible) ...[
                    _AlertCard(alert: alert),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final Alert alert;

  const _AlertCard({required this.alert});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = alert.isOpen
        ? alertStatusColor(context, alert.status)
        : colorScheme.onSurfaceVariant;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          final viewModel = context.read<AlertsViewModel>();
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AlertDetailPage(alert: alert)),
          );
          await viewModel.load();
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: accent.withValues(alpha: 0.12),
                foregroundColor: accent,
                child: Icon(alertIcon(alert.sensorType)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alertTitle(alert.sensorType),
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (alert.locationName != null) alert.locationName!,
                        formatAlertDateTime(alert.detectedAt),
                      ].join(' · '),
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(alertMeasuredValue(alert), style: textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AlertStatusChip(status: alert.status),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final AlertFilter filter;
  final bool isAdmin;

  const _EmptyView({required this.filter, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(
              Icons.verified_user_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(switch ((filter, isAdmin)) {
                (AlertFilter.open, true) =>
                  'La galería no tiene alertas abiertas.',
                (AlertFilter.open, false) =>
                  'Tu local no tiene alertas abiertas.',
                (AlertFilter.all, true) =>
                  'La galería aún no registra incidentes.',
                (AlertFilter.all, false) =>
                  'Tu local aún no registra incidentes.',
              }),
            ),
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
              onPressed: () => context.read<AlertsViewModel>().load(),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
