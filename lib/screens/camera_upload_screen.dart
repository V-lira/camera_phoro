import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker_web/image_picker_web.dart';
import 'package:photo/services/location_service.dart';
import 'package:photo/services/upload_service.dart';

class CameraUploadScreen extends StatefulWidget {
  const CameraUploadScreen({super.key});
  @override
  State<CameraUploadScreen> createState() => _CameraUploadScreenState();
}

class _CameraUploadScreenState extends State<CameraUploadScreen> 
{
  final LocationService _locationService = LocationService();
  final UploadService _uploadService = UploadService();
  final TextEditingController _commentController = TextEditingController();
  Uint8List? _imageBytes;
  bool _isUploading = false;
  Future<void> _pickImage() async
  {
    Uint8List? bytesFromPicker = await ImagePickerWeb.getImageAsBytes();
    if (bytesFromPicker != null) 
    {
      setState(() => _imageBytes = bytesFromPicker);
    }
  }

  Future<void> _upload() async 
  {
    if (_imageBytes == null) return;
    setState(() => _isUploading = true);
    try {
      final position = await _locationService.getCurrentLocation();
      await _uploadService.uploadPhoto(
        imageBytes: _imageBytes!,
        comment: _commentController.text,
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (mounted)
       {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Upload successful!!!')),
        );
      }
    } 
    catch (e) 
    {
      if (mounted) 
      {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')),
        );
      }
    } 
    finally
     {
      if (mounted) 
      {
        setState(
          () => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) 
  {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/my_background.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 300,
                    height: 300,
                    color: const Color.fromARGB(31, 0, 0, 0),
                    child: _imageBytes == null
                        ? const Center(child: Text('CLICK "make a photo"'))
                        : Image.memory(_imageBytes!, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 300,
                    child: TextField(
                      controller: _commentController,
                      decoration: const InputDecoration(
                        labelText: 'comment',
                        border: OutlineInputBorder(),
                        fillColor: Color.fromARGB(169, 255, 255, 255),
                        filled: true,
                      ),
                      maxLines: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('make a photo'),
                        onPressed: _pickImage,
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        icon: _isUploading
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.upload),
                        label: Text(
                           _isUploading 
                          ? 'sending...' 
                          : 'send'),
                        onPressed: _isUploading
                         ? null 
                         : _upload,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}