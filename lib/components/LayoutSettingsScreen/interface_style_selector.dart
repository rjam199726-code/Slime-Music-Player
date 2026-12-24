import 'package:finamp/services/slime_interface_style_provider.dart';
import 'package:finamp/theme/slime_interface_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InterfaceStyleSelector extends ConsumerWidget {
  const InterfaceStyleSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(slimeInterfaceStyleProvider);
    return ListTile(
      leading: const Icon(Icons.dashboard_customize_outlined),
      title: const Text('Interface style'),
      subtitle: Text(current.title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: Consumer(
            builder: (context, ref, _) {
              final selected = ref.watch(slimeInterfaceStyleProvider);
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                      child: Text('Interface style', style: Theme.of(context).textTheme.titleLarge),
                    ),
                    for (final style in SlimeInterfaceStyle.values)
                      ListTile(
                        leading: Icon(switch (style) {
                          SlimeInterfaceStyle.rackTerminal => Icons.developer_board_outlined,
                          SlimeInterfaceStyle.cassetteRoom => Icons.album_outlined,
                          SlimeInterfaceStyle.slimeFlow => Icons.waves,
                        }),
                        title: Text(style.title),
                        subtitle: Text(style.description),
                        trailing: selected == style ? const Icon(Icons.check_circle) : null,
                        selected: selected == style,
                        onTap: () async {
                          await setSlimeInterfaceStyle(style);
                          if (context.mounted) Navigator.of(context).pop();
                        },
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
