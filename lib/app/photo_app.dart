import 'package:flutter/material.dart';
import 'package:photo/screens/camera_upload_screen.dart';

class PhotoApp extends StatelessWidget 
{
  const PhotoApp({super.key});

  @override
  Widget build(BuildContext context) 
  {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Camera Upload',
      home: const CameraUploadScreen(),
    );
  }
}