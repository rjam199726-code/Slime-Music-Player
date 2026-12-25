export 'slime_now_playing_layout.dart';

import 'package:finamp/components/PlayerScreen/player_buttons.dart';
import 'package:finamp/components/PlayerScreen/player_buttons_more.dart';
import 'package:finamp/components/PlayerScreen/progress_slider.dart';
import 'package:finamp/components/PlayerScreen/slime_interface_surfaces.dart';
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
      textAlign: TextAlign.center,
      style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700, fontFamily: rack ? 'monospace' : 'serif'),
    );
    final artist = Text(
      track.item.artist ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: text.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
    final favorite = FavoriteButton(item: track.baseItem, inPlayer: true);
    final menu = PlayerButtonsMore(
      item: track.baseItem,
      queueItem: track,
      showHiddenPlayerActions: !controller.shouldShow(PlayerHideable.bottomActions),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          rack ? 'NOW PLAYING' : 'ON THE DECK',
          style: text.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            letterSpacing: 2,
            fontFamily: rack ? 'monospace' : null,
          ),
        ),
        const SizedBox(height: 5),
        title,
        const SizedBox(height: 3),
        if (track.item.album != null && track.item.album!.isNotEmpty)
          Text(
            '${track.item.artist ?? ''} · ${track.item.album}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          )
        else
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
    final colors = Theme.of(context).colorScheme;
    final transport = IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rack ? 4 : 18)),
          side: BorderSide(color: colors.outlineVariant),
          backgroundColor: colors.surfaceContainerLow,
          foregroundColor: colors.onSurface,
        ),
      ),
      child: PlayerButtons(controller),
    );
    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (rack && progress != null) progress,
        transport,
        if (!rack && progress != null) ...[const SizedBox(height: 10), progress],
      ],
    );
    if (rack) return controls;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [const SlimeTapeReels(), const SizedBox(height: 8), controls],
      ),
    );
  }
}
