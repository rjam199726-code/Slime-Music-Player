/// Selectable visual styles for Slime Player.
enum SlimeInterfaceStyle {
  rackTerminal('rackTerminal', 'Rack Terminal', 'Compact panels and precise controls'),
  cassetteRoom('cassetteRoom', 'Cassette Room', 'Warm surfaces and a tape-inspired player'),
  slimeFlow('slimeFlow', 'Slime Flow', 'The original flowing interface');

  const SlimeInterfaceStyle(this.id, this.title, this.description);
  final String id;
  final String title;
  final String description;

  static SlimeInterfaceStyle fromStorage(String? value) =>
      values.firstWhere((style) => style.id == value, orElse: () => rackTerminal);

  double get cornerRadius => switch (this) {
    rackTerminal => 4,
    cassetteRoom => 16,
    slimeFlow => 15,
  };
}
