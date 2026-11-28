import 'package:flutter/material.dart';

import 'permission_controller.dart';
import 'permission_models.dart';
import 'permission_strings.dart';

/// Play Store Prominent Disclosure sheet explaining why a permission is needed.
class PermissionRationaleSheet extends StatelessWidget {
  const PermissionRationaleSheet({
    super.key,
    required this.type,
    this.isBangla = false,
    this.strings,
    this.customTitle,
    this.customRationale,
  });

  final SmartPermissionType type;
  final bool isBangla;
  final PermissionStrings? strings;
  final String? customTitle;
  final String? customRationale;

  static Future<bool> show(
    BuildContext context, {
    required SmartPermissionType type,
    bool isBangla = false,
    PermissionStrings? strings,
    String? customTitle,
    String? customRationale,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => PermissionRationaleSheet(
        type: type,
        isBangla: isBangla,
        strings: strings,
        customTitle: customTitle,
        customRationale: customRationale,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = strings ?? PermissionStrings.of(isBangla: isBangla);
    final permName = s.nameOf(type, isBangla: isBangla);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                iconForPermissionType(type),
                size: 32,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              customTitle ?? permName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              customRationale ?? s.defaultRationaleOf(type, isBangla: isBangla),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.privacyAssurance,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(s.notNowLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(s.continueLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Recovery sheet shown when Android permanently blocks the OS permission prompt.
class PermissionSettingsRecoverySheet extends StatelessWidget {
  const PermissionSettingsRecoverySheet({
    super.key,
    required this.type,
    required this.onOpenSettings,
    this.isBangla = false,
    this.strings,
  });

  final SmartPermissionType type;
  final Future<bool> Function() onOpenSettings;
  final bool isBangla;
  final PermissionStrings? strings;

  static Future<bool> show(
    BuildContext context, {
    required SmartPermissionType type,
    required Future<bool> Function() onOpenSettings,
    bool isBangla = false,
    PermissionStrings? strings,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => PermissionSettingsRecoverySheet(
        type: type,
        onOpenSettings: onOpenSettings,
        isBangla: isBangla,
        strings: strings,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = strings ?? PermissionStrings.of(isBangla: isBangla);
    final permName = s.nameOf(type, isBangla: isBangla);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: scheme.tertiaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.settings_suggest_rounded,
                  size: 32,
                  color: scheme.onTertiaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                '$permName${s.recoveryHeadingSuffix}',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(s.recoveryStep1, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 6),
                  Text(s.recoveryStep2, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 6),
                  Text(
                    '${s.recoveryStep3Prefix}$permName',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () async {
                  final opened = await onOpenSettings();
                  if (context.mounted) {
                    Navigator.of(context).pop(opened);
                  }
                },
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: Text(s.openSettingsLabel),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(s.notNowLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Drop-in Settings list tile displaying live permission state and 1-tap action.
class PermissionSettingsTile extends StatelessWidget {
  const PermissionSettingsTile({
    super.key,
    required this.controller,
    required this.type,
    this.isBangla = false,
    this.strings,
  });

  final SmartPermissionController controller;
  final SmartPermissionType type;
  final bool isBangla;
  final PermissionStrings? strings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = strings ?? PermissionStrings.of(isBangla: isBangla);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final status = controller.statusOf(type);
        final String badgeText;
        final Color badgeBg;
        final Color badgeFg;

        if (status.isGranted) {
          badgeText = s.grantedBadgeLabel;
          badgeBg = scheme.primaryContainer;
          badgeFg = scheme.onPrimaryContainer;
        } else if (status.needsSettingsRecovery) {
          badgeText = s.blockedBadgeLabel;
          badgeBg = scheme.errorContainer;
          badgeFg = scheme.onErrorContainer;
        } else {
          badgeText = s.allowBadgeLabel;
          badgeBg = scheme.secondaryContainer;
          badgeFg = scheme.onSecondaryContainer;
        }

        return ListTile(
          leading: Icon(iconForPermissionType(type)),
          title: Text(s.nameOf(type, isBangla: isBangla)),
          subtitle: Text(
            s.defaultRationaleOf(type, isBangla: isBangla),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badgeText,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: badgeFg,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          onTap: status.isGranted
              ? null
              : () => controller.ensureGranted(
                    context,
                    type,
                    isBangla: isBangla,
                    strings: s,
                  ),
        );
      },
    );
  }
}
