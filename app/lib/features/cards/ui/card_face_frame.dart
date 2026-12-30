import 'package:flutter/widgets.dart';

/// Sizes a large card face for the room it has. Below 480 px of available
/// width the face fills it; from 480 px up it is 304 px wide, start-aligned,
/// so a wide window does not stretch the face across the page.
class CardFaceFrame extends StatelessWidget {
  const CardFaceFrame({required this.child, super.key});

  final Widget child;

  /// Below this width the face fills its parent.
  static const double fillBelow = 480;

  /// The face's width from [fillBelow] up.
  static const double faceWidth = 304;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth < fillBelow
            ? constraints.maxWidth
            : faceWidth;
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(width: width, child: child),
        );
      },
    );
  }
}
