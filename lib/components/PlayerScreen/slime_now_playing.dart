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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rack ? 4 : 24)),
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.all(8),
          side: BorderSide(color: colors.outlineVariant),
          backgroundColor: colors.surfaceContainerLow,
          foregroundColor: colors.onSurface,
        ),
      ),
      child: PlayerButtons(controller, presentation: style),
    );
    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (progress != null) ...[progress, const SizedBox(height: 10)],
        transport,
      ],
    );
    return controls;
  }
}

/// A compact, labeled action for the two player styles.
class SlimePlayerActionButton extends StatelessWidget {
  const SlimePlayerActionButton({
    super.key,
    required this.style,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.onLongPress,
    this.muted = false,
  });

  final SlimeInterfaceStyle style;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final rack = style == SlimeInterfaceStyle.rackTerminal;
    final color = muted ? colors.onSurfaceVariant : colors.onSurface;
    return OutlinedButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        backgroundColor: colors.surfaceContainerLow,
        side: BorderSide(color: colors.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rack ? 4 : 24)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        minimumSize: const Size(0, 44),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontFamily: rack ? 'monospace' : null),
            ),
          ),
        ],
      ),
    );
  }
}

class SlimeNowPlayingHeaderActions extends ConsumerWidget {
  const SlimeNowPlayingHeaderActions({super.key, required this.controller});
  final PlayerHideableController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(QueueService.queueProvider)?.currentTrack;
    if (track == null) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FavoriteButton(item: track.baseItem, inPlayer: true),
        PlayerButtonsMore(
          item: track.baseItem,
          queueItem: track,
          showHiddenPlayerActions: !controller.shouldShow(PlayerHideable.bottomActions),
        ),
      ],
    );
  }
}
