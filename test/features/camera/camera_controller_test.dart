import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:point_hue/features/camera/camera_controller.dart';

import '../../helpers/fake_camera_controller.dart';

class FakeCameraNotifier extends CameraNotifier {
  final CameraController _controller;
  final bool _isFlashOn;
  final int _currentCameraIndex;

  FakeCameraNotifier(
    this._controller, {
    this._isFlashOn = false,
    this._currentCameraIndex = 0,
  });

  @override
  Future<CameraState?> build() async {
    return CameraState(
      controller: _controller,
      isFlashOn: _isFlashOn,
      currentCameraIndex: _currentCameraIndex,
    );
  }

  @override
  Future<void> switchCamera() async {
    final currentState = state.value;
    if (currentState == null) return;
    state = AsyncData(
      currentState.copyWith(
        currentCameraIndex: (currentState.currentCameraIndex + 1) % 2,
      ),
    );
  }
}

void main() {
  late ProviderContainer container;
  late FakeCameraController mockController;

  setUp(() {
    mockController = FakeCameraController();

    container = ProviderContainer(
      overrides: [
        cameraProvider.overrideWith(() => FakeCameraNotifier(mockController)),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('CameraNotifier (Fake) initializes successfully', () async {
    // Keep provider alive
    container.listen(cameraProvider, (_, _) {});

    // Wait for initialization
    await container.read(cameraProvider.future);

    final state = container.read(cameraProvider);

    expect(state.value, isNotNull);
    expect(state.value?.controller, mockController);
    expect(state.value?.isFlashOn, false);
    expect(state.value?.currentCameraIndex, 0);
  });

  test('toggleFlash sets torch/off on controller and updates state', () async {
    // Keep provider alive
    container.listen(cameraProvider, (_, _) {});

    // Wait for initialization
    await container.read(cameraProvider.future);
    final notifier = container.read(cameraProvider.notifier);

    // Initial state check
    expect(container.read(cameraProvider).value?.isFlashOn, false);

    // Toggle Flash on
    await notifier.toggleFlash();
    expect(container.read(cameraProvider).value?.isFlashOn, true);
    expect(mockController.flashModesSet, [FlashMode.torch]);

    // Toggle Flash off
    await notifier.toggleFlash();
    expect(container.read(cameraProvider).value?.isFlashOn, false);
    expect(mockController.flashModesSet, [FlashMode.torch, FlashMode.off]);
  });

  test('toggleFlash leaves state unchanged when controller throws', () async {
    container.listen(cameraProvider, (_, _) {});
    await container.read(cameraProvider.future);

    mockController.throwOnSetFlashMode = true;
    await container.read(cameraProvider.notifier).toggleFlash();

    expect(container.read(cameraProvider).value?.isFlashOn, false);
  });

  test('switchCamera switches camera index in FakeCameraNotifier', () async {
    // Keep provider alive
    container.listen(cameraProvider, (_, _) {});

    // Wait for initialization
    await container.read(cameraProvider.future);
    final notifier = container.read(cameraProvider.notifier);

    // Initial state check
    expect(container.read(cameraProvider).value?.currentCameraIndex, 0);

    // Switch Camera
    await notifier.switchCamera();

    // Verify state change
    expect(container.read(cameraProvider).value?.currentCameraIndex, 1);

    // Switch Camera back
    await notifier.switchCamera();
    expect(container.read(cameraProvider).value?.currentCameraIndex, 0);
  });
}
