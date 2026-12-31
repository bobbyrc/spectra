import 'icon.dart';

/// One top-level navigation target. A plain value so routing owns the route
/// table and the shell stays a dumb layout.
final class SpectraDestination {
  const SpectraDestination({required this.label, required this.icon});

  final String label;
  final SpectraGlyph icon;
}
