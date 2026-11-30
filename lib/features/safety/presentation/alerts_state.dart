import '../domain/alert.dart';

enum AlertFilter { open, all }

sealed class AlertsState {}

class AlertsInitial extends AlertsState {}

class AlertsLoading extends AlertsState {}

class AlertsLoaded extends AlertsState {
  final List<Alert> alerts;
  final AlertFilter filter;

  AlertsLoaded({required this.alerts, required this.filter});

  List<Alert> get visible => filter == AlertFilter.open
      ? alerts.where((alert) => alert.isOpen).toList()
      : alerts;

  int get openCount => alerts.where((alert) => alert.isOpen).length;
}

class AlertsError extends AlertsState {
  final String message;
  AlertsError(this.message);
}
