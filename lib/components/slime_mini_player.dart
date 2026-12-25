import 'package:finamp/components/PlayerScreen/slime_interface_surfaces.dart';
import 'package:finamp/theme/slime_interface_style.dart';
import 'package:flutter/material.dart';

/// The compact deck used by the selected interface.
class SlimeMiniPlayer extends StatelessWidget {
  const SlimeMiniPlayer({
    super.key,
    required this.style,
    required this.artwork,
    required this.title,
    required this.artist,
    required this.play,
    required this.next,
    required this.position,
    required this.duration,
    required this.showProgress,
  });

  final SlimeInterfaceStyle style;
  final Widget artwork;
  final String title;
  final String artist;
  final Widget play;
  final Widget next;
  final Stream<Duration> position;
  final Duration? duration;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final rack = style == SlimeInterfaceStyle.rackTerminal;
    final radius = BorderRadius.circular(rack ? 4 : 18);
    return Material(
      color: colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.outline, width: rack ? 1 : 2),
      ),
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(rack ? 6 : 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(rack ? 2 : 10),
                  child: SizedBox.square(dimension: 52, child: artwork),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        rack ? 'NOW PLAYING' : 'ON THE DECK',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          letterSpacing: 1.5,
                          fontFamily: rack ? 'monospace' : null,
                        ),
                      ),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                play,
                next,
              ],
            ),
            if (!rack) const SlimeTapeReels(),
            if (showProgress)
              StreamBuilder<Duration>(
                stream: position,
                builder: (context, snapshot) {
                  final total = duration?.inMilliseconds ?? 0;
                  final value = total > 0 ? ((snapshot.data?.inMilliseconds ?? 0) / total).clamp(0.0, 1.0) : 0.0;
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: rack ? 3 : 4,
                    backgroundColor: colors.surfaceContainerHighest,
                    color: colors.primary,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
