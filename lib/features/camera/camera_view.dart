import 'dart:developer' as developer;

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:point_hue/core/router.dart';
import 'package:point_hue/core/theme.dart';
import 'package:point_hue/features/camera/camera_controller.dart';
import 'package:point_hue/features/color/color_detector.dart';
import 'package:point_hue/features/color/color_repository.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Full-screen camera preview with overlay controls.
class CameraView extends ConsumerStatefulWidget {
  const CameraView({super.key});

  @override
  ConsumerState<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends ConsumerState<CameraView>
    with WidgetsBindingObserver, RouteAware {
  double _currentZoom = 1.0;
  double _baseZoom = 1.0;
  double? _minZoom;
  double? _maxZoom;
  bool _isSettingZoom = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WakelockPlus.enable();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  void didPushNext() {
    final cameraState = ref.read(cameraProvider).value;
    if (cameraState != null) {
      _stopStreamSafely(cameraState.controller);
    }
    WakelockPlus.disable();
  }

  @override
  void didPopNext() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
      WakelockPlus.enable();
      final cameraState = ref.read(cameraProvider).value;
      if (cameraState != null && cameraState.controller.value.isInitialized) {
        ref
            .read(colorDetectorProvider.notifier)
            .startDetection(cameraState.controller);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final cameraAsync = ref.read(cameraProvider);
    final cameraState = cameraAsync.value;
    final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? true;

    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
        if (cameraState != null) {
          _stopStreamSafely(cameraState.controller);
        }
        if (state == AppLifecycleState.paused) {
          WakelockPlus.disable();
        }
      case AppLifecycleState.resumed:
        if (!isCurrentRoute) return;
        WakelockPlus.enable();
        if (cameraState == null && !cameraAsync.isLoading) {
          ref.invalidate(cameraProvider);
        } else if (cameraState != null &&
            cameraState.controller.value.isInitialized) {
          ref
              .read(colorDetectorProvider.notifier)
              .startDetection(cameraState.controller);
        }
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }

  Future<void> _stopStreamSafely(CameraController controller) async {
    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
    } catch (e, s) {
      developer.log(
        'Error stopping stream on lifecycle',
        name: 'point_hue.camera_view',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> _handleZoom(CameraController controller, double scale) async {
    if (_isSettingZoom) return;
    _isSettingZoom = true;
    try {
      final minZoom = _minZoom ??= await controller.getMinZoomLevel();
      final maxZoom = _maxZoom ??= await controller.getMaxZoomLevel();
      final targetZoom = (_baseZoom * scale).clamp(minZoom, maxZoom);
      if ((targetZoom - _currentZoom).abs() < 0.01) return;
      await controller.setZoomLevel(targetZoom);
      _currentZoom = targetZoom;
    } catch (e, s) {
      developer.log(
        'Error updating zoom level',
        name: 'point_hue.camera_view',
        error: e,
        stackTrace: s,
      );
    } finally {
      _isSettingZoom = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(cameraProvider, (previous, next) {
      next.whenData((state) {
        if (state != null &&
            state.controller.value.isInitialized &&
            (previous?.value?.controller != state.controller)) {
          _currentZoom = 1.0;
          _baseZoom = 1.0;
          _minZoom = null;
          _maxZoom = null;
          ref
              .read(colorDetectorProvider.notifier)
              .startDetection(state.controller);
        }
      });
    });

    final cameraState = ref.watch(cameraProvider);
    final theme = Theme.of(context);
    final overlay = theme.extension<PointHueOverlayTheme>()!;

    return cameraState.when(
      data: (state) {
        if (state == null) {
          return _PermissionDeniedView(theme: theme);
        }
        final isFrontCamera =
            state.controller.value.description.lensDirection ==
            CameraLensDirection.front;
        return Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.mediumImpact();
                final currentColor = ref.read(colorDetectorProvider);
                final wasLocked = currentColor.isLocked;
                ref.read(colorDetectorProvider.notifier).toggleLock();
                if (!wasLocked) {
                  ref
                      .read(colorHistoryProvider.notifier)
                      .addRecord(currentColor);
                }
              },
              onScaleStart: (_) => _baseZoom = _currentZoom,
              onScaleUpdate: (details) {
                if (details.pointerCount >= 2) {
                  _handleZoom(state.controller, details.scale);
                }
              },
              child: _AspectRatioCameraPreview(controller: state.controller),
            ),
            const IgnorePointer(child: ReticleOverlay()),
            Positioned(
              top: MediaQuery.of(context).padding.top + 84,
              right: 16,
              child: Column(
                children: [
                  _CameraActionButton(
                    heroTag: 'flip_camera',
                    icon: Icons.flip_camera_ios,
                    isActive: false,
                    tooltip: 'Switch camera',
                    overlayTheme: overlay,
                    onPressed: () {
                      ref.read(cameraProvider.notifier).switchCamera();
                    },
                  ),
                  if (!isFrontCamera) ...[
                    const SizedBox(height: 16),
                    _CameraActionButton(
                      heroTag: 'toggle_flash',
                      icon: state.isFlashOn ? Icons.flash_on : Icons.flash_off,
                      isActive: state.isFlashOn,
                      tooltip: state.isFlashOn
                          ? 'Turn flash off'
                          : 'Turn flash on',
                      overlayTheme: overlay,
                      onPressed: () {
                        ref.read(cameraProvider.notifier).toggleFlash();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text('Camera Error', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '$e',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => ref.invalidate(cameraProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders [CameraPreview] with its true aspect ratio, cropped to cover
/// the available viewport without stretching.
class _AspectRatioCameraPreview extends StatelessWidget {
  final CameraController controller;

  const _AspectRatioCameraPreview({required this.controller});

  @override
  Widget build(BuildContext context) {
    final previewSize = controller.value.previewSize;
    if (previewSize == null ||
        previewSize.width == 0 ||
        previewSize.height == 0) {
      return CameraPreview(controller);
    }

    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;
    final previewWidth = isPortrait ? previewSize.height : previewSize.width;
    final previewHeight = isPortrait ? previewSize.width : previewSize.height;

    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: previewWidth,
          height: previewHeight,
          child: CameraPreview(controller),
        ),
      ),
    );
  }
}

/// View shown when camera permission is denied.
class _PermissionDeniedView extends StatelessWidget {
  final ThemeData theme;

  const _PermissionDeniedView({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Camera Access Required',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'PointHue needs camera access to '
              'detect colors from your surroundings.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => openAppSettings(),
              icon: const Icon(Icons.settings),
              label: const Text('Open Settings'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Semi-transparent floating action button for camera
/// controls with themed colors and glassmorphic styling.
class _CameraActionButton extends StatelessWidget {
  final String heroTag;
  final IconData icon;
  final bool isActive;
  final String tooltip;
  final PointHueOverlayTheme overlayTheme;
  final VoidCallback onPressed;

  const _CameraActionButton({
    required this.heroTag,
    required this.icon,
    required this.isActive,
    required this.tooltip,
    required this.overlayTheme,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          if (isActive)
            BoxShadow(
              color: overlayTheme.activeIndicator.withValues(alpha: 0.5),
              blurRadius: 12,
              spreadRadius: 2,
            )
          else
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: SizedBox(
        width: 48,
        height: 48,
        child: FloatingActionButton(
          heroTag: heroTag,
          elevation: 0,
          highlightElevation: 2,
          backgroundColor: isActive
              ? overlayTheme.activeIndicator
              : const Color(0x66000000),
          shape: CircleBorder(
            side: BorderSide(
              color: isActive
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          tooltip: tooltip,
          onPressed: onPressed,
          child: Icon(
            icon,
            color: isActive ? Colors.black87 : overlayTheme.overlayIcon,
            size: 22,
          ),
        ),
      ),
    );
  }
}

/// Precision optical cross-hair reticle at the center of the
/// screen with dynamic lock feedback and animated pulse.
class ReticleOverlay extends ConsumerStatefulWidget {
  const ReticleOverlay({super.key});

  @override
  ConsumerState<ReticleOverlay> createState() => _ReticleOverlayState();
}

class _ReticleOverlayState extends ConsumerState<ReticleOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(
      begin: 0.94,
      end: 1.06,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorModel = ref.watch(colorDetectorProvider);
    final overlay = Theme.of(context).extension<PointHueOverlayTheme>()!;
    final isLocked = colorModel.isLocked;
    final sampledColor = colorModel.toColor();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final shouldAnimate = !isLocked && !disableAnimations;

    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }

    return Center(
      child: Semantics(
        label: isLocked ? 'Color locked at reticle' : 'Color detection reticle',
        child: AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            final scale = shouldAnimate ? _pulseAnimation.value : 1.0;
            return Transform.scale(
              scale: scale,
              child: RepaintBoundary(
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: CustomPaint(
                    painter: _ReticlePainter(
                      reticleColor: isLocked
                          ? (overlay.activeIndicator)
                          : overlay.reticle,
                      centerColor: sampledColor,
                      isLocked: isLocked,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ReticlePainter extends CustomPainter {
  final Color reticleColor;
  final Color centerColor;
  final bool isLocked;

  _ReticlePainter({
    required this.reticleColor,
    required this.centerColor,
    required this.isLocked,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2;

    // Outer corner target brackets
    final bracketPaint = Paint()
      ..color = reticleColor.withValues(alpha: isLocked ? 0.9 : 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    const cornerLength = 8.0;
    // Top-left
    canvas.drawLine(
      const Offset(4, 4),
      const Offset(4 + cornerLength, 4),
      bracketPaint,
    );
    canvas.drawLine(
      const Offset(4, 4),
      const Offset(4, 4 + cornerLength),
      bracketPaint,
    );
    // Top-right
    canvas.drawLine(
      Offset(size.width - 4, 4),
      Offset(size.width - 4 - cornerLength, 4),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(size.width - 4, 4),
      Offset(size.width - 4, 4 + cornerLength),
      bracketPaint,
    );
    // Bottom-left
    canvas.drawLine(
      Offset(4, size.height - 4),
      Offset(4 + cornerLength, size.height - 4),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(4, size.height - 4),
      Offset(4, size.height - 4 - cornerLength),
      bracketPaint,
    );
    // Bottom-right
    canvas.drawLine(
      Offset(size.width - 4, size.height - 4),
      Offset(size.width - 4 - cornerLength, size.height - 4),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(size.width - 4, size.height - 4),
      Offset(size.width - 4, size.height - 4 - cornerLength),
      bracketPaint,
    );

    // Inner targeting circle
    final circlePaint = Paint()
      ..color = reticleColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isLocked ? 2.5 : 1.5;
    canvas.drawCircle(center, radius - 14, circlePaint);

    // Crosshairs
    final crossPaint = Paint()
      ..color = reticleColor.withValues(alpha: 0.8)
      ..strokeWidth = 1.0;
    const tick = 4.0;
    canvas.drawLine(
      Offset(center.dx, center.dy - radius + 14),
      Offset(center.dx, center.dy - radius + 14 + tick),
      crossPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy + radius - 14),
      Offset(center.dx, center.dy + radius - 14 - tick),
      crossPaint,
    );
    canvas.drawLine(
      Offset(center.dx - radius + 14, center.dy),
      Offset(center.dx - radius + 14 + tick, center.dy),
      crossPaint,
    );
    canvas.drawLine(
      Offset(center.dx + radius - 14, center.dy),
      Offset(center.dx + radius - 14 - tick, center.dy),
      crossPaint,
    );

    // Center focal point colored with live sample
    final centerFill = Paint()
      ..color = centerColor
      ..style = PaintingStyle.fill;
    final centerStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, 4.0, centerFill);
    canvas.drawCircle(center, 4.0, centerStroke);
  }

  @override
  bool shouldRepaint(covariant _ReticlePainter oldDelegate) {
    return oldDelegate.reticleColor != reticleColor ||
        oldDelegate.centerColor != centerColor ||
        oldDelegate.isLocked != isLocked;
  }
}
