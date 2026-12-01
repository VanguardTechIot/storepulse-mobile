import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../iam/data/token_manager.dart';
import '../domain/payment.dart';
import '../domain/subscription_repository.dart';
import 'subscription_state.dart';

class SubscriptionViewModel extends Cubit<SubscriptionState>
    with WidgetsBindingObserver {
  final SubscriptionRepository _repository;
  final TokenManager _tokenManager;
  String? _pendingSessionId;

  SubscriptionViewModel(this._repository, this._tokenManager)
    : super(SubscriptionInitial()) {
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _pendingSessionId != null &&
        this.state is! SubscriptionLoading) {
      confirmPendingPayment();
    }
  }

  @override
  Future<void> close() {
    WidgetsBinding.instance.removeObserver(this);
    return super.close();
  }

  Future<void> loadData({int? customGalleryId}) async {
    emit(SubscriptionLoading());
    try {
      final role = await _tokenManager.getRole();
      final galleryId = customGalleryId ?? await _tokenManager.getGalleryId();
      if (customGalleryId != null) {
        await _tokenManager.setGalleryId(customGalleryId);
      }

      final plans = await _repository.getPlans();
      final isGalleryAdmin = role == 'GALLERY_ADMINISTRATOR';
      final subscription = isGalleryAdmin
          ? await _repository.getSubscriptionByGallery(galleryId)
          : null;

      var payments = <Payment>[];
      if (subscription != null) {
        payments = await _repository.getPayments(subscription.id);
      }

      emit(
        SubscriptionLoaded(
          plans: plans,
          currentSubscription: subscription,
          payments: payments,
          activeRole: role,
          galleryId: galleryId,
          awaitingPayment: _pendingSessionId != null,
        ),
      );
    } catch (e) {
      emit(SubscriptionError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> payWithStripe({
    required int galleryId,
    required int monitoredUnitCount,
    required int planId,
    required String billingCycle,
  }) async {
    emit(SubscriptionLoading());
    try {
      final session = await _repository.startCheckout(
        galleryId: galleryId,
        monitoredUnitCount: monitoredUnitCount,
        planId: planId,
        billingCycle: billingCycle,
      );
      _pendingSessionId = session.sessionId;
      final opened = await launchUrl(
        Uri.parse(session.url),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) {
        throw Exception('No se pudo abrir la página de pago de Stripe');
      }
      await loadData(customGalleryId: galleryId);
    } catch (e) {
      emit(SubscriptionError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> confirmPendingPayment() async {
    final sessionId = _pendingSessionId;
    if (sessionId == null) return;
    emit(SubscriptionLoading());
    try {
      await _repository.confirmCheckout(sessionId);
      _pendingSessionId = null;
      await loadData();
    } catch (e) {
      emit(SubscriptionError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> toggleAutoRenewal(
    int subscriptionId,
    bool enableAutoRenewal,
  ) async {
    try {
      await _repository.toggleAutoRenewal(
        subscriptionId: subscriptionId,
        enableAutoRenewal: enableAutoRenewal,
      );
      await loadData();
    } catch (e) {
      emit(SubscriptionError(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
