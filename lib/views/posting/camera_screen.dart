import 'dart:io';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flint/constants.dart' as Constants;
// controllers
import 'package:flint/controllers/media_controller.dart';
import 'package:flint/services/posting_service.dart';
// UI
import 'package:flint/theme/colors.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// packages
import 'package:get/get.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({Key? key}) : super(key: key);

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  static const int shutterShapeChangeAnimDuration = 150;
  static const int focusAnimDuration = 500;
  static const double shutterDiameter = 80;
  static const double minZoomLevel = 1.0;
  static const double maxZoomLevel = 5.0;
  static const double ringDiameter = 130.0;
  static const double sideButtonsDimension = 44.0;
  late AnimationController _shutterAnimController;
  late AnimationController _focusAnimController;
  late Animation<double> _focusAnimation;
  final double _shutterRadius = shutterDiameter / 2;
  final double _shutterDimension = shutterDiameter;
  List<CameraDescription> _cameras = [];
  CameraController? _cameraController;
  FlashMode? _flashMode;
  bool _isRearCameraOn = true;
  double _currentScale = 1.0;
  double _baseScale = 1.0;
  Offset _tapPoint = const Offset(0, 0);

  /// Counting pointers (number of fingers on screen)
  int _pointers = 0;

  Widget get flashModeIcon {
    switch (_flashMode) {
      case FlashMode.off:
        return const Icon(CupertinoIcons.bolt_slash_fill);
      case FlashMode.always:
        return const Icon(CupertinoIcons.bolt_fill);
      case FlashMode.auto:
        return const Icon(CupertinoIcons.bolt_badge_a_fill);
      default:
        return const Icon(CupertinoIcons.bolt_fill);
    }
  }

  Widget get flashModeSelector {
    return IconButton(
      iconSize: 28,
      color: Colors.white,
      icon: flashModeIcon,
      onPressed: () {
        HapticFeedback.selectionClick();
        setState(() {
          if (_flashMode == FlashMode.off) {
            _flashMode = FlashMode.always;
            _cameraController?.setFlashMode(FlashMode.always);
          } else if (_flashMode == FlashMode.always) {
            _flashMode = FlashMode.auto;
            _cameraController?.setFlashMode(FlashMode.auto);
          } else if (_flashMode == FlashMode.auto) {
            _flashMode = FlashMode.off;
            _cameraController?.setFlashMode(FlashMode.off);
          }
        });
      },
    );
  }

  Widget get rotateCameraButton {
    return Padding(
      padding: const EdgeInsets.only(left: 15, bottom: 10),
      child: SizedBox(
        width: sideButtonsDimension,
        height: sideButtonsDimension,
        child: IconButton(
          iconSize: 30,
          color: Colors.white,
          icon: const Icon(CupertinoIcons.camera_rotate_fill),
          onPressed: () {
            HapticFeedback.selectionClick();
            _isRearCameraOn = !_isRearCameraOn;
            _initCamera().then((_) {
              if (_cameraController != null &&
                  _cameraController!.value.isInitialized) {
                setState(() {});
              }
            });
          },
        ),
      ),
    );
  }

  Widget get shutterButton {
    return SizedBox(
      width: shutterDiameter,
      height: shutterDiameter,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: shutterDiameter,
            height: shutterDiameter,
            child: CircularProgressIndicator(
              backgroundColor: Colors.transparent,
              color: _shutterAnimController.isAnimating
                  ? CustomColors.softPink
                  : Colors.white,
              value: _shutterAnimController.value,
              strokeWidth: 5.0,
            ),
          ),
          // white bottom layer of button
          // should be a bit smaller than upper purple one
          // otherwise white layer seeps around the purple one
          Container(
            margin: const EdgeInsets.all(6.5),
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
          ),
          GestureDetector(
            onTap: _takePicture,
            child: AnimatedContainer(
              duration:
                  const Duration(milliseconds: shutterShapeChangeAnimDuration),
              width: _shutterDimension,
              height: _shutterDimension,
              margin: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                  color: CustomColors.softPink,
                  borderRadius: BorderRadius.circular(_shutterRadius)),
            ),
          )
        ],
      ),
    );
  }

  Widget get focusRing {
    return Positioned(
      left: _tapPoint.dx - ringDiameter / 2,
      top: _tapPoint.dy - ringDiameter / 2,
      child: Visibility(
        visible: _focusAnimController.isAnimating,
        child: IgnorePointer(
          child: ScaleTransition(
            scale: _focusAnimation,
            child: SizedBox(
              width: ringDiameter,
              height: ringDiameter,
              child: CustomPaint(
                painter: FocusRingPainter(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget get cameraPreview {
    var scale = Get.size.aspectRatio * _cameraController!.value.aspectRatio;
    if (scale < 1) scale = 1 / scale;

    return Transform.scale(
      scale: scale,
      child: Center(
        child: Listener(
          onPointerDown: (_) => _pointers++,
          onPointerUp: (_) => _pointers--,
          child: CameraPreview(
            _cameraController!,
            child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
              return GestureDetector(
                behavior: HitTestBehavior.translucent,
                onScaleStart: _handleScaleStart,
                onScaleUpdate: _handleScaleUpdate,
                onTapDown: (details) {
                  _onTapViewFinder(details, constraints);
                },
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget get closeButton {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: IconButton(
        iconSize: 24,
        color: Colors.white,
        icon: const Icon(CupertinoIcons.xmark),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Future<void> _getAvailableCameras() async {
    _cameras = await availableCameras();
    return _initCamera();
  }

  Future<void> _initCamera() async {
    if (_cameraController != null) {
      await _cameraController?.dispose();
    }

    _cameraController = CameraController(
      _cameras[_isRearCameraOn ? 0 : 1],
      // Camera freezes on AOS if set this to higher than 'high'
      // https://github.com/flutter/flutter/issues/40519
      Platform.isAndroid ? ResolutionPreset.high : ResolutionPreset.max,
    );

    // Some says below but it seems to work w/o this code.
    // "Focus mode should be set to locked for setFocusPoint to have an effect for Android"
    // https://github.com/flutter/flutter/issues/84274
    // _cameraController?.setFocusMode(Platform.isIOS ? FocusMode.auto : FocusMode.locked);
    try {
      return _cameraController?.initialize();
    } on CameraException catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  void _takePicture() async {
    if (_cameraController == null || _cameraController!.value.isTakingPicture)
      return;

    try {
      final photo = await _cameraController!.takePicture();
      MediaController.to
          .cropImage(isProfile: false, path: photo.path)
          .then((cropped) async {
        final bytes = await cropped?.readAsBytes();
        if (bytes != null) {
          await MediaController.to.savePhotoToGallery(bytes);
          PostingService.to.imageBytes = bytes;
          PostingService.to.update();
        }
        Navigator.pop(context);
      });
    } on CameraException catch (error) {
      debugPrint('Error occurred while taking picture: $error');
      return null;
    }
  }

  void _onTapViewFinder(TapDownDetails details, BoxConstraints constraints) {
    if (_cameraController == null) return;

    Offset focusPoint = Offset(
      details.localPosition.dx / constraints.maxWidth,
      details.localPosition.dy / constraints.maxHeight,
    );

    _cameraController!.setExposurePoint(focusPoint);
    _cameraController!.setFocusPoint(focusPoint);
    _animateFocusRing(details);
  }

  void _animateFocusRing(TapDownDetails details) {
    // Locate ring first
    final tapPoint =
        Offset(details.globalPosition.dx, details.globalPosition.dy);
    setState(() => _tapPoint = tapPoint);
    _focusAnimController.forward(from: 0.0);
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _baseScale = _currentScale;
  }

  Future<void> _handleScaleUpdate(ScaleUpdateDetails details) async {
    if (_cameraController == null || _pointers != 2) return;

    _currentScale =
        (_baseScale * details.scale).clamp(minZoomLevel, maxZoomLevel);
    await _cameraController!.setZoomLevel(_currentScale);
  }

  @override
  void initState() {
    super.initState();
    _getAvailableCameras().then((_) {
      if (mounted &&
          _cameraController != null &&
          _cameraController!.value.isInitialized) {
        setState(() {
          _flashMode = _cameraController?.value.flashMode;
        });
      }
    });

    _shutterAnimController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: Constants.maxVideoDuration),
        value: 1.0)
      ..addListener(() => setState(() {}));

    _focusAnimController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: focusAnimDuration),
        value: 0.0)
      ..addListener(() => setState(() {}));

    final curve = CurvedAnimation(
        parent: _focusAnimController, curve: Curves.easeOutBack);
    _focusAnimation = Tween(begin: 1.0, end: 0.4).animate(curve);
  }

  @override
  void dispose() {
    _shutterAnimController.dispose();
    _focusAnimController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // App state changed before we got a chance to initialize.
    if (_cameraController == null || !_cameraController!.value.isInitialized)
      return;

    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _getAvailableCameras();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController != null && _cameraController!.value.isInitialized) {
      return Material(
        color: Colors.black,
        child: Stack(
          children: [
            cameraPreview,
            SharedWidgets.gradientLayer(
                additionalHeight: MediaQuery.of(context).padding.top),
            focusRing,
            SafeArea(
                child: Column(
              children: [
                Row(
                  children: [
                    _cameras.length > 1
                        ? rotateCameraButton
                        : const SizedBox(width: 62),
                    const Spacer(),
                    flashModeSelector,
                    const Spacer(),
                    closeButton,
                  ],
                ),
                const Spacer(),
                shutterButton,
                const SizedBox(height: 40)
              ],
            )),
          ],
        ),
      );
    } else {
      return SharedWidgets.rotatingBallActivityIndicator;
    }
  }
}

class FocusRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double height = size.height;
    double width = size.width;
    Paint paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    Offset center = Offset(width / 2, height / 2);
    double radius = min(width / 2, height / 2);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
