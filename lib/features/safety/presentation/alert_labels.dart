import 'package:flutter/material.dart';
import '../../../core/theme/status_colors.dart';
import '../domain/alert.dart';

String _two(int value) => value.toString().padLeft(2, '0');

String formatAlertDateTime(DateTime instant) {
  final local = instant.toLocal();
  return '${_two(local.day)}/${_two(local.month)}/${local.year} '
      '${_two(local.hour)}:${_two(local.minute)}';
}

String alertTitle(String sensorType) => switch (sensorType) {
  'MOTION' => 'Intrusión detectada',
  'SMOKE' => 'Humo detectado',
  'TEMPERATURE' => 'Temperatura alta',
  'HUMIDITY' => 'Humedad alta',
  'ELECTRICITY' => 'Consumo eléctrico elevado',
  'WATER' => 'Consumo de agua elevado',
  _ => sensorType,
};

IconData alertIcon(String sensorType) => switch (sensorType) {
  'MOTION' => Icons.directions_walk,
  'SMOKE' => Icons.local_fire_department,
  'TEMPERATURE' => Icons.thermostat,
  'HUMIDITY' => Icons.water,
  'ELECTRICITY' => Icons.bolt,
  'WATER' => Icons.water_drop,
  _ => Icons.warning_amber,
};

String alertMeasuredValue(Alert alert) => switch (alert.sensorType) {
  'MOTION' => 'Movimiento detectado',
  'SMOKE' => '${alert.measuredValue.toStringAsFixed(1)} ppm',
  'TEMPERATURE' => '${alert.measuredValue.toStringAsFixed(1)} °C',
  'HUMIDITY' => '${alert.measuredValue.toStringAsFixed(1)} %',
  'ELECTRICITY' => '${alert.measuredValue.toStringAsFixed(2)} kWh',
  'WATER' => '${alert.measuredValue.toStringAsFixed(3)} m³',
  _ => alert.measuredValue.toString(),
};

String alertStatusLabel(AlertStatus status) => switch (status) {
  AlertStatus.active => 'Activa',
  AlertStatus.acknowledged => 'En atención',
  AlertStatus.resolved => 'Resuelta',
};

Color alertStatusColor(BuildContext context, AlertStatus status) {
  final colors =
      Theme.of(context).extension<StatusColors>() ?? StatusColors.light;
  return switch (status) {
    AlertStatus.active => Theme.of(context).colorScheme.error,
    AlertStatus.acknowledged => colors.warning,
    AlertStatus.resolved => colors.success,
  };
}

class AlertStatusChip extends StatelessWidget {
  final AlertStatus status;

  const AlertStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = alertStatusColor(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        alertStatusLabel(status),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
