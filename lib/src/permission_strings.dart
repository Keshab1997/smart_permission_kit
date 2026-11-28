import 'package:flutter/foundation.dart';

import 'permission_models.dart';

/// Localized Play Store Prominent Disclosure & recovery strings (`en` + `bn`).
@immutable
class PermissionStrings {
  const PermissionStrings({
    required this.continueLabel,
    required this.notNowLabel,
    required this.openSettingsLabel,
    required this.grantedBadgeLabel,
    required this.blockedBadgeLabel,
    required this.allowBadgeLabel,
    required this.recoveryHeadingSuffix,
    required this.recoveryStep1,
    required this.recoveryStep2,
    required this.recoveryStep3Prefix,
    required this.privacyAssurance,
  });

  const PermissionStrings.en()
      : continueLabel = 'Continue',
        notNowLabel = 'Not now',
        openSettingsLabel = 'Open App Settings',
        grantedBadgeLabel = 'Allowed',
        blockedBadgeLabel = 'Blocked',
        allowBadgeLabel = 'Allow',
        recoveryHeadingSuffix = ' permission is turned off',
        recoveryStep1 = '1. Tap "Open App Settings" below.',
        recoveryStep2 = '2. Open "Permissions" on the system screen.',
        recoveryStep3Prefix = '3. Enable ',
        privacyAssurance =
            'Used only when you trigger this feature. You can turn it off anytime in Settings.';

  const PermissionStrings.bn()
      : continueLabel = 'এগিয়ে যান',
        notNowLabel = 'এখন নয়',
        openSettingsLabel = 'অ্যাপ সেটিংস খুলুন',
        grantedBadgeLabel = 'অনুমোদিত',
        blockedBadgeLabel = 'বন্ধ আছে',
        allowBadgeLabel = 'অনুমতি দিন',
        recoveryHeadingSuffix = ' পারমিশন বন্ধ রয়েছে',
        recoveryStep1 = '১. নিচের "অ্যাপ সেটিংস খুলুন" বোতামে ট্যাপ করুন।',
        recoveryStep2 = '২. সিস্টেম পেজ থেকে "Permissions"-এ যান।',
        recoveryStep3Prefix = '৩. চালু করুন: ',
        privacyAssurance =
            'শুধুমাত্র এই সুবিধাটি ব্যবহারের সময়ই এটি কাজ করবে। যেকোনো সময় সেটিংস থেকে বন্ধ করতে পারবেন।';

  factory PermissionStrings.of({required bool isBangla}) =>
      isBangla ? const PermissionStrings.bn() : const PermissionStrings.en();

  final String continueLabel;
  final String notNowLabel;
  final String openSettingsLabel;
  final String grantedBadgeLabel;
  final String blockedBadgeLabel;
  final String allowBadgeLabel;
  final String recoveryHeadingSuffix;
  final String recoveryStep1;
  final String recoveryStep2;
  final String recoveryStep3Prefix;
  final String privacyAssurance;

  String nameOf(SmartPermissionType type, {required bool isBangla}) {
    if (isBangla) {
      switch (type) {
        case SmartPermissionType.camera:
          return 'ক্যামেরা';
        case SmartPermissionType.microphone:
          return 'মাইক্রোফোন';
        case SmartPermissionType.photos:
          return 'ছবি ও গ্যালারি';
        case SmartPermissionType.notifications:
          return 'নোটিফিকেশন';
        case SmartPermissionType.storage:
          return 'ফাইল ও স্টোরেজ';
        case SmartPermissionType.location:
          return 'লোকেশন';
        case SmartPermissionType.contacts:
          return 'কন্টাক্টস';
      }
    }
    switch (type) {
      case SmartPermissionType.camera:
        return 'Camera';
      case SmartPermissionType.microphone:
        return 'Microphone';
      case SmartPermissionType.photos:
        return 'Photos & Media';
      case SmartPermissionType.notifications:
        return 'Notifications';
      case SmartPermissionType.storage:
        return 'Storage';
      case SmartPermissionType.location:
        return 'Location';
      case SmartPermissionType.contacts:
        return 'Contacts';
    }
  }

  String defaultRationaleOf(
    SmartPermissionType type, {
    required bool isBangla,
  }) {
    if (isBangla) {
      switch (type) {
        case SmartPermissionType.camera:
          return 'কাগজপত্র স্ক্যান বা সরাসরি ছবি তোলার জন্য ক্যামেরা ব্যবহারের অনুমতি প্রয়োজন।';
        case SmartPermissionType.microphone:
          return 'ভয়েস টাইপিং ও উচ্চারণ শোনার সুবিধার জন্য মাইক্রোফোন অনুমতি প্রয়োজন।';
        case SmartPermissionType.photos:
          return 'গ্যালারি থেকে ছবি বা ডকুমেন্ট বেছে নেওয়ার জন্য এই অনুমতি প্রয়োজন।';
        case SmartPermissionType.notifications:
          return 'গুরুত্বপূর্ণ রিমাইন্ডার ও সময়মতো অ্যালার্ট পাঠাতে নোটিফিকেশন অনুমতি প্রয়োজন।';
        case SmartPermissionType.storage:
          return 'পিডিএফ রিপোর্ট ও ব্যাকআপ ফাইল সংরক্ষণের জন্য স্টোরেজ অনুমতি প্রয়োজন।';
        case SmartPermissionType.location:
          return 'আপনার কাছাকাছি তথ্য দেখানোর জন্য লোকেশন অনুমতি প্রয়োজন।';
        case SmartPermissionType.contacts:
          return 'দ্রুত নাম ও মোবাইল নম্বর বেছে নেওয়ার জন্য কন্টাক্টস অনুমতি প্রয়োজন।';
      }
    }
    switch (type) {
      case SmartPermissionType.camera:
        return 'Camera access is needed so you can scan documents or capture photos directly inside the app.';
      case SmartPermissionType.microphone:
        return 'Microphone access is needed for voice input and spoken practice.';
      case SmartPermissionType.photos:
        return 'Photo library access lets you pick existing images or receipts for processing.';
      case SmartPermissionType.notifications:
        return 'Notification access lets us send timely reminders and deadline alerts you schedule.';
      case SmartPermissionType.storage:
        return 'Storage access is needed to export PDF reports and encrypted backup files.';
      case SmartPermissionType.location:
        return 'Location access helps surface relevant nearby information.';
      case SmartPermissionType.contacts:
        return 'Contacts access lets you pick saved names and numbers without typing.';
    }
  }
}
