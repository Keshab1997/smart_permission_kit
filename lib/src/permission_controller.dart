import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'permission_models.dart';
import 'permission_strings.dart';
import 'permission_widgets.dart';

/// Coordinates Play Store rationale sheets, OS permission requests, denial
/// tracking, and App Settings recovery.
class SmartPermissionController extends ChangeNotifier {
  SmartPermissionController({
    PermissionGateway? gateway,
    this.maxSoftDenialsBeforeRecovery = 2,
  }) : _gateway = gateway ?? FakePermissionGateway();

  final PermissionGateway _gateway;
  final int maxSoftDenialsBeforeRecovery;

  SharedPreferences? _prefs;
  final Map<SmartPermissionType, SmartPermissionStatus> _cachedStatuses =
      <SmartPermissionType, SmartPermissionStatus>{};

  SmartPermissionStatus statusOf(SmartPermissionType type) =>
      _cachedStatuses[type] ?? SmartPermissionStatus.notDetermined;

  Future<void> init({
    SharedPreferences? prefs,
    List<SmartPermissionType> preload = const <SmartPermissionType>[],
  }) async {
    _prefs = prefs ?? await SharedPreferences.getInstance();
    for (final type in preload) {
      _cachedStatuses[type] = await _gateway.checkStatus(type);
    }
    notifyListeners();
  }

  String _denialKey(SmartPermissionType type) =>
      'smart_perm_denials_v1_${type.name}';

  int denialCountOf(SmartPermissionType type) =>
      _prefs?.getInt(_denialKey(type)) ?? 0;

  Future<void> _recordResult(
    SmartPermissionType type,
    SmartPermissionStatus status,
  ) async {
    if (status.isGranted) {
      _cachedStatuses[type] = SmartPermissionStatus.granted;
      await _prefs?.remove(_denialKey(type));
      notifyListeners();
      return;
    }

    final nextDenials = denialCountOf(type) + 1;
    await _prefs?.setInt(_denialKey(type), nextDenials);
    if (status == SmartPermissionStatus.denied &&
        nextDenials >= maxSoftDenialsBeforeRecovery) {
      _cachedStatuses[type] = SmartPermissionStatus.permanentlyDenied;
    } else {
      _cachedStatuses[type] = status;
    }
    notifyListeners();
  }

  /// Refreshes the current status of [type] from [PermissionGateway].
  Future<SmartPermissionStatus> refreshStatus(SmartPermissionType type) async {
    final live = await _gateway.checkStatus(type);
    if (live.isGranted) {
      await _prefs?.remove(_denialKey(type));
      _cachedStatuses[type] = live;
    } else if (live == SmartPermissionStatus.denied &&
        denialCountOf(type) >= maxSoftDenialsBeforeRecovery) {
      _cachedStatuses[type] = SmartPermissionStatus.permanentlyDenied;
    } else {
      _cachedStatuses[type] = live;
    }
    notifyListeners();
    return _cachedStatuses[type]!;
  }

  /// Opens the system App Settings page via [PermissionGateway].
  Future<bool> openAppSettings() => _gateway.openAppSettings();

  /// High-level Play-Store-safe helper:
  /// 1. Returns `true` immediately if already granted.
  /// 2. Shows [PermissionSettingsRecoverySheet] if permanently blocked.
  /// 3. Shows [PermissionRationaleSheet] before requesting from OS.
  Future<bool> ensureGranted(
    BuildContext context,
    SmartPermissionType type, {
    bool isBangla = false,
    PermissionStrings? strings,
    String? customTitle,
    String? customRationale,
    bool showRationaleBeforeRequest = true,
  }) async {
    final effectiveStrings =
        strings ?? PermissionStrings.of(isBangla: isBangla);
    final current = await refreshStatus(type);
    if (current.isGranted) return true;

    if (!context.mounted) return false;

    if (current.needsSettingsRecovery) {
      final opened = await PermissionSettingsRecoverySheet.show(
        context,
        type: type,
        isBangla: isBangla,
        strings: effectiveStrings,
        onOpenSettings: openAppSettings,
      );
      if (opened) {
        final afterSettings = await refreshStatus(type);
        return afterSettings.isGranted;
      }
      return false;
    }

    if (showRationaleBeforeRequest) {
      final proceed = await PermissionRationaleSheet.show(
        context,
        type: type,
        isBangla: isBangla,
        strings: effectiveStrings,
        customTitle: customTitle,
        customRationale: customRationale,
      );
      if (!proceed) return false;
    }

    final result = await _gateway.requestPermission(type);
    await _recordResult(type, result);
    if (result.isGranted) return true;

    final updated = statusOf(type);
    if (updated.needsSettingsRecovery && context.mounted) {
      await PermissionSettingsRecoverySheet.show(
        context,
        type: type,
        isBangla: isBangla,
        strings: effectiveStrings,
        onOpenSettings: openAppSettings,
      );
    }
    return false;
  }
}
