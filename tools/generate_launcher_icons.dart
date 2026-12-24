import 'package:flutter_launcher_icons/config/config.dart';
import 'package:flutter_launcher_icons/logger.dart';
import 'package:flutter_launcher_icons/main.dart';

// The repository also has a notification flavor config. Generate the main
// app explicitly so that flavor discovery does not skip the app icons.
Future<void> main() async {
  final config = Config.loadConfigFromPubSpec('.')!;
  await createIconsFromConfig(config, FLILogger(false), '.');
}
