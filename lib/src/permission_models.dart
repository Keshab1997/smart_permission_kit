import 'package:flutter/material.dart';

/// Standard runtime permissions commonly requested in Flutter apps.
enum SmartPermissionType {
  camera,
  microphone,
  photos,
  notifications,
  storage,
  location,
  contacts,
}

/// Normalized permission state independent of third-party plugin versions.
enum SmartPermissionStatus {
  notDetermined,
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

extension SmartPermissionStatusX on SmartPermissionStatus {
  bool get isGranted => this == SmartPermissionStatus.granted;

  bool get needsSettingsRecovery =>
      this == SmartPermissionStatus.permanentlyDenied ||
      this == SmartPermissionStatus.restricted;
}

/// Icon helper for [SmartPermissionType].
IconData iconForPermissionType(SmartPermissionType type) {
  switch (type) {
    case SmartPermissionType.camera:
      return Icons.photo_camera_outlined;
    case SmartPermissionType.microphone:
      return Icons.mic_none_rounded;
    case SmartPermissionType.photos:
      return Icons.photo_library_outlined;
    case SmartPermissionType.notifications:
      return Icons.notifications_active_outlined;
    case SmartPermissionType.storage:
      return Icons.folder_open_rounded;
    case SmartPermissionType.location:
      return Icons.location_on_outlined;
    case SmartPermissionType.contacts:
      return Icons.contacts_outlined;
  }
}

/// Pluggable OS permission bridge so apps never suffer version conflicts.
abstract class PermissionGateway {
  Future<SmartPermissionStatus> checkStatus(SmartPermissionType type);

  Future<SmartPermissionStatus> requestPermission(SmartPermissionType type);

  Future<bool> openAppSettings();
}

/// 1-line callback adapter for wiring `permission_handler` or platform channels.
class CallbackPermissionGateway implements PermissionGateway {
  const CallbackPermissionGateway({
    required this.onCheckStatus,
    required this.onRequestPermission,
    required this.onOpenAppSettings,
  });

  final Future<SmartPermissionStatus> Function(SmartPermissionType type)
      onCheckStatus;
  final Future<SmartPermissionStatus> Function(SmartPermissionType type)
      onRequestPermission;
  final Future<bool> Function() onOpenAppSettings;

  @override
  Future<SmartPermissionStatus> checkStatus(SmartPermissionType type) =>
      onCheckStatus(type);

  @override
  Future<SmartPermissionStatus> requestPermission(SmartPermissionType type) =>
      onRequestPermission(type);

  @override
  Future<bool> openAppSettings() => onOpenAppSettings();
}

/// Deterministic in-memory gateway for widget tests, Web previews, and Safe-Boot.
class FakePermissionGateway implements PermissionGateway {
  FakePermissionGateway({
    Map<SmartPermissionType, SmartPermissionStatus>? initialStatuses,
    Map<SmartPermissionType, SmartPermissionStatus>? nextRequestResults,
  })  : _statuses = Map<SmartPermissionType, SmartPermissionStatus>.from(
          initialStatuses ??
              const <SmartPermissionType, SmartPermissionStatus>{},
        ),
        _nextResults = Map<SmartPermissionType, SmartPermissionStatus>.from(
          nextRequestResults ??
              const <SmartPermissionType, SmartPermissionStatus>{},
        );

  final Map<SmartPermissionType, SmartPermissionStatus> _statuses;
  final Map<SmartPermissionType, SmartPermissionStatus> _nextResults;
  int openSettingsCallCount = 0;

  void setStatus(SmartPermissionType type, SmartPermissionStatus status) {
    _statuses[type] = status;
  }

  void setNextRequestResult(
    SmartPermissionType type,
    SmartPermissionStatus status,
  ) {
    _nextResults[type] = status;
  }

  @override
  Future<SmartPermissionStatus> checkStatus(SmartPermissionType type) async {
    return _statuses[type] ?? SmartPermissionStatus.notDetermined;
  }

  @override
  Future<SmartPermissionStatus> requestPermission(
    SmartPermissionType type,
  ) async {
    final result = _nextResults[type] ?? SmartPermissionStatus.granted;
    _statuses[type] = result;
    return result;
  }

  @override
  Future<bool> openAppSettings() async {
    openSettingsCallCount++;
    return true;
  }
}
