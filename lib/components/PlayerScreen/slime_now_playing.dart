export 'slime_now_playing_layout.dart';

import 'package:finamp/components/PlayerScreen/player_buttons.dart';
import 'package:finamp/components/PlayerScreen/player_buttons_more.dart';
import 'package:finamp/components/PlayerScreen/progress_slider.dart';
import 'package:finamp/components/favorite_button.dart';
import 'package:finamp/screens/player_screen.dart';
import 'package:finamp/services/queue_service.dart';
import 'package:finamp/theme/slime_interface_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SlimeNowPlayingDetails extends ConsumerWidget {
  const SlimeNowPlayingDetails({super.key, required this.style, required this.controller});
  final SlimeInterfaceStyle style;
  final PlayerHideableController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(QueueService.queueProvider)?.currentTrack;
    if (track == null) return const SizedBox.shrink();
    final rack = style == SlimeInterfaceStyle.rackTerminal;
    final text = Theme.of(context).textTheme;
    final title = Text(
      track.item.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: rack ? TextAlign.start : TextAlign.center,
      style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700, fontFamily: rack ? 'monospace' : 'serif'),
    );
    final artist = Text(
      track.item.artist ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: rack ? TextAlign.start : TextAlign.center,
      style: text.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
    final favorite = FavoriteButton(item: track.baseItem, inPlayer: true);
    final menu = PlayerButtonsMore(
      item: track.baseItem,
      queueItem: track,
      showHiddenPlayerActions: !controller.shouldShow(PlayerHideable.bottomActions),
    );
    if (rack) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, artist]),
              ),
              favorite,
              menu,
            ],
          ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        title,
        const SizedBox(height: 3),
        artist,
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [favorite, menu]),
      ],
    );
  }
}

class SlimeNowPlayingControls extends StatelessWidget {
  const SlimeNowPlayingControls({super.key, required this.style, required this.controller});
  final SlimeInterfaceStyle style;
  final PlayerHideableController controller;

  @override
  Widget build(BuildContext context) {
    final rack = style == SlimeInterfaceStyle.rackTerminal;
    final progress = controller.shouldShow(PlayerHideable.progressSlider) ? const ProgressSlider() : null;
    final transport = PlayerButtons(controller);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (rack && progress != null) progress,
        transport,
        if (!rack && progress != null) ...[const SizedBox(height: 6), progress],
      ],
    );
  }
}
