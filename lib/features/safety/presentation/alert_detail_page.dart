import 'package:flutter/material.dart';
import '../../../core/di/dependency_injection.dart';
import '../domain/alert.dart';
import '../domain/safety_repository.dart';
import 'alert_labels.dart';

class AlertDetailPage extends StatefulWidget {
  final Alert alert;

  const AlertDetailPage({super.key, required this.alert});

  @override
  State<AlertDetailPage> createState() => _AlertDetailPageState();
}

class _AlertDetailPageState extends State<AlertDetailPage> {
  late Alert _alert = widget.alert;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final alert = await getIt<SafetyRepository>().getAlert(widget.alert.id);
      if (mounted) setState(() => _alert = alert);
    } catch (_) {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = alertStatusColor(context, _alert.status);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del incidente')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: accent.withValues(alpha: 0.12),
                      foregroundColor: accent,
                      child: Icon(alertIcon(_alert.sensorType), size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            alertTitle(_alert.sensorType),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          AlertStatusChip(status: _alert.status),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.store_outlined,
                    label: 'Ubicación',
                    value: _alert.locationName ?? 'Local monitoreado',
                  ),
                  _DetailRow(
                    icon: Icons.speed,
                    label: 'Valor registrado',
                    value: alertMeasuredValue(_alert),
                  ),
                  _DetailRow(
                    icon: Icons.schedule,
                    label: 'Detectada',
                    value: formatAlertDateTime(_alert.detectedAt),
                  ),
                  if (_alert.acknowledgedAt != null)
                    _DetailRow(
                      icon: Icons.support_agent,
                      label: 'Atendida por la administración',
                      value: formatAlertDateTime(_alert.acknowledgedAt!),
                    ),
                  if (_alert.resolvedAt != null)
                    _DetailRow(
                      icon: Icons.task_alt,
                      label: 'Resuelta',
                      value: formatAlertDateTime(_alert.resolvedAt!),
                    ),
                  if (_alert.resolutionNote != null &&
                      _alert.resolutionNote!.isNotEmpty)
                    _DetailRow(
                      icon: Icons.notes,
                      label: 'Nota de resolución',
                      value: _alert.resolutionNote!,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: Theme.of(context).textTheme.labelMedium),
      subtitle: Text(value, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}
