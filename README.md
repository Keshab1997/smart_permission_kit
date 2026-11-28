# `smart_permission_kit`

Play Store Prominent Disclosure rationale sheets, Android permanent-denial App Settings recovery, and pluggable permission gateway for Flutter (`EN` + `বাংলা`):

- **`PermissionGateway`, `CallbackPermissionGateway` & `FakePermissionGateway`**: Zero-version-clash adapter pattern that binds to `permission_handler`, `smart_notify_kit`, or camera/mic plugins in 1 line and runs deterministically in widget tests and Web previews.
- **`SmartPermissionController.ensureGranted(...)`**: Automatically skips prompts when already granted, shows a friendly EN/বাংলা rationale before OS dialogs, tracks repeated denials, and guides users to **App Settings** when permanently blocked.
- **`PermissionRationaleSheet`, `PermissionSettingsRecoverySheet` & `PermissionSettingsTile`**: Material 3 theme-driven UI (`Theme.of(context).colorScheme`).
