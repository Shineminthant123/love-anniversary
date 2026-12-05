import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PhotoHelper {
  static final ImagePicker _picker = ImagePicker();

  /// Picks an image from the gallery and saves a persistent copy in app docs.
  static Future<String?> pickAndSaveImage({
    required String prefix,
    double maxWidth = 900,
  }) async {
    final xfile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: maxWidth,
      imageQuality: 85,
    );
    if (xfile == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final fileName = '${prefix}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final target = File('${dir.path}/$fileName');
    await File(xfile.path).copy(target.path);
    return target.path;
  }
}
