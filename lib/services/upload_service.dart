
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:photo/utils/constants.dart';

class UploadService 
{
  Future<void> uploadPhoto({
    required Uint8List imageBytes,
    required String comment,
    required double latitude,
    required double longitude,
  }) 
  async 
  {
    final uri = Uri.parse(API_URL);
    final request = http.MultipartRequest('POST', uri);
    request.fields['comment'] = comment;
    request.fields['latitude'] = latitude.toString();
    request.fields['longitude'] = longitude.toString();
    request.files.add(http.MultipartFile.fromBytes(
      'photo', 
      imageBytes,
      filename: 'photo.png',
    ));
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode < 200 || response.statusCode >= 300) 
    {
      throw Exception('Upload failed: ${response.statusCode}');
    }
  }
}