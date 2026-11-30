import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/safety_repository.dart';
import 'alerts_state.dart';

class AlertsViewModel extends Cubit<AlertsState> {
  final SafetyRepository _safetyRepository;

  AlertsViewModel(this._safetyRepository) : super(AlertsInitial());

  Future<void> load() async {
    final current = state;
    final filter = current is AlertsLoaded ? current.filter : AlertFilter.open;
    emit(AlertsLoading());
    try {
      final alerts = await _safetyRepository.getAlerts();
      emit(AlertsLoaded(alerts: alerts, filter: filter));
    } catch (e) {
      emit(AlertsError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  void showOnly(AlertFilter filter) {
    final current = state;
    if (current is AlertsLoaded) {
      emit(AlertsLoaded(alerts: current.alerts, filter: filter));
    }
  }
}
