import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class CameraService 
{
  List<CameraDescription>? _cameras;
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  bool get isCameraReady => _controller != null && _controller!.value.isInitialized;

  Future<void> initializeCamera() async 
  {
    _cameras = await availableCameras();
    if (_cameras!.isEmpty) return;
    _controller = CameraController(
      _cameras!.first,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    _initializeControllerFuture = _controller!.initialize();
  }

  Future<XFile> takePicture() async 
  {
    if (!isCameraReady) 
    {
      throw Exception('Camera is not ready');
    }
    return await _controller!.takePicture();
  }

  Widget buildCameraPreview() 
  {
    if (_controller == null) {
      return const Center(
        child: Text('No camera available', style: TextStyle(color: Color.fromARGB(255, 255, 255, 255))),
      );
    }

    return Container(
      color: const Color.fromARGB(255, 0, 0, 0),
      child: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) 
        {
          if (snapshot.connectionState == ConnectionState.done) 
          {
            return CameraPreview(_controller!);
          }
          else if (snapshot.hasError) 
          {
            return Center(child: Text('Camera error: ${snapshot.error}'));
          } 
          else 
          {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  void dispose() 
  {
    _controller?.dispose();
  }
}