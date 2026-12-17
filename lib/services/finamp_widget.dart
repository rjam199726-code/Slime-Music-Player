import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:home_widget/home_widget.dart';
import 'package:path_provider/path_provider.dart';

/// Sends the current track to the Android home screen widget.
class FinampWidget {
  static void start(BaseAudioHandler handler) {
    if (!Platform.isAndroid) return;
    handler.mediaItem.listen((_) => _push(handler));
    handler.playbackState.map((s) => (s.playing, s.shuffleMode, s.repeatMode)).distinct().listen((_) => _push(handler));
    Timer.periodic(const Duration(seconds: 5), (_) {
      if (handler.playbackState.value.playing) _push(handler);
    });
  }

  static Future<void> _push(BaseAudioHandler handler) async {
    try {
      final item = handler.mediaItem.valueOrNull;
      final state = handler.playbackState.value;
      final length = item?.duration?.inMilliseconds ?? 0;
      final played = length > 0 ? (state.position.inMilliseconds * 1000 ~/ length).clamp(0, 1000) : 0;
      final label = item == null ? 'Finamp' : [item.title, item.artist].whereType<String>().join(' · ');
      await HomeWidget.saveWidgetData<String>('title', label);
      await HomeWidget.saveWidgetData<bool>('playing', state.playing);
      await HomeWidget.saveWidgetData<int>('played', played);
      await HomeWidget.saveWidgetData<bool>('shuffle', state.shuffleMode != AudioServiceShuffleMode.none);
      await HomeWidget.saveWidgetData<int>('repeat', switch (state.repeatMode) {
        AudioServiceRepeatMode.none => 0,
        AudioServiceRepeatMode.one => 2,
        _ => 1,
      });
      await HomeWidget.saveWidgetData<String>('art', await _art(item?.artUri));
      await HomeWidget.updateWidget(qualifiedAndroidName: 'com.unicornsonlsd.finamp.FinampWidget');
    } catch (e) {
      print('Widget update failed: $e');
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
