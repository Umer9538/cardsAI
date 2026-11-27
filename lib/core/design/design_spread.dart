import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'design_canvas.dart';

/// A phone artboard laid out as two columns, for windows wider than they are
/// tall — the open iPhone Duo, which gives the app 951x669 with an 84pt status
/// column down the right.
///
/// Every screen here is a 428-wide artboard read top to bottom. Centred on a
/// display like that it is a phone column with empty space on both sides;
/// scaled up to fill the width it is a phone blown up to twice its size, with
/// most of it off the bottom. A spread is the third option: the same pieces,
/// unchanged, flowed into two phone-width columns side by side — the top of
/// the screen on the left, the rest on the right, split at a section boundary
/// the screen chooses so nothing is cut in half. At 856 wide the pair fills the
/// display at almost exactly the scale a phone draws it at.
///
/// The right column is the *same* artboard coordinates, shifted: its children
/// are positioned exactly as on the phone, inside a stack moved left-to-right
/// by one column and up by however far down the phone they started. So no
/// piece is redrawn, re-measured or duplicated, and a change to the phone
/// layout is a change to both.
abstract final class DesignSpread {
  /// One column: the phone artboard's width.
  static const double column = DesignCanvas.designWidth;

  /// The spread's artboard width — two columns, each carrying its own 20pt
  /// margins, so they meet with the phone's own 40pt gutter between them.
  static const double width = column * 2;

  /// Whether this window should get a spread rather than a single column.
  ///
  /// Decided from the window, never the device or its orientation, as Apple's
  /// Duo guidance asks: folding moves the same session between both answers.
  static bool wanted(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final usable = size.width - DesignCanvas.sideInsets(context).horizontal;
    return usable > size.height;
  }

  /// The spread's children.
  ///
  /// [right] holds pieces positioned in phone coordinates from [rightFrom]
  /// down; they are drawn in the second column starting at [rightTo]. Both
  /// column stacks are [height] tall so pieces anywhere down the phone
  /// artboard are laid out.
  static List<Widget> children({
    required List<Widget> left,
    required List<Widget> right,
    required double rightFrom,
    required double rightTo,
    required double height,
  }) =>
      [
        Positioned(
          left: 0,
          top: 0,
          width: column,
          height: height,
          child: Stack(clipBehavior: Clip.none, children: left),
        ),
        Positioned(
          left: column,
          top: rightTo - rightFrom,
          width: column,
          height: height,
          child: Stack(clipBehavior: Clip.none, children: right),
        ),
      ];

  /// The spread's artboard height: whichever column ends lower.
  ///
  /// [leftEnd] is where the left column's content stops, in phone
  /// coordinates; [height] is the phone artboard's full height, which already
  /// carries any clearance the screen owes at the bottom.
  static double heightFor({
    required double leftEnd,
    required double rightFrom,
    required double rightTo,
    required double height,
  }) =>
      math.max(leftEnd, height - (rightFrom - rightTo));
}
