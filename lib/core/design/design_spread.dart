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
  }) => [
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
  }) => math.max(leftEnd, height - (rightFrom - rightTo));

  /// Phone-positioned boxes, stacked as a column in the order the phone has
  /// them, keeping their phone spacing — except a gap wider than [maxGap],
  /// which becomes [gap].
  ///
  /// The phone pins a screen's button near the bottom of a 926 artboard, far
  /// below the form it submits; a wide window is about 660 tall, so that gap
  /// is what puts the button below the fold. Stacking rather than positioning
  /// also means a growing box — an error line, a guide — pushes what follows
  /// down instead of drawing under it.
  ///
  /// Boxes that share a top are one row, side by side at their phone offsets.
  /// Every box needs `left`, `top` and `width`; [stackable] says whether a
  /// list qualifies.
  static Widget restack(
    List<Positioned> boxes, {
    double gap = 32,
    double maxGap = 80,
  }) {
    final sorted = [...boxes]..sort((a, b) => a.top!.compareTo(b.top!));
    final rows = <List<Positioned>>[];
    for (final box in sorted) {
      if (rows.isNotEmpty && rows.last.first.top == box.top) {
        rows.last.add(box);
      } else {
        rows.add([box]);
      }
    }
    final column = <Widget>[];
    double? bottomOfPrevious;
    for (final row in rows) {
      final top = row.first.top!;
      if (bottomOfPrevious != null) {
        final phoneGap = top - bottomOfPrevious;
        column.add(
          SizedBox(
            height: phoneGap.isNaN || phoneGap > maxGap || phoneGap < 0
                ? gap
                : phoneGap,
          ),
        );
      }
      row.sort((a, b) => a.left!.compareTo(b.left!));
      final cells = <Widget>[];
      var x = 20.0;
      for (final box in row) {
        if (box.left! > x) cells.add(SizedBox(width: box.left! - x));
        cells.add(
          SizedBox(width: box.width, height: box.height, child: box.child),
        );
        x = box.left! + box.width!;
      }
      column.add(
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: cells),
      );
      // A box with no height grows with its content, so the phone's gap
      // after it cannot be known; the next gap falls back to [gap].
      final heights = row.map((b) => b.height);
      bottomOfPrevious = heights.any((h) => h == null)
          ? double.nan
          : top + heights.whereType<double>().reduce(math.max);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: column,
    );
  }

  /// Whether [restack] can take these: plain positioned boxes with a left,
  /// a top and a width.
  static bool stackable(List<Widget> boxes) => boxes.every(
    (c) =>
        c is Positioned && c.left != null && c.top != null && c.width != null,
  );

  /// A page under a top bar — the settings pages, premium — as two columns.
  ///
  /// [children] is the phone list unchanged. Its positioned boxes from the
  /// top bar down are split at [splitAt]: those above go down the left column,
  /// the rest down the right, each [restack]ed from [top] so a button lands
  /// under its section rather than at the phone's bottom edge. Everything
  /// else — the top bar, a dialog — keeps its place in the list, so a dialog
  /// still draws over both columns.
  ///
  /// On a window that does not want a spread, or a list [restack] cannot
  /// take, [children] comes back as it was.
  static List<Widget> page(
    BuildContext context,
    List<Widget> children, {
    required double splitAt,
    double top = 147,
  }) {
    if (!wanted(context)) return children;
    // A DesignImage positions itself when it builds, so it is a box too:
    // left as it was it stayed at the phone's coordinates and drew over
    // whatever the restacking put there — Profile's photo over its Name field.
    children = [
      for (final c in children)
        if (c is DesignImage && c.top >= top - 10)
          Positioned(
            left: c.left,
            top: c.top,
            width: c.width,
            height: c.height,
            child: Stack(
              children: [
                DesignImage(
                  asset: c.asset,
                  left: 0,
                  top: 0,
                  width: c.width,
                  height: c.height,
                  opacity: c.opacity,
                ),
              ],
            ),
          )
        else
          c,
    ];
    bool isBox(Widget c) =>
        c is Positioned &&
        c.top != null &&
        c.top! >= top - 10 &&
        c.left != null &&
        c.width != null;
    final boxes = children.where(isBox).cast<Positioned>().toList();
    if (boxes.isEmpty) return children;

    final first = children.indexOf(boxes.first);
    final left = boxes.where((b) => b.top! < splitAt).toList();
    final right = boxes.where((b) => b.top! >= splitAt).toList();
    final others = [
      for (final c in children)
        if (!isBox(c)) c,
    ];
    final before = others.where((c) => children.indexOf(c) < first);
    final after = others.where((c) => children.indexOf(c) > first);
    return [
      ...before,
      if (left.isNotEmpty)
        Positioned(
          left: 20,
          top: top,
          width: column - 40,
          child: restack(left),
        ),
      if (right.isNotEmpty)
        Positioned(
          left: column + 20,
          top: top,
          width: column - 40,
          child: restack(right),
        ),
      ...after,
    ];
  }

  /// The artboard width for [page]: two columns when the window wants them.
  static double pageWidth(BuildContext context) =>
      wanted(context) ? width : DesignCanvas.designWidth;
}
