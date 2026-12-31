import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

/// The page frame for a route pushed on top of a shell branch (`/tools/
/// frame-log`, `/tools/update`, `/slots/:index`, and the rest).
///
/// The shell has no app bar (spec 7.2), so a pushed route gets its own title
/// row from [SpectraPage], with a back button in its leading slot. That
/// button is Flutter's [BackButton] (`Navigator.maybePop`), not go_router's
/// `context.pop()`: `context.pop()` pops imperatively and skips `PopScope`,
/// so the card editor's unsaved-changes guard would never see the tap.
/// `maybePop` consults the guard and pops the same branch navigator.
///
/// This lives in `core/` because a feature may not import another feature's
/// internals (spec 8.4).
class SubPageScaffold extends StatelessWidget {
  const SubPageScaffold({
    required this.title,
    required this.children,
    this.actions = const <Widget>[],
    this.maxContentWidth = 640,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final List<Widget> actions;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    return SpectraPage(
      title: title,
      leading: const BackButton(),
      actions: actions,
      maxContentWidth: maxContentWidth,
      children: children,
    );
  }
}
