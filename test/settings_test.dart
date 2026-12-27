import 'package:flutter_test/flutter_test.dart';
import 'package:waterflyiii/settings.dart';

void main() {
  group('SettingsBitmask accountsShowOnlyActive', () {
    test('defaults to off', () {
      final SettingsBitmask mask = SettingsBitmask();
      expect(mask[BoolSettings.accountsShowOnlyActive], isFalse);
    });

    test('can be toggled without affecting other flags', () {
      final SettingsBitmask mask = SettingsBitmask();
      mask[BoolSettings.accountsShowOnlyActive] = true;
      expect(mask[BoolSettings.accountsShowOnlyActive], isTrue);
      expect(mask[BoolSettings.privacyMode], isFalse);
      expect(mask[BoolSettings.billsShowOnlyActive], isFalse);

      mask[BoolSettings.accountsShowOnlyActive] = false;
      expect(mask[BoolSettings.accountsShowOnlyActive], isFalse);
      expect(mask.value, 0);
    });

    test('existing saved bitmask values keep their meaning', () {
      // privacyMode is the flag right before accountsShowOnlyActive;
      // a bitmask saved by an older version must not enable the new flag.
      final SettingsBitmask mask = SettingsBitmask(
        1 << BoolSettings.privacyMode.index,
      );
      expect(mask[BoolSettings.privacyMode], isTrue);
      expect(mask[BoolSettings.accountsShowOnlyActive], isFalse);
    });
  });
}
