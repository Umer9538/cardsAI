import 'package:flutter/material.dart';

import '../../../../core/design/design_canvas.dart';
import '../../../../core/theme/app_colors.dart';

/// A primary action pinned to the viewport above a scrolling canvas.
///
/// Both screens that build a meal — search and scan result — put their button
/// at the artboard's y=832. On a canvas that grows with its content that number
/// is a position in the *scroll*, so the button rides up into the middle of the
/// list; pinning it to the viewport instead is the same move
/// `AppBottomNav` makes.
///
/// The band behind it is the other half. A button pinned over a list with
/// nothing behind it slices whichever row it happens to land on, which reads as
/// a control that has come loose rather than one that is deliberately floating.
/// The gradient rather than a hard edge because the list scrolls under it
/// continuously — a hard line would look like the end of the content, and there
/// is more of it.
class PinnedCta extends StatelessWidget {
  const PinnedCta({super.key, required this.child, this.rightColumn = false});

  /// The button itself, drawn at the artboard's 388 x 50.
  final Widget child;

  /// Centre the button under the right half of the window rather than the
  /// whole of it — for a two-column layout on a wide window, where the list
  /// the button acts on is the right column and a button across the seam
  /// belongs to neither.
  final bool rightColumn;

  /// Artboard y of the button's top edge.
  static const double top = 832;

  /// What the band covers, measured from the bottom of the viewport.
  static const double height = DesignCanvas.designHeight - top + 44;

  /// Room a scrolling canvas owes beneath its content so the last row can rise
  /// clear of the band rather than stopping behind it.
  static const double clearance = DesignCanvas.designHeight - top + 16;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.background.withValues(alpha: 0),
                      AppColors.background,
                      AppColors.background,
                    ],
                    stops: const [0, 0.42, 1],
                  ),
                ),
              ),
            ),
          ),
          // The band runs edge to edge; the button keeps clear of the side
          // insets so it centres on the canvas above it and, on iPhone Duo,
          // stays out of the status bar column.
          Positioned(
            left:
                DesignCanvas.sideInsets(context).left +
                (rightColumn
                    ? (MediaQuery.sizeOf(context).width -
                              DesignCanvas.sideInsets(context).horizontal) /
                          2
                    : 0),
            right: DesignCanvas.sideInsets(context).right,
            bottom: DesignCanvas.designHeight - top - 50,
            // Scaled with the canvas above it. At a fixed 388 the button was
            // wider than the cards it sits under on any window narrower than
            // the artboard, and on the folded iPhone Duo — 382 beside the
            // status column — it was squeezed flush against the left edge.
            child: Center(
              child: Builder(
                builder: (context) {
                  final insets = DesignCanvas.sideInsets(context);
                  final across =
                      (MediaQuery.sizeOf(context).width - insets.horizontal) /
                      (rightColumn ? 2 : 1);
                  final scale = (across / DesignCanvas.designWidth).clamp(
                    0.0,
                    1.0,
                  );
                  return SizedBox(
                    width: 388 * scale,
                    height: 50 * scale,
                    child: FittedBox(
                      child: SizedBox(width: 388, height: 50, child: child),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
