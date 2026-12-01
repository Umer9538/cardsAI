import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ads/ads_providers.dart';
import '../../../core/app_config.dart';
import '../../../core/providers/providers.dart';
import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/repositories/repositories.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/l10n.dart';
import '../../auth/presentation/widgets/auth_widgets.dart';
import 'barcode_scanner_view.dart';
import 'camera_session.dart';
import 'widgets/barcode_entry_sheet.dart';
import 'widgets/item_edit_sheet.dart';
import '../../../core/design/app_toast.dart';

/// Capture modes offered above the shutter.
enum ScanMode {
  camera('AI Camera', 'assets/images/app/ic_camera.png'),
  barcode('AI Barcode', 'assets/images/app/ic_barcode.png'),
  gallery('AI Gallery', 'assets/images/app/ic_gallery.png');

  const ScanMode(this.label, this.icon);

  /// The English name; [title] is what is drawn.
  final String label;
  final String icon;

  /// The mode's name in the reader's language.
  String title(AppLocalizations l10n) => switch (this) {
    ScanMode.camera => l10n.scanModeCamera,
    ScanMode.barcode => l10n.scanModeBarcode,
    ScanMode.gallery => l10n.scanModeGallery,
  };
}

/// Where a gallery photo comes from.
///
/// Two entries because no single Android picker covers both. See
/// [ImageCapture.pickFromFiles].
enum PhotoSource { photos, files }

/// Camera capture — Figma frame `31_Scanning` (2002:1093).
///
/// Shows the live camera when there is one. A simulator, a refused permission
/// and a widget test all land in the same place — the artboard's own photograph
/// stands in — so the screen is always renderable and never shows a dead black
/// viewfinder.
class ScanningScreen extends ConsumerStatefulWidget {
  const ScanningScreen({
    super.key,
    this.mode = ScanMode.camera,
    this.onClose,
    this.onCaptured,
    this.onBarcode,
    this.onDescribe,
    this.onSearch,
  });

  /// The mode the screen opens in.
  final ScanMode mode;

  final VoidCallback? onClose;

  /// Fired once an image is in hand: the mode used, the prepared file's path —
  /// null for a mode that produces no image, or when the camera was unavailable
  /// and the design's stand-in is being analysed instead — and the note the
  /// person added, if any.
  final void Function(ScanMode mode, String? imagePath, String? hint)?
  onCaptured;

  /// A barcode was read. Separate from [onCaptured] because it produces a
  /// product code rather than a photo, and needs no shutter press.
  final ValueChanged<String>? onBarcode;

  /// The two paths the design has no room for: describing a meal in words, and
  /// searching the food database.
  final VoidCallback? onDescribe;
  final VoidCallback? onSearch;

  @override
  ConsumerState<ScanningScreen> createState() => _ScanningScreenState();
}

class _ScanningScreenState extends ConsumerState<ScanningScreen> {
  late ScanMode _mode = widget.mode;
  bool _busy = false;

  /// True for the beat between reading a code and leaving for the result.
  ///
  /// A scanner that changes screens the instant it reads gives you nothing to
  /// tell a successful read from a mis-tap. Every supermarket scanner in the
  /// world beeps; this flashes the brackets green and buzzes, then goes.
  bool _confirmed = false;

  Timer? _confirmTimer;

  /// Finger is down on the shutter. Separate from [_busy], which only becomes
  /// true once the capture is under way — the button has to answer the touch
  /// before it answers the camera.
  bool _pressing = false;

  /// What the person told us the photo cannot show.
  ///
  /// `prompt.ts` calls this "the cheapest accuracy win available on a mixed
  /// dish" and treats it as ground truth — the person was there and the camera
  /// was not. It has been threaded through the Worker, the repositories and the
  /// controller since the pipeline was built, and no screen ever offered a way
  /// to type into it.
  ///
  /// It matters because of what the model provably cannot see: oil, butter and
  /// sauce are invisible in a photograph and are exactly where the measured
  /// underestimation comes from.
  String? _hint;

  /// True while one camera package is handing the device to the other.
  ///
  /// Two packages cannot hold the same camera, and neither releases it
  /// synchronously — `CameraController.dispose` and `MobileScannerController`
  /// teardown are both futures. Rendering the incoming preview in the same
  /// frame as the outgoing one means the second open lands while the first is
  /// still closing, and it fails.
  ///
  /// So the handoff is explicit: for one short beat neither camera is on
  /// screen. This is the "switching modes takes a beat" the design notes
  /// mention — it is deliberate, not latency to be optimised away.
  bool _switching = false;

  /// The barcode reader's controller, while one exists.
  ///
  /// Owned by [BarcodeScannerView] — it is created and disposed with that
  /// widget, because two packages cannot hold the camera at once. This is a
  /// borrowed reference, held only so the torch button can reach it, and
  /// nulled the moment the view lets go.
  MobileScannerController? _scanner;

  void _onScannerController(MobileScannerController? controller) {
    // Deferred to after the frame, because both ends of this land inside our
    // own build: the view reports its controller from `initState`, which runs
    // while this widget is still building the Positioned that contains it, and
    // reports null from `dispose`, which runs during the teardown of the same
    // build. Calling setState from either is the "called during build"
    // assertion.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _scanner == controller) return;
      setState(() => _scanner = controller);
    });
  }

  static const Duration _handoff = Duration(milliseconds: 350);

  /// Held so it can be cancelled. A bare `Future.delayed` outlives the widget,
  /// which means a `setState` after dispose in the app and a pending-timer
  /// failure in every test that touches this screen.
  Timer? _handoffTimer;

  /// Whether the "where from" chooser is up.
  ///
  /// Opening it on selecting Gallery, rather than waiting for a shutter press,
  /// is deliberate: the shutter is a *camera* control, and the tile that has
  /// just been tapped reads as having done nothing until something opens.
  bool _choosingSource = false;

  /// Viewfinder window, in artboard coordinates.
  static const double _windowRadius = 32;

  /// Takes the shot, or picks one, and hands the path up.
  ///
  /// A dismissed gallery picker is a cancellation, not a failure: it just puts
  /// the shutter back and leaves the user where they were.
  Future<void> _shutter() async {
    if (_busy) return;
    // The capture itself takes a moment and the screen does not change until it
    // returns, so without this the shutter is the one tap in the app that gives
    // nothing back.
    HapticFeedback.mediumImpact();
    setState(() => _busy = true);

    try {
      // Barcode has no shutter: the reader fires as soon as it sees a code.
      if (_mode == ScanMode.barcode) return;

      // Gallery has no shutter of its own either: it reopens the chooser.
      if (_mode == ScanMode.gallery) {
        setState(() => _choosingSource = true);
        return;
      }

      // A camera that has not finished opening is not a failure, and it is
      // certainly not a reason to analyse the stand-in photograph at the cost
      // of a scan — which is what a shutter tap in the first second used to
      // do.
      // Only where a scan costs something. On the local backend there is no
      // camera in a test or a simulator and the stand-in photograph is the
      // point of that backend.
      final session = ref.read(cameraSessionProvider);
      if (session.isLoading && ref.read(backendProvider) != AppBackend.local) {
        if (!mounted) return;
        showToast(context, context.l10n.scanCameraStarting);
        return;
      }

      final path = await _takePhoto();
      if (!mounted) return;
      widget.onCaptured?.call(_mode, path, _hint);
    } on RepositoryException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(appToast(context.content(e.message), tone: ToastTone.error));
    } catch (error, stack) {
      // A shutter tap that does nothing at all is the worst failure this screen
      // has: there is no message, nothing to retry against, and no way to tell
      // a dead button from a slow one. The tap is fire-and-forget, so anything
      // not converted to a [RepositoryException] below this point would
      // disappear into an unawaited Future — which is exactly what a raw
      // PlatformException out of the compressor does.
      debugPrint('capture failed: $error\n$stack');
      if (!mounted) return;
      showToast(context, context.l10n.scanCaptureFailed, tone: ToastTone.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Switches mode, releasing the photo camera before the barcode reader takes
  /// over.
  ///
  /// Two packages cannot hold the same camera at once. Invalidating the session
  /// disposes our controller; it is rebuilt lazily the next time the photo
  /// preview is watched.
  void _selectMode(ScanMode mode) {
    if (mode == ScanMode.gallery) {
      setState(() {
        _mode = mode;
        _choosingSource = true;
      });
      return;
    }
    if (mode == _mode) return;

    // Either direction across the barcode boundary swaps camera packages.
    final swapsCamera = mode == ScanMode.barcode || _mode == ScanMode.barcode;

    setState(() {
      _mode = mode;
      _choosingSource = false;
      _switching = swapsCamera;
    });

    if (!swapsCamera) return;

    // Dispose ours first. With `_Preview` already off screen there is no
    // watcher left to rebuild it, so this is a real release rather than a
    // release-and-immediately-reopen.
    ref.invalidate(cameraSessionProvider);

    _handoffTimer?.cancel();
    _handoffTimer = Timer(_handoff, () {
      if (mounted) setState(() => _switching = false);
    });
  }

  /// The window the camera was opened for; see [didChangeDependencies].
  Size? _window;

  /// Folding or unfolding an iPhone Duo moves the app to the other display,
  /// and Apple's guidance is that a camera which faced the same way as the
  /// interface now faces the opposite way — the session has to be chosen and
  /// oriented again rather than carried across. With orientation locked, a
  /// change in window size here is a fold, so the camera in use (ours or the
  /// barcode reader) is released and reopened through the same handoff the
  /// barcode switch uses. Never mid-capture, and never on a phone, whose
  /// window does not change size.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final window = MediaQuery.sizeOf(context);
    final before = _window;
    _window = window;
    if (before == null || before == window) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _busy || _mode == ScanMode.gallery) return;
      setState(() => _switching = true);
      if (_mode != ScanMode.barcode) ref.invalidate(cameraSessionProvider);
      _handoffTimer?.cancel();
      _handoffTimer = Timer(_handoff, () {
        if (mounted) setState(() => _switching = false);
      });
    });
  }

  @override
  void dispose() {
    _handoffTimer?.cancel();
    _confirmTimer?.cancel();
    super.dispose();
  }

  /// A code was read. Acknowledge it, then hand over.
  ///
  /// 220ms: long enough to register as confirmation, short enough that nobody
  /// experiences it as the app being slow. The reader has already stopped
  /// itself, so nothing can fire twice in the gap.
  void _onDetected(String code) {
    if (_confirmed) return;
    HapticFeedback.mediumImpact();
    setState(() => _confirmed = true);
    _confirmTimer?.cancel();
    _confirmTimer = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      setState(() => _confirmed = false);
      widget.onBarcode?.call(code);
    });
  }

  /// Picks an image, with our camera released while the picker is open.
  ///
  /// The system picker is another full-screen activity, and Android is much
  /// more willing to destroy ours while it is showing if we are still holding
  /// the camera. When that happens `pickImage` never returns: the shutter stays
  /// busy and the screen stops responding, which is indistinguishable from the
  /// app having hung.
  ///
  /// Same reasoning as the barcode mode switch, and the same cost — the preview
  /// takes a beat to come back if the picker is dismissed.
  Future<void> _pickFrom(PhotoSource source) async {
    setState(() => _choosingSource = false);
    if (_busy) return;
    setState(() => _busy = true);

    ref.invalidate(cameraSessionProvider);
    // Browsing a photo library can easily take longer than the away-time
    // backstop, and coming back with a photo is the middle of a task rather
    // than opening the app.
    ref.read(adsServiceProvider).suppressNextResume();
    try {
      final capture = ref.read(imageCaptureProvider);
      final path = switch (source) {
        PhotoSource.photos => await capture.pickFromGallery(),
        PhotoSource.files => await capture.pickFromFiles(),
      };
      if (!mounted) return;
      // A dismissed picker is a cancellation, not a failure: it just puts the
      // screen back where it was.
      if (path == null) return;
      widget.onCaptured?.call(ScanMode.gallery, path, _hint);
    } on RepositoryException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(appToast(context.content(e.message), tone: ToastTone.error));
    } catch (error, stack) {
      debugPrint('pick failed: $error\n$stack');
      if (!mounted) return;
      showToast(context, context.l10n.scanPickFailed, tone: ToastTone.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Types a barcode instead of reading one.
  Future<void> _enterCode() async {
    final code = await showBarcodeEntrySheet(context);
    if (!mounted || code == null || code.trim().isEmpty) return;
    widget.onBarcode?.call(code.trim());
  }

  /// Collects the note in a modal sheet rather than a field on the canvas.
  ///
  /// The canvas is `DesignFit.cover` and full-bleed; a focused field inside it
  /// would put the keyboard over the shutter with nothing able to scroll out of
  /// the way. A sheet owns its own inset handling and leaves the camera alone.
  Future<void> _editNote() async {
    final note = await showModalBottomSheet<String>(
      context: context,
      // Placed inside the safe area, so on the iPhone Duo the sheet keeps
      // clear of the status column itself and its own SafeArea adds no dead
      // 84pt strip down the right of a sheet nowhere near it.
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _NoteSheet(initial: _hint),
    );
    if (!mounted || note == null) return;
    setState(() => _hint = note.trim().isEmpty ? null : note.trim());
  }

  /// Null when there is no usable camera, which the caller reads as "analyse
  /// the stand-in".
  Future<String?> _takePhoto() async {
    final session = ref.read(cameraSessionProvider);
    if (session.value == null) return null;
    return ref.read(cameraSessionProvider.notifier).capture();
  }

  @override
  Widget build(BuildContext context) {
    final g = DesignSpread.wanted(context)
        ? _ScanGeometry.wide
        : DesignSpread.short(context)
        ? _ScanGeometry.compact
        : _ScanGeometry.tall;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: DesignCanvas(
          background: AppColors.background,
          // Full-bleed preview, and nothing sits at the very bottom edge.
          fit: DesignFit.cover,
          width: g.width,
          height: g.height,
          bleed: g.bleed,
          // The picture runs under the Duo's status column on every layout,
          // as Apple asks of full-bleed content; the controls stay where they
          // are. See DesignCanvas.extendIntoInsets.
          extendIntoInsets: true,
          children: [
            // Not in barcode mode, and this is the whole reason barcode
            // scanning never worked.
            //
            // `_Preview` *watches* `cameraSessionProvider`. Selecting barcode
            // invalidates that provider to hand the camera over — but an
            // invalidated provider with a live watcher is rebuilt immediately,
            // so the photo camera was re-acquired within the same frame it was
            // released and `mobile_scanner` never got a device to open. The
            // release has to be a real release, which means nothing may be
            // watching it.
            if (_mode != ScanMode.barcode && !_switching)
              const Positioned.fill(child: _Preview()),

            // The barcode reader fills the frame exactly as the photo preview
            // does, rather than sitting only inside the window.
            //
            // It has to be *under* the blur layer for that: the cut-out below
            // knocks the window out of the blur, so one full-bleed texture
            // gives a blurred surround and a sharp window. Drawing the scanner
            // above the blur instead — which is where it used to be — left the
            // rest of the screen pure black, because the blur had nothing to
            // blur. Still one texture either way; this is not the two-previews
            // mistake the [_WindowCutout] comment warns about.
            if (_mode == ScanMode.barcode && !_switching)
              Positioned.fill(
                child: BarcodeScannerView(
                  onDetected: _onDetected,
                  onController: _onScannerController,
                ),
              ),

            // Black at 50% over the scrim blur, then the same preview redrawn
            // sharp inside the window so it reads as a cut-out rather than an
            // overlay.
            //
            // Figma reports BACKGROUND_BLUR radius 91. That is not a Skia
            // sigma: radius/2 and radius/3 both smear the plate below the
            // window into a brown wash the artboard does not have. 15 was
            // calibrated against the render and takes that band from 45.7% to
            // 8.7% differing.
            // Blurred everywhere EXCEPT the window, rather than blurred
            // everywhere with a sharp copy of the preview drawn back on top.
            //
            // That copy was a second [_Preview], which meant two CameraPreview
            // widgets driven by one controller — two Texture widgets bound to
            // one texture id. Android does not reliably draw both: where the
            // second one comes up empty the window falls through to the blurred
            // layer beneath it, and the whole screen reads as out of focus.
            //
            // One preview now, and the cut-out is a clip rather than a redraw,
            // which is also what it looks like in the design.
            Positioned.fill(
              child: ClipPath(
                clipper: _WindowCutout(g.window, _windowRadius),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: const ColoredBox(color: Color(0x80000000)),
                ),
              ),
            ),
            // Barcode is a different camera package, so it does get its own
            // view inside the window — ours is released before this appears.
            Positioned.fromRect(
              rect: g.window,
              child: _Viewfinder(
                sweeping: _mode == ScanMode.barcode,
                waking: _switching,
                confirmed: _confirmed,
                wash: _mode != ScanMode.barcode,
              ),
            ),

            // Sits in the 59pt gap the artboard leaves between the viewfinder
            // and the mode sheet. Collapsed to a pill until it has something to
            // say, so the camera stays a camera.
            if (_mode != ScanMode.barcode)
              Positioned.fromRect(
                rect: g.note,
                child: _NoteChip(note: _hint, onTap: _editNote),
              ),

            // Sheet holding the mode tiles and shutter.
            // To the right edge rather than the artboard's: with the canvas
            // carried on under the status column, a sheet that stopped at 428
            // left the picture showing in a strip beside it.
            Positioned(
              left: g.sheet.left,
              top: g.sheet.top,
              right: 0,
              height: g.sheet.height,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: g.sheetColor,
                  borderRadius: g.sheetRadius,
                ),
              ),
            ),

            Positioned(
              left: g.title.dx,
              top: g.title.dy,
              width: 300,
              height: 36,
              child: Text(
                _mode.title(context.l10n),
                style: AppTypography.topBarTitle(),
              ),
            ),
            // The torch, beside the close button, in both camera modes.
            //
            // A barcode is read off a printed label and a plate is
            // photographed wherever it was cooked — both are exactly what a
            // dim kitchen defeats. It is 52 to the left of the close button,
            // the same spacing the header on Home uses between its two.
            //
            // Gallery has no camera of its own, so no light to offer.
            if (_mode == ScanMode.barcode && _scanner != null)
              Positioned(
                left: g.close.dx - 52,
                top: g.close.dy,
                width: 40,
                height: 40,
                child: _ScannerTorch(controller: _scanner!),
              )
            else if (_mode == ScanMode.camera)
              Positioned(
                left: g.close.dx - 52,
                top: g.close.dy,
                width: 40,
                height: 40,
                child: const _CameraTorch(),
              ),
            Positioned(
              left: g.close.dx,
              top: g.close.dy,
              width: 40,
              height: 40,
              child: GestureDetector(
                onTap: widget.onClose,
                behavior: HitTestBehavior.opaque,
                child: Image.asset(
                  'assets/images/premium/close_button.png',
                  width: 40,
                  height: 40,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),

            // The selected tile sits 2pt lower and is opaque; the others are
            // white at 40% over a 6pt blur.
            for (final (i, m) in ScanMode.values.indexed)
              Positioned(
                left: g.tiles.dx + i * 133.5,
                top: g.tiles.dy + (m == _mode ? 2 : 0),
                width: 121,
                height: 78,
                child: _ModeTile(
                  mode: m,
                  selected: m == _mode,
                  onTap: () => _selectMode(m),
                ),
              ),

            if (_mode == ScanMode.barcode)
              Positioned(
                left: g.barcode.dx,
                top: g.barcode.dy,
                width: 348,
                height: 88,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _switching
                          ? context.l10n.barcodeStarting
                          : context.l10n.barcodePointCamera,
                      style: AppTypography.body(color: AppColors.placeholder),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    // A button, not a text link. Barcode has no shutter —
                    // detection is continuous, so there is nothing for one to
                    // trigger — which left this mode as the only one with no
                    // control at all, and no way forward when a code will not
                    // read: a scuffed label, a curved tin, a barcode behind
                    // shrink wrap, a camera that cannot focus that close.
                    // Typing the digits always works, and they are printed
                    // directly under the bars for exactly this reason.
                    SizedBox(
                      height: 44,
                      width: 220,
                      child: GhostButton(
                        label: context.l10n.barcodeTypeNumber,
                        onPressed: _enterCode,
                      ),
                    ),
                  ],
                ),
              )
            else
              Positioned(
                left: g.shutter.dx,
                top: g.shutter.dy,
                width: 56,
                height: 56,
                child: GestureDetector(
                  onTap: _shutter,
                  onTapDown: (_) => setState(() => _pressing = true),
                  onTapUp: (_) => setState(() => _pressing = false),
                  onTapCancel: () => setState(() => _pressing = false),
                  behavior: HitTestBehavior.opaque,
                  child: _ShutterButton(busy: _busy, pressed: _pressing),
                ),
              ),

            // The design leaves this strip empty. It is the only place the two
            // non-photo paths can live without disturbing the artboard — and
            // photos fail often enough in restaurants and low light that
            // leaving them unreachable was the bigger problem.
            Positioned(
              left: g.actions.dx,
              top: g.actions.dy,
              width: 388,
              height: 25,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _TextAction(
                    label: context.l10n.scanDescribeIt,
                    onTap: widget.onDescribe,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '·',
                    style: AppTypography.body(color: AppColors.textSecondary),
                  ),
                  const SizedBox(width: 12),
                  _TextAction(
                    label: context.l10n.scanSearchFoods,
                    onTap: widget.onSearch,
                  ),
                ],
              ),
            ),

            // Inside this canvas, not floating above the screen, so it shares
            // the one transform — a separately-positioned overlay drifts out of
            // register the moment the canvas is scaled.
            if (_choosingSource) ...[
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _choosingSource = false),
                  child: ColoredBox(
                    color: const Color(0x99000000),
                    // On the wide camera the canvas already runs under the
                    // status column, so a second layer there would dim it
                    // twice.
                    child: g.bleed
                        ? null
                        : const SideInsetScrim(colour: Color(0x99000000)),
                  ),
                ),
              ),
              // No height: the sheet is ours, not the artboard's, so it sizes
              // to its own text rather than to a number that a font metric can
              // quietly overflow.
              Positioned(
                left: g.source.dx,
                bottom: g.height - g.source.dy,
                width: 388,
                child: _SourceSheet(onPick: _pickFrom),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Where everything on the camera screen goes, in artboard units.
///
/// [tall] is the design's own artboard, number for number. [wide] is the same
/// screen for a window wider than tall — the open iPhone Duo — where the phone
/// composition was a small camera in the middle of a black screen, which is
/// the one screen that most has to look like a camera. There the picture
/// fills the whole display, the window is large on the left, and the bottom
/// sheet becomes a panel down the right: the camera held sideways. The
/// controls inside the panel keep their phone spacing, so the panel is the
/// phone's sheet, rotated into place rather than redrawn.
class _ScanGeometry {
  const _ScanGeometry({
    required this.width,
    required this.height,
    required this.window,
    required this.note,
    required this.sheet,
    required this.sheetRadius,
    required this.sheetColor,
    required this.title,
    required this.close,
    required this.tiles,
    required this.barcode,
    required this.shutter,
    required this.actions,
    required this.source,
    this.bleed = false,
  });

  /// Whether the picture runs under the Duo's status column; see
  /// [DesignCanvas.bleed]. Only the wide composition reserves that strip.
  final bool bleed;

  final double width;
  final double height;
  final Rect window;
  final Rect note;
  final Rect sheet;
  final BorderRadius sheetRadius;

  /// Solid on the phone, as designed. Translucent on the wide screen, where a
  /// solid panel was half the display in flat black: there the blurred
  /// picture shows through it, so the whole display reads as the camera.
  final Color sheetColor;
  final Offset title;

  /// The close button; the torch sits 52 to its left, as on Home's header.
  final Offset close;

  /// The first mode tile, unselected; the selected one sits 2 lower.
  final Offset tiles;
  final Offset barcode;
  final Offset shutter;
  final Offset actions;

  /// The source chooser's left edge, and the line its bottom rests on.
  final Offset source;

  static const tall = _ScanGeometry(
    width: DesignCanvas.designWidth,
    height: DesignCanvas.designHeight,
    window: Rect.fromLTWH(44, 180, 341, 412),
    note: Rect.fromLTWH(44, 604, 341, 34),
    sheet: Rect.fromLTWH(0, 651, 428, 275),
    sheetRadius: BorderRadius.vertical(top: Radius.circular(16)),
    sheetColor: AppColors.background,
    title: Offset(20, 73),
    close: Offset(368, 71),
    tiles: Offset(20, 674),
    barcode: Offset(40, 770),
    shutter: Offset(187, 789),
    actions: Offset(20, 862),
    source: Offset(20, 640),
  );

  /// A phone-shaped window too short for the 926 artboard — the folded
  /// iPhone Duo, an iPhone SE, both showing about 760 of it. `cover` could
  /// only keep the shutter on screen there by shrinking the whole camera,
  /// which left black bands down both sides of the picture. This is the same
  /// screen on a 760-tall artboard: a slightly shorter window, the sheet
  /// raised, and the Describe / Search links ending at 709, above the Duo's
  /// home indicator.
  static const compact = _ScanGeometry(
    width: DesignCanvas.designWidth,
    height: 760,
    window: Rect.fromLTWH(44, 104, 341, 340),
    note: Rect.fromLTWH(44, 454, 341, 34),
    sheet: Rect.fromLTWH(0, 500, 428, 260),
    sheetRadius: BorderRadius.vertical(top: Radius.circular(16)),
    sheetColor: AppColors.background,
    title: Offset(20, 54),
    close: Offset(368, 52),
    tiles: Offset(20, 518),
    barcode: Offset(40, 606),
    shutter: Offset(187, 618),
    actions: Offset(20, 684),
    source: Offset(20, 490),
  );

  /// The panel's left edge: one phone column in from the right.
  static const double _panel = 926 - 428;

  static const wide = _ScanGeometry(
    // The open Duo's whole window, status column included (951x669 is
    // 1016x715 at this scale), so `cover` fills it with almost nothing
    // cropped. Everything to read or tap stays left of 926; the last 90 is
    // the column, which only the picture and the panel's ground reach.
    width: 1016,
    height: 715,
    bleed: true,
    window: Rect.fromLTWH(49, 92, 400, 484),
    note: Rect.fromLTWH(49, 588, 400, 34),
    sheet: Rect.fromLTWH(_panel, 0, 518, 715),
    sheetRadius: BorderRadius.horizontal(left: Radius.circular(16)),
    sheetColor: Color(0x8C121212), // AppColors.background at 55%
    title: Offset(49, 38),
    close: Offset(_panel + 368, 36),
    // The tiles, shutter and links as one block centred down the panel,
    // keeping the phone's spacing between them.
    tiles: Offset(_panel + 20, 236),
    barcode: Offset(_panel + 40, 346),
    shutter: Offset(_panel + 187, 362),
    actions: Offset(_panel + 20, 452),
    source: Offset(_panel + 20, 600),
  );
}

/// The two ways into a photo already on the phone.
///
/// Android's system photo picker and its file browser are separate surfaces and
/// neither can reach the other, so the choice has to be made before one opens.
/// Naming what each *reaches* — camera roll versus downloads and folders — is
/// the whole point: "Gallery" and "Files" alone do not tell someone which one
/// holds the photo they are thinking of.
class _SourceSheet extends StatelessWidget {
  const _SourceSheet({required this.onPick});

  final ValueChanged<PhotoSource> onPick;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.inkMuted,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(19, 20, 19, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.scanAddPhoto, style: AppTypography.cardHeading()),
            const SizedBox(height: 16),
            _SourceRow(
              icon: Icons.photo_library_outlined,
              label: context.l10n.scanSourcePhotos,
              detail: context.l10n.scanSourcePhotosDetail,
              onTap: () => onPick(PhotoSource.photos),
            ),
            const SizedBox(height: 12),
            _SourceRow(
              icon: Icons.folder_open_outlined,
              label: context.l10n.scanSourceFiles,
              detail: context.l10n.scanSourceFilesDetail,
              onTap: () => onPick(PhotoSource.files),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.icon,
    required this.label,
    required this.detail,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          children: [
            Icon(icon, size: 24, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTypography.cardTitle()),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: AppTypography.meta(color: AppColors.placeholder),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.placeholder,
            ),
          ],
        ),
      ),
    );
  }
}

/// The blur's shape: the whole screen with the viewfinder window knocked out.
///
/// `evenOdd` is what makes the inner rounded rectangle a hole rather than a
/// second filled shape.
class _WindowCutout extends CustomClipper<Path> {
  const _WindowCutout(this.window, this.radius);

  final Rect window;
  final double radius;

  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & size)
    ..addRRect(RRect.fromRectAndRadius(window, Radius.circular(radius)));

  @override
  bool shouldReclip(_WindowCutout oldClipper) =>
      oldClipper.window != window || oldClipper.radius != radius;
}

/// The live camera, or the artboard's photograph when there is not one.
///
/// The preview is forced into the artboard's aspect ratio with a cover fit: the
/// sensor is 4:3 or 16:9 and the frame is neither, and letterboxing the
/// viewfinder would break the cut-out illusion the window depends on.
class _Preview extends ConsumerWidget {
  const _Preview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(cameraSessionProvider).value;

    if (controller == null || !controller.value.isInitialized) {
      return Image.asset(
        'assets/images/app/camera_feed.webp',
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
      );
    }

    return LayoutBuilder(
      builder: (context, box) => _cover(controller, box.biggest),
    );
  }

  Widget _cover(CameraController controller, Size frame) {
    // Cover the frame by hand rather than with FittedBox.
    //
    // FittedBox has to measure its child, and CameraPreview is a Texture with
    // no intrinsic size — so it measures the SizedBox we wrap it in, which does
    // not match what the plugin actually draws. The result was a ~20pt strip of
    // bare background down one edge of the viewfinder. OverflowBox sizes the
    // preview explicitly instead, and never has to guess.
    // The frame, not the phone artboard: on the open Duo the frame is wider
    // than tall, and covering a 428x926 box there left the picture tall,
    // narrow and centred.
    final frameAspect = frame.width / frame.height;

    // previewSize is reported in sensor orientation, which is landscape even
    // when the phone is not, so the axes are swapped here.
    final preview = controller.value.previewSize;
    final previewAspect = preview == null
        ? frameAspect
        : preview.height / preview.width;

    final wider = previewAspect > frameAspect;

    return SizedBox(
      width: frame.width,
      height: frame.height,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.center,
          maxWidth: wider ? frame.height * previewAspect : frame.width,
          maxHeight: wider ? frame.height : frame.width / previewAspect,
          child: CameraPreview(controller),
        ),
      ),
    );
  }
}

/// The window's corner-bracket outline and the wash across its lower half.
///
/// Figma models the bracket oddly: a full rounded-rect stroke plus two inner
/// stroke rects, 155pt across, sitting over the middle of each edge. In the
/// rendered artboard those inner rects do not draw a rule-of-thirds grid —
/// they knock the middle 155pt out of every edge, leaving four corner
/// brackets. Reading the node tree literally produces a closed rectangle with
/// a white cross through it, which is not the design. Measured from the
/// artboard render: the straight runs are x 32..93 / 248..309 top and bottom,
/// and y 32..129 / 284..380 left and right.
/// The window: the design's gradient wash, its corner brackets, and the motion
/// that tells you what the camera is doing.
///
/// Three states, and each one answers a question the screen could not answer
/// before.
///
/// **Sweeping** — a line travelling the window while the barcode reader is
/// live. Nothing on this screen said the reader was running: you pointed a
/// still, silent rectangle at a packet and hoped. The sweep is the scanner
/// idiom for a reason, and here it is literally true — detection *is* running
/// continuously, and there is no shutter to press.
///
/// **Waking** — the brackets breathe during the camera handoff, so the beat
/// where neither camera is on screen reads as the app working rather than as a
/// dead black window.
///
/// **Confirmed** — the brackets snap in and turn green when a code is read.
/// Every real scanner acknowledges the read; ours changed screens and left you
/// to infer it.
///
/// All of it is suppressed when the OS asks for reduced motion. A sweeping line
/// is exactly the kind of repeating movement that setting exists to stop.
class _Viewfinder extends StatefulWidget {
  const _Viewfinder({
    this.sweeping = false,
    this.waking = false,
    this.confirmed = false,
    this.wash = true,
  });

  final bool sweeping;
  final bool waking;
  final bool confirmed;

  /// The artboard's white gradient over the lower half of the window.
  ///
  /// It belongs to the camera, where it separates the plate from the controls
  /// under it. In barcode mode it is actively harmful, which is what "the
  /// corners look wrong" turned out to be: the gradient ends at exactly the
  /// window's bottom edge at its brightest stop, so a hard 50%-white-to-dark
  /// boundary traced the whole bottom edge and both bottom corners and read as
  /// a solid white border — straight across the 155pt centre gap the brackets
  /// deliberately leave open. The bottom brackets are white too, so on that
  /// field they lost all contrast and stopped reading as corners at all, while
  /// the top pair sat on the dark surround and looked right. The brackets
  /// themselves are drawn by one path and are exactly symmetric.
  ///
  /// It also covers the lower third of the frame, which is where a barcode
  /// usually is.
  final bool wash;

  @override
  State<_Viewfinder> createState() => _ViewfinderState();
}

class _ViewfinderState extends State<_Viewfinder>
    with SingleTickerProviderStateMixin {
  /// One controller drives both the sweep and the breathe. They never run at
  /// the same time — the reader is either starting or started — so a second
  /// ticker would only be a second thing to keep in sync.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_Viewfinder old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final wants = widget.sweeping || widget.waking;
    if (wants && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!wants && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);

    return Stack(
      children: [
        if (widget.sweeping && !still)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) =>
                  CustomPaint(painter: _SweepPainter(_controller.value)),
            ),
          ),

        // Figma: white 20% -> 100%, with the whole fill at 50% opacity, so the
        // effective alpha runs 0.1 -> 0.5. Taking the stops at face value
        // washes the bottom of the window to pure white.
        if (widget.wash)
          Positioned(
            left: 0,
            top: 207,
            right: 0,
            height: 205,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.white.withValues(alpha: 0.1),
                    // Was 0.5 flat to the edge, which put a hard bright line
                    // along the bottom of the window. It peaks just inside and
                    // falls away again, so the fill has no visible boundary
                    // and the bottom brackets keep their contrast.
                    AppColors.white.withValues(alpha: 0.42),
                    AppColors.white.withValues(alpha: 0.06),
                  ],
                  stops: const [0, 0.78, 1],
                ),
              ),
            ),
          ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              // Breathing only while waking, and only if motion is allowed.
              final breathe = widget.waking && !still
                  ? 0.45 +
                        0.55 *
                            (0.5 -
                                0.5 * math.cos(_controller.value * 2 * math.pi))
                  : 1.0;
              return CustomPaint(
                painter: _BracketPainter(
                  colour: widget.confirmed
                      ? AppColors.accentGreen
                      : AppColors.white,
                  opacity: breathe,
                  // The snap inward on a successful read: 6pt, enough to feel
                  // deliberate and not enough to look like a glitch.
                  inset: widget.confirmed ? 6 : 0,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The line that travels the window while the reader is live.
///
/// A bright 2pt core with a soft trail behind it, rather than a plain line: the
/// trail is what reads as direction, and direction is what makes it look like
/// something is being examined rather than a bar sliding about.
///
/// It runs top to bottom and restarts, which is what a scanner does. Ping-pong
/// would be prettier and would say the wrong thing.
class _SweepPainter extends CustomPainter {
  const _SweepPainter(this.t);

  /// 0 to 1, one full pass.
  final double t;

  static const double _trail = 72;

  @override
  void paint(Canvas canvas, Size size) {
    // Ease so the line settles at the ends rather than teleporting back.
    final eased = Curves.easeInOutSine.transform(t);
    final y = size.height * eased;

    final trailTop = (y - _trail).clamp(0.0, size.height);
    if (y > trailTop) {
      canvas.drawRect(
        Rect.fromLTRB(0, trailTop, size.width, y),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.accentGreen.withValues(alpha: 0),
              AppColors.accentGreen.withValues(alpha: 0.28),
            ],
          ).createShader(Rect.fromLTRB(0, trailTop, size.width, y)),
      );
    }

    // Fade the core at the very ends so it arrives and leaves rather than
    // blinking on at the edge.
    final edge = math.min(eased, 1 - eased) * 8;
    canvas.drawRect(
      Rect.fromLTWH(0, y - 1, size.width, 2),
      Paint()
        ..color = AppColors.accentGreen.withValues(
          alpha: 0.9 * edge.clamp(0.0, 1.0),
        ),
    );
  }

  @override
  bool shouldRepaint(_SweepPainter old) => old.t != t;
}

class _BracketPainter extends CustomPainter {
  const _BracketPainter({
    this.colour = AppColors.white,
    this.opacity = 1,
    this.inset = 0,
  });

  final Color colour;
  final double opacity;

  /// Pulls the brackets in from the window edge, for the confirmation snap.
  final double inset;

  static const double _stroke = 4;
  static const double _radius = 32;

  /// Half the gap knocked out of the centre of each edge (155pt total).
  static const double _gap = 155 / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = colour.withValues(alpha: opacity.clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.butt;

    // The stroke is inside the window, so its centreline is inset by half.
    final edge = _stroke / 2 + inset;
    final r = _radius - edge;
    final l = edge, t = edge;
    final rt = size.width - edge, b = size.height - edge;
    final cx = size.width / 2, cy = size.height / 2;

    final path = Path()
      // top-left
      ..moveTo(l, t + r)
      ..arcToPoint(Offset(l + r, t), radius: Radius.circular(r))
      ..lineTo(cx - _gap, t)
      ..moveTo(cx + _gap, t)
      // top-right
      ..lineTo(rt - r, t)
      ..arcToPoint(Offset(rt, t + r), radius: Radius.circular(r))
      ..lineTo(rt, cy - _gap)
      ..moveTo(rt, cy + _gap)
      // bottom-right
      ..lineTo(rt, b - r)
      ..arcToPoint(Offset(rt - r, b), radius: Radius.circular(r))
      ..lineTo(cx + _gap, b)
      ..moveTo(cx - _gap, b)
      // bottom-left
      ..lineTo(l + r, b)
      ..arcToPoint(Offset(l, b - r), radius: Radius.circular(r))
      ..lineTo(l, cy + _gap)
      ..moveTo(l, cy - _gap)
      ..lineTo(l, t + r);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BracketPainter old) =>
      old.colour != colour || old.opacity != opacity || old.inset != inset;
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({required this.mode, required this.selected, this.onTap});

  final ScanMode mode;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      decoration: BoxDecoration(
        color: selected
            ? AppColors.white
            : AppColors.white.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            mode.icon,
            width: 24,
            height: 24,
            filterQuality: FilterQuality.high,
          ),
          const SizedBox(height: 8),
          // Scales down rather than clips a longer translation; English
          // fits and is drawn exactly as before.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              mode.title(context.l10n),
              maxLines: 1,
              style: AppTypography.label(
                color: AppColors.ink,
              ).copyWith(fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: selected
          ? tile
          : ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                child: tile,
              ),
            ),
    );
  }
}

/// An underlined text action, in the same treatment as "Resend code".
class _TextAction extends StatelessWidget {
  const _TextAction({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Text(
        label,
        style: AppTypography.body(color: AppColors.primary).copyWith(
          decoration: TextDecoration.underline,
          decorationColor: AppColors.primary,
        ),
      ),
    );
  }
}

/// 56pt ring with a 44pt disc — Figma `Ellipse 15` over `Ellipse 16`.
///
/// While a capture is in flight the disc shrinks and dims. The design has no
/// busy state, and this reads as pressed rather than as a new control.
class _ShutterButton extends StatelessWidget {
  const _ShutterButton({this.busy = false, this.pressed = false});

  final bool busy;

  /// A finger is on it right now.
  ///
  /// The button used to react only to [busy], which is set after the capture
  /// starts — so on a slow camera the press produced nothing for a beat and
  /// read as a dead control. This answers the touch itself.
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    // The ring tightens under the finger, the way a physical shutter gives.
    final ring = pressed ? 2.0 : 3.0;
    final inner = busy
        ? 32.0
        : pressed
        ? 36.0
        : 44.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: ring),
      ),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          width: inner,
          height: inner,
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: busy ? 0.6 : 1),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// The collapsed affordance for the scan note.
///
/// Reads as a prompt when empty and as the note itself once written, so the
/// thing you typed is visible before you commit a scan to it.
class _NoteChip extends StatelessWidget {
  const _NoteChip({required this.note, required this.onTap});

  final String? note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final has = note != null && note!.isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0x99000000),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: has ? AppColors.primary : AppColors.outline,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Icon(
              has ? Icons.edit_note : Icons.add,
              size: 16,
              color: has ? AppColors.primary : AppColors.placeholder,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                has ? note! : context.l10n.scanNotePrompt,
                style: AppTypography.meta(
                  color: has ? AppColors.white : AppColors.placeholder,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the note is typed.
///
/// The examples are not decoration. An empty text box is the main reason this
/// kind of input goes unused, and each one names something a photograph
/// genuinely cannot show — which is where the measured underestimation in
/// photo-based estimates actually comes from.
class _NoteSheet extends StatefulWidget {
  const _NoteSheet({this.initial});

  final String? initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial ?? '',
  );

  static List<String> _examples(AppLocalizations l10n) => [
    l10n.scanNoteExampleFried,
    l10n.scanNoteExampleHalf,
    l10n.scanNoteExampleNoSugar,
    l10n.scanNoteExampleGhee,
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _append(String example) {
    final current = _controller.text.trim();
    setState(() {
      _controller.text = current.isEmpty ? example : '$current, $example';
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.inkMuted,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        padding: const EdgeInsets.fromLTRB(19, 12, 19, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.controlMuted,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                context.l10n.scanNoteTitle,
                style: AppTypography.cardHeading(),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.scanNoteSubtitle,
                style: AppTypography.meta(color: AppColors.placeholder),
              ),
              const SizedBox(height: 16),
              Container(
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.outline),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLines: 3,
                  // The Worker clamps the hint too — an unbounded string is an
                  // unbounded bill — but there is no reason to send it first.
                  maxLength: 200,
                  buildCounter:
                      (
                        _, {
                        required currentLength,
                        required isFocused,
                        maxLength,
                      }) => null,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppTypography.body(),
                  cursorColor: AppColors.primary,
                  decoration: InputDecoration.collapsed(
                    hintText: context.l10n.scanNoteHint,
                    hintStyle: AppTypography.body(color: AppColors.placeholder),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final example in _examples(context.l10n))
                    GestureDetector(
                      onTap: () => _append(example),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Text(
                          example,
                          style: AppTypography.meta(
                            color: AppColors.placeholder,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 50,
                width: double.infinity,
                child: PrimaryButton(
                  label: context.l10n.done,
                  onPressed: () => Navigator.of(context).pop(_controller.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The flashlight, for reading a label in a dim room.
///
/// Rebuilt from the controller rather than from local state: the torch can be
/// turned off by the platform — another app taking the camera, the phone
/// getting hot — and a button that keeps claiming it is on is worse than no
/// button. `TorchState.unavailable` draws nothing at all, because most tablets
/// and all front cameras have no light to offer.
/// The flashlight, for reading a label or a plate in a dim room.
///
/// A plain on/off button. The two scan modes run two different camera
/// packages — `camera` for the photo, `mobile_scanner` for the barcode — and
/// neither exposes the other's torch, so the *state* comes from whichever one
/// is live and only the drawing is shared.
@visibleForTesting
class TorchButton extends StatelessWidget {
  const TorchButton({super.key, required this.on, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: on,
      label: on ? context.l10n.scanTorchOff : context.l10n.scanTorchOn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? AppColors.white : AppColors.ink.withValues(alpha: 0.45),
            border: Border.all(color: on ? AppColors.white : AppColors.outline),
          ),
          alignment: Alignment.center,
          child: CustomPaint(
            size: const Size(18, 18),
            // Drawn rather than an `Icon`: Material's icon font is tree-shaken
            // in release and not loaded under `flutter test` at all, so a glyph
            // here is a tofu box in every render test.
            painter: _Bolt(on ? AppColors.ink : AppColors.white),
          ),
        ),
      ),
    );
  }
}

/// The barcode reader's torch.
///
/// Rebuilt from the controller rather than from local state: the torch can be
/// turned off by the platform — another app taking the camera, the phone
/// getting hot — and a button that keeps claiming it is on is worse than no
/// button. `TorchState.unavailable` draws nothing, because most tablets and
/// every front camera have no light to offer.
class _ScannerTorch extends StatelessWidget {
  const _ScannerTorch({required this.controller});

  final MobileScannerController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<MobileScannerState>(
      valueListenable: controller,
      builder: (context, state, _) {
        if (!state.isInitialized ||
            state.torchState == TorchState.unavailable) {
          return const SizedBox.shrink();
        }
        return TorchButton(
          on: state.torchState == TorchState.on,
          // Best effort: the platform refuses while the camera is stopping,
          // and an unhandled async error over a working scanner is worse than
          // a tap that did nothing.
          onTap: () =>
              unawaited(controller.toggleTorch().catchError((Object _) {})),
        );
      },
    );
  }
}

/// The photo camera's torch.
///
/// The `camera` package has no "does this device have a light" query, so this
/// cannot hide itself the way the scanner's can; [CameraTorch.toggle] swallows
/// the refusal and leaves the flag alone instead, so the button never claims
/// a light the hardware did not switch on.
class _CameraTorch extends ConsumerWidget {
  const _CameraTorch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = ref.watch(cameraSessionProvider).value != null;
    if (!ready) return const SizedBox.shrink();
    return TorchButton(
      on: ref.watch(cameraTorchProvider),
      onTap: () => unawaited(ref.read(cameraTorchProvider.notifier).toggle()),
    );
  }
}

/// A lightning bolt, in a unit box.
class _Bolt extends CustomPainter {
  const _Bolt(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.56, h * 0.04)
        ..lineTo(w * 0.20, h * 0.56)
        ..lineTo(w * 0.46, h * 0.56)
        ..lineTo(w * 0.42, h * 0.96)
        ..lineTo(w * 0.80, h * 0.42)
        ..lineTo(w * 0.53, h * 0.42)
        ..close(),
      Paint()..color = colour,
    );
  }

  @override
  bool shouldRepaint(_Bolt old) => old.colour != colour;
}
