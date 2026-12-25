import 'package:finamp/components/slime_library_navigation.dart';
import 'package:finamp/l10n/app_localizations.dart';
import 'package:finamp/models/finamp_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class NavigationHarness extends StatefulWidget {
  const NavigationHarness({super.key, required this.cassette});
  final bool cassette;

  @override
  State<NavigationHarness> createState() => _NavigationHarnessState();
}

class _NavigationHarnessState extends State<NavigationHarness> with SingleTickerProviderStateMixin {
  static const tabs = [
    ContentType.home,
    ContentType.albums,
    ContentType.genericArtists,
    ContentType.playlists,
    ContentType.genres,
    ContentType.tracks,
  ];
  late final controller = TabController(length: tabs.length, vsync: this);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: widget.cassette
        ? null
        : PreferredSize(
            preferredSize: const Size.fromHeight(42),
            child: SlimeRackNavigation(tabs: tabs, controller: controller),
          ),
    body: TabBarView(
      controller: controller,
      children: [for (final tab in tabs) Center(child: Text(tab.name))],
    ),
    bottomNavigationBar: widget.cassette ? SlimeCassetteNavigation(tabs: tabs, controller: controller) : null,
  );
}

void main() {
  for (final cassette in [false, true]) {
    testWidgets(cassette ? 'cassette navigation selects overflow tabs' : 'rack navigation selects numbered tabs', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: NavigationHarness(cassette: cassette),
        ),
      );
      await tester.pumpAndSettle();
      if (cassette) {
        expect(find.byType(SlimeRackNavigation), findsNothing);
        await tester.tap(find.byIcon(Icons.more_horiz));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tracks'));
      } else {
        expect(find.byType(SlimeCassetteNavigation), findsNothing);
        await tester.tap(find.text('02  ALBUMS'));
      }
      await tester.pumpAndSettle();
      expect(find.text(cassette ? 'tracks' : 'albums'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
