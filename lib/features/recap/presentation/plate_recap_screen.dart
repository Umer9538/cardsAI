import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/design/app_toast.dart';
import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/photos/meal_photos.dart';
import '../../../core/providers/providers.dart';
import '../../../core/recap/plate_recap.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/l10n.dart';
import '../../onboarding/presentation/widgets/quiz_controls.dart';
import '../../premium/presentation/widgets/premium_widgets.dart';
import 'plate_recap_entry.dart';

/// Plate Recap — a month of the person's own meal photos, as one card they
/// can share. Not in the Figma file; drawn in the onboarding illustrations'
/// language (cream ground, a 2.5pt black outline, a hard offset shadow) so a
/// shared card is recognisably this app's without a logo shouting about it.
///
/// The card is photos and two counts — plates and days — and nothing about
/// calories, weight or a best day; see [PlateRecap] for why.
class PlateRecapScreen extends ConsumerStatefulWidget {
  const PlateRecapScreen({
    super.key,
    required this.month,
    this.recap,
    this.onBack,
  });

  /// Any day in the month to recap.
  final DateTime month;

  /// For tests and previews: the recap to show, instead of reading the diary.
  final PlateRecap? recap;
  final VoidCallback? onBack;

  @override
  ConsumerState<PlateRecapScreen> createState() => _PlateRecapScreenState();
}

class _PlateRecapScreenState extends ConsumerState<PlateRecapScreen> {
  final _card = GlobalKey();
  final _shareButton = GlobalKey();
  late final Future<PlateRecap?> _recap = widget.recap != null
      ? Future.value(widget.recap)
      : _load();
  bool _sharing = false;

  Future<PlateRecap?> _load() async {
    final start = DateTime(widget.month.year, widget.month.month);
    final end = DateTime(widget.month.year, widget.month.month + 1);
    final meals = await ref
        .read(diaryRepositoryProvider)
        .mealsBetween(start, end);
    return PlateRecap.forMonth(meals, start);
  }

  /// The card as an image, through the platform share sheet. The anchor rect
  /// matters on the open iPhone Duo, which presents the sheet as a popover
  /// and needs to know where to point it.
  Future<void> _share(PlateRecap recap) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    // Read before the awaits below: the context is not used across them.
    final shareText = context.l10n.recapShareText(
      recapMonthName(context, recap.month),
    );
    try {
      final boundary =
          _card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final month = PlateRecap.monthName(recap.month);
      final file = File('${dir.path}/carbs-ai-$month.png');
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      final box = _shareButton.currentContext?.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          text: shareText,
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (error) {
      if (mounted) {
        showToast(
          context,
          context.l10n.recapShareFailed,
          tone: ToastTone.error,
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = DesignSpread.wanted(context);
    // The folded Duo and an iPhone SE show about 760 of the artboard: the
    // full-size card and Share below it do not both fit, so those get the
    // compact card with Share directly under it.
    final short = DesignSpread.short(context);
    final compact = wide || short;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: FutureBuilder<PlateRecap?>(
          future: _recap,
          builder: (context, snapshot) {
            final recap = snapshot.data;
            final loading = snapshot.connectionState != ConnectionState.done;
            return DesignCanvas(
              background: AppColors.background,
              width: DesignSpread.pageWidth(context),
              height: wide ? 700 : DesignCanvas.designHeight,
              children: [
                PremiumTopBar(
                  title: context.l10n.recapTitle,
                  onBack: widget.onBack,
                ),
                if (loading)
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 400,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (recap == null)
                  Positioned(
                    left: 20,
                    top: 180,
                    width: 388,
                    child: _Empty(month: widget.month),
                  )
                else ...[
                  // Narrower on a wide window: the photos are square, so the
                  // card's height follows its width, and at the phone's 388
                  // the last row and the wordmark — the part of a shared card
                  // that says where it came from — fell below a display 669
                  // tall.
                  Positioned(
                    left: compact ? (DesignSpread.column - 320) / 2 : 20,
                    top: wide ? 124 : (short ? 112 : 130),
                    width: compact ? 320 : 388,
                    child: RepaintBoundary(
                      key: _card,
                      child: _RecapCard(recap: recap, compact: compact),
                    ),
                  ),
                  Positioned(
                    left: wide ? DesignSpread.column + 20 : 20,
                    top: wide ? 150 : (short ? 662 : 808),
                    width: 388,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (wide) ...[
                          Text(
                            context.l10n.recapHeadline(
                              recapMonthName(context, recap.month),
                            ),
                            style: AppTypography.authTitle(),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            context.l10n.recapBody,
                            style: AppTypography.body(
                              color: AppColors.placeholder,
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                        SizedBox(
                          key: _shareButton,
                          height: 58,
                          child: StickerButton(
                            label: context.l10n.recapShare,
                            accent: AppColors.primary,
                            busy: _sharing,
                            onPressed: () => _share(recap),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The shareable card itself.
class _RecapCard extends StatelessWidget {
  const _RecapCard({required this.recap, this.compact = false});

  final PlateRecap recap;

  /// The narrower card for a wide window: a one-line headline and a tighter
  /// grid, so the whole card — wordmark included — is on the glass.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final month = recapMonthName(context, recap.month);
    return Container(
      decoration: BoxDecoration(
        color: QuizPalette.ground,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: QuizPalette.ink, width: QuizPalette.stroke),
        boxShadow: const [
          BoxShadow(color: QuizPalette.ink, offset: QuizPalette.lift),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.recapCardTitle(month),
            style: compact
                ? AppTypography.cardTitle(color: QuizPalette.ink)
                : AppTypography.authTitle(color: QuizPalette.ink),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.recapCardCounts(recap.plates, recap.days),
            style: AppTypography.body(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 3,
            mainAxisSpacing: compact ? 6 : 8,
            crossAxisSpacing: compact ? 6 : 8,
            shrinkWrap: true,
            // A grid takes the screen's safe-area padding by default, which
            // put a blank band the height of the home indicator inside the
            // card — and inside every shared image.
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final (i, photo) in recap.photos.indexed)
                _Tile(path: photo, tint: _tints[i % _tints.length]),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Carbs ',
                      style: AppTypography.cardTitle(color: QuizPalette.ink),
                    ),
                    TextSpan(
                      text: 'AI',
                      style: AppTypography.cardTitle(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                l10n.recapTagline,
                style: AppTypography.meta(color: AppColors.inkMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The design's accents, behind a photo that has not loaded or is gone.
  static const _tints = [
    AppColors.lilac,
    AppColors.accentGreen,
    AppColors.planYellow,
    AppColors.accentOrange,
  ];
}

class _Tile extends StatelessWidget {
  const _Tile({required this.path, required this.tint});

  final String path;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(color: tint);
    final Widget image;
    if (path.startsWith('http')) {
      image = Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (path.startsWith('assets/')) {
      image = Image.asset(path, fit: BoxFit.cover);
    } else {
      image = Image.file(
        File(MealPhotos.resolve(path)),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: QuizPalette.ink, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(color: tint, child: image),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(context.l10n.recapEmptyTitle, style: AppTypography.cardTitle()),
      const SizedBox(height: 10),
      Text(
        context.l10n.recapEmptyBody(
          PlateRecap.minimumPhotos,
          recapMonthName(context, month),
        ),
        style: AppTypography.body(color: AppColors.placeholder),
      ),
    ],
  );
}
