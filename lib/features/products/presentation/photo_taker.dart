import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Takes a photo with the phone's camera app; null when cancelled. A
/// provider so tests can stand in for the camera.
final photoTakerProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.camera,
      // Plenty for a card, and well under the POS's 2 MB.
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 82,
    );
    return photo?.readAsBytes();
  },
);
