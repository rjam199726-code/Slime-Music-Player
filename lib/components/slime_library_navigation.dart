import 'package:finamp/screens/tabs_settings_screen.dart';
import 'package:finamp/models/finamp_models.dart';
import 'package:finamp/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

IconData libraryNavigationIcon(ContentType type) => switch (type) {
  ContentType.home => Icons.home_outlined,
  ContentType.albums => Icons.album_outlined,
  ContentType.genericArtists || ContentType.albumArtists || ContentType.performingArtists => Icons.person_outline,
  ContentType.playlists => Icons.queue_music,
  ContentType.genres => Icons.category_outlined,
  ContentType.tracks => Icons.music_note_outlined,
  _ => Icons.library_music_outlined,
};

/// A numbered, horizontally scrollable selector for the terminal interface.
class SlimeRackNavigation extends StatelessWidget {
  const SlimeRackNavigation({super.key, required this.tabs, required this.controller});
  final List<ContentType> tabs;
  final TabController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      height: 42,
      child: Material(
        color: colors.surfaceContainerLow,
        child: TabBar(
          controller: controller,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          labelPadding: const EdgeInsets.symmetric(horizontal: 10),
          labelColor: colors.primary,
          unselectedLabelColor: colors.onSurfaceVariant,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: UnderlineTabIndicator(borderSide: BorderSide(color: colors.primary, width: 2)),
          dividerColor: colors.outlineVariant,
          tabs: [
            for (var i = 0; i < tabs.length; i++)
              Tab(
                height: 40,
                child: GestureDetector(
                  onLongPress: () => Navigator.of(context).pushNamed(TabsSettingsScreen.routeName),
                  child: Text(
                    '${(i + 1).toString().padLeft(2, '0')}  ${tabs[i].toLocalisedString(l10n).toUpperCase()}',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bottom navigation for the cassette interface, with overflow for extra tabs.
class SlimeCassetteNavigation extends StatelessWidget {
  const SlimeCassetteNavigation({super.key, required this.tabs, required this.controller});
  final List<ContentType> tabs;
  final TabController controller;

  Future<void> _showMore(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final index = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (var i = 4; i < tabs.length; i++)
              ListTile(
                leading: Icon(libraryNavigationIcon(tabs[i])),
                title: Text(tabs[i].toLocalisedString(l10n)),
                selected: controller.index == i,
                onTap: () => Navigator.pop(context, i),
              ),
          ],
        ),
      ),
    );
    if (context.mounted && index != null && index < controller.length) controller.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final hasMore = tabs.length > 4;
    final count = hasMore ? 5 : tabs.length;
    return Material(
      color: colors.surfaceContainerLow,
      child: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Divider(height: 1, color: colors.outlineVariant),
              SizedBox(
                height: 60,
                child: Row(
                  children: [
                    for (var i = 0; i < count; i++)
                      Expanded(
                        child: _NavigationButton(
                          icon: hasMore && i == 4 ? Icons.more_horiz : libraryNavigationIcon(tabs[i]),
                          label: hasMore && i == 4
                              ? MaterialLocalizations.of(context).moreButtonTooltip
                              : tabs[i].toLocalisedString(l10n),
                          selected: hasMore && i == 4 ? controller.index >= 4 : controller.index == i,
                          onTap: () {
                            if (hasMore && i == 4) {
                              _showMore(context);
                            } else {
                              controller.animateTo(i);
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationButton extends StatelessWidget {
  const _NavigationButton({required this.icon, required this.label, required this.selected, required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.primary : colors.onSurfaceVariant;
    return Semantics(
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: selected ? colors.primaryContainer : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                  child: Icon(icon, size: 21, color: color),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10, color: color, fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
