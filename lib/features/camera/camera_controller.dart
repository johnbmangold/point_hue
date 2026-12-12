import 'dart:developer' as developer;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'camera_controller.freezed.dart';
part 'camera_controller.g.dart';

@freezed
abstract class CameraState with _$CameraState {
  const factory CameraState({
    required CameraController controller,
    @Default(0) int currentCameraIndex,
    @Default(false) bool isFlashOn,
  }) = _CameraState;
}

@riverpod
class CameraNotifier extends _$CameraNotifier {
  @override
  Future<CameraState?> build() async {
    ref.onDispose(() {
      final controller = state.value?.controller;
      if (controller != null) {
        _stopStreamSafely(controller);
        controller.dispose();
      }
    });

    return _initialize();
  }

  Future<CameraState?> _initialize({int? index}) async {
    final status = await Permission.camera.request();
    if (!status.isGranted) return null;

    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      throw StateError('No cameras available on this device.');
    }

    int cameraIndex;
    if (index != null) {
      cameraIndex = index % cameras.length;
    } else {
      final backCameraIndex = cameras.indexWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
      );
      cameraIndex = backCameraIndex != -1 ? backCameraIndex : 0;
    }

    final controller = CameraController(
      cameras[cameraIndex],
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await controller.initialize();
      return CameraState(
        controller: controller,
        currentCameraIndex: cameraIndex,
      );
    } catch (e, s) {
      await controller.dispose();
      developer.log(
        'Error initializing camera',
        name: 'point_hue.camera',
        error: e,
        stackTrace: s,
      );
      rethrow;
    }
  }

  Future<void> switchCamera() async {
    final currentState = state.value;
    if (currentState == null) return;

    final cameras = await availableCameras();
    if (cameras.length < 2) return;

    final nextIndex = (currentState.currentCameraIndex + 1) % cameras.length;

    // Stop stream and dispose old controller.
    await _stopStreamSafely(currentState.controller);
    await currentState.controller.dispose();

    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _initialize(index: nextIndex));
  }

  Future<void> toggleFlash() async {
    final currentState = state.value;
    if (currentState == null || !currentState.controller.value.isInitialized) {
      return;
    }

    final newFlashMode = !currentState.isFlashOn;

    try {
      await currentState.controller.setFlashMode(
        newFlashMode ? FlashMode.torch : FlashMode.off,
      );
      state = AsyncData(currentState.copyWith(isFlashOn: newFlashMode));
    } catch (e, s) {
      developer.log(
        'Error toggling flash',
        name: 'point_hue.camera',
        error: e,
        stackTrace: s,
      );
    }
  }

  /// Safely stops the image stream if it is active.
  Future<void> _stopStreamSafely(CameraController controller) async {
    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
    } catch (e, s) {
      developer.log(
        'Error stopping image stream',
        name: 'point_hue.camera',
        error: e,
        stackTrace: s,
      );
    }
  }
}
