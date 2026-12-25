import 'package:finamp/models/finamp_models.dart';
import 'package:finamp/services/finamp_settings_helper.dart';
import 'package:finamp/services/finamp_widget.dart';
import 'package:finamp/theme/slime_interface_style.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

final slimeInterfaceStyleProvider = Provider<SlimeInterfaceStyle>((ref) {
  final id = ref.watch(finampSettingsProvider.select((settings) => settings.requireValue.interfaceStyle));
  return SlimeInterfaceStyle.fromStorage(id);
});

Future<void> setSlimeInterfaceStyle(SlimeInterfaceStyle style) async {
  final settings = FinampSettingsHelper.finampSettings;
  settings.interfaceStyle = style.id;
  await Hive.box<FinampSettings>('FinampSettings').put('FinampSettings', settings);
  await FinampWidget.setInterfaceStyle(style.id);
}
