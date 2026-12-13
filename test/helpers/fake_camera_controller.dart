import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Hand-written fake [CameraController] for unit and widget tests,
/// replacing `mockito` and generated `.mocks.dart` files.
class FakeCameraController extends ValueNotifier<CameraValue>
    implements CameraController {
  FakeCameraController({CameraValue? initialValue})
    : super(initialValue ?? defaultCameraValue);

  static const CameraValue defaultCameraValue = CameraValue(
    isInitialized: true,
    isRecordingVideo: false,
    isTakingPicture: false,
    isStreamingImages: false,
    errorDescription: null,
    previewSize: Size(100, 100),
    isRecordingPaused: false,
    flashMode: FlashMode.off,
    exposureMode: ExposureMode.auto,
    focusMode: FocusMode.auto,
    exposurePointSupported: false,
    focusPointSupported: false,
    deviceOrientation: DeviceOrientation.portraitUp,
    description: CameraDescription(
      name: 'cam1',
      lensDirection: CameraLensDirection.back,
      sensorOrientation: 90,
    ),
  );

  int startImageStreamCount = 0;
  final List<FlashMode> flashModesSet = [];
  bool throwOnSetFlashMode = false;

  @override
  CameraDescription get description => value.description;

  @override
  Widget buildPreview() => const SizedBox();

  @override
  Future<void> startImageStream(onLatestImageAvailable onAvailable) async {
    startImageStreamCount++;
  }

  @override
  Future<void> stopImageStream() async {}

  @override
  Future<void> setFlashMode(FlashMode mode) async {
    if (throwOnSetFlashMode) {
      throw Exception('Flash unsupported');
    }
    flashModesSet.add(mode);
  }

  @override
  Future<double> getMinZoomLevel() async => 1.0;

  @override
  Future<double> getMaxZoomLevel() async => 4.0;

  @override
  Future<void> setZoomLevel(double zoom) async {}

  @override
  Future<void> dispose() async {
    super.dispose();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
