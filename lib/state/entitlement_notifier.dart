import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:super_simple_accountant/constants.dart';
import 'package:super_simple_accountant/enums.dart';

part 'entitlement_notifier.g.dart';

@Riverpod(keepAlive: true)
class EntitlementNotifier extends _$EntitlementNotifier {
  @override
  Entitlement build() {
    ref.onDispose(() {
      Purchases.removeCustomerInfoUpdateListener(_onCustomerInfoUpdate);
    });

    Purchases.addCustomerInfoUpdateListener(_onCustomerInfoUpdate);
    _fetchInitialEntitlement();

    return Entitlement.standard;
  }

  Future<void> refreshEntitlement() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();

      if (!ref.mounted) return;

      state = _getEntitlementFromInfo(customerInfo);
    } catch (error, stackTrace) {
      debugPrint('Failed to refresh entitlement: $error');

      if (Firebase.apps.isNotEmpty) {
        FirebaseCrashlytics.instance.recordError(error, stackTrace);
      }
    }
  }

  void _fetchInitialEntitlement() {
    refreshEntitlement();
  }

  void _onCustomerInfoUpdate(CustomerInfo info) {
    if (!ref.mounted) return;

    state = _getEntitlementFromInfo(info);
  }

  void setEntitlement(Entitlement entitlement) {
    state = entitlement;
  }

  Entitlement _getEntitlementFromInfo(CustomerInfo info) {
    return info.entitlements.active.containsKey(plusEntitlementId)
        ? Entitlement.plus
        : Entitlement.standard;
  }
}
