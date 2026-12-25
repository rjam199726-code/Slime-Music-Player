import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:audio_service/audio_service.dart';
import 'package:finamp/models/finamp_models.dart';
import 'package:finamp/services/queue_service.dart';
import 'package:finamp/services/finamp_settings_helper.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:get_it/get_it.dart';
import 'package:home_widget/home_widget.dart';
import 'package:path_provider/path_provider.dart';

/// Sends the current track to the Android home screen widget.
class FinampWidget {
  static void start(BaseAudioHandler handler) {
    if (!Platform.isAndroid) return;
    // Check every second, but only redraw the widget when something changed.
    // The widget itself moves the progress bar in between.
    Timer.periodic(const Duration(seconds: 1), (_) => _check(handler));
  }

  static String? _last;
  static int _position = 0;
  static DateTime _savedAt = DateTime.now();
  static bool _busy = false;

  static Future<void> setInterfaceStyle(String style) async {
    if (!Platform.isAndroid) return;
    try {
      await HomeWidget.saveWidgetData<String>('interfaceStyle', style);
      _last = null;
      await HomeWidget.updateWidget(qualifiedAndroidName: 'com.unicornsonlsd.finamp.FinampWidget');
    } catch (e) {
      print('Widget style update failed: $e');
    }
  }

  static Future<void> _check(BaseAudioHandler handler) async {
    if (_busy || !GetIt.instance.isRegistered<QueueService>()) return;
    final queue = GetIt.instance<QueueService>();
    final item = handler.mediaItem.value;
    final state = handler.playbackState.value;
    final settings = FinampSettingsHelper.finampSettings;
    final dark =
        settings.themeMode == ThemeMode.dark ||
        (settings.themeMode == ThemeMode.system && PlatformDispatcher.instance.platformBrightness == Brightness.dark);
    final shuffle = queue.playbackOrder == FinampPlaybackOrder.shuffled;
    final repeat = switch (queue.loopMode) {
      FinampLoopMode.all => 1,
      FinampLoopMode.one => 2,
      _ => 0,
    };
    final signature = [
      item?.id,
      item?.duration,
      item?.artUri,
      state.playing,
      state.speed,
      shuffle,
      repeat,
      settings.interfaceStyle,
      dark,
    ].join('|');
    final now = DateTime.now();
    final position = state.position.inMilliseconds;
    final expected = _position + (state.playing ? now.difference(_savedAt).inMilliseconds * state.speed : 0);
    final seeked = (position - expected).abs() > 1500;
    if (signature == _last && !seeked && now.difference(_savedAt).inSeconds < 15) return;
    _busy = true;
    _last = signature;
    _position = position;
    _savedAt = now;
    try {
      final label = item == null ? 'Slime' : [item.title, item.artist].whereType<String>().join(' · ');
      await HomeWidget.saveWidgetData<String>('title', label);
      await HomeWidget.saveWidgetData<bool>('playing', state.playing);
      await HomeWidget.saveWidgetData<int>('position', position);
      await HomeWidget.saveWidgetData<int>('length', item?.duration?.inMilliseconds ?? 0);
      await HomeWidget.saveWidgetData<int>('savedAt', now.millisecondsSinceEpoch);
      await HomeWidget.saveWidgetData<int>('speed', (state.speed * 1000).round());
      await HomeWidget.saveWidgetData<bool>('shuffle', shuffle);
      await HomeWidget.saveWidgetData<int>('repeat', repeat);
      await HomeWidget.saveWidgetData<String>('interfaceStyle', settings.interfaceStyle);
      await HomeWidget.saveWidgetData<bool>('dark', dark);
      await HomeWidget.saveWidgetData<String>('art', await _art(item?.artUri));
      await HomeWidget.updateWidget(qualifiedAndroidName: 'com.unicornsonlsd.finamp.FinampWidget');
    } catch (e) {
      print('Widget update failed: $e');
    } finally {
      _busy = false;
    }
  }

  static Uri? _lastUrl;
  static String? _lastFile;

  static Future<String?> _art(Uri? uri) async {
    if (uri == null || !uri.scheme.startsWith('http')) return uri?.toString();
    if (uri == _lastUrl) return _lastFile;
    final client = HttpClient();
    try {
      final response = await (await client.getUrl(uri)).close();
      if (response.statusCode != 200) return null;
      final file = File('${(await getApplicationSupportDirectory()).path}/widget_art');
      await response.pipe(file.openWrite());
      _lastUrl = uri;
      return _lastFile = file.uri.toString();
    } finally {
      client.close();
    }
  }
}
