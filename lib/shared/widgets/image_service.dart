import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  // ─────────────────────────────────────────
  // PICK IMAGE FROM GALLERY
  // ─────────────────────────────────────────
  static Future<File?> pickFromGallery() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (pickedFile == null) {
        debugPrint('ℹ️ User cancelled image picker');
        return null;
      }

      debugPrint('✅ Image picked: ${pickedFile.path}');
      return File(pickedFile.path);
    } catch (e) {
      debugPrint('❌ pickFromGallery error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────
  // PICK IMAGE FROM CAMERA
  // ─────────────────────────────────────────
  static Future<File?> pickFromCamera() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (pickedFile == null) return null;
      return File(pickedFile.path);
    } catch (e) {
      debugPrint('❌ pickFromCamera error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────
  // PICK MULTIPLE IMAGES
  // ─────────────────────────────────────────
  static Future<List<File>> pickMultipleImages() async {
    try {
      final List<XFile> pickedFiles = await _picker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      return pickedFiles.map((f) => File(f.path)).toList();
    } catch (e) {
      debugPrint('❌ pickMultipleImages error: $e');
      return [];
    }
  }

  // ─────────────────────────────────────────
  // SHOW BOTTOM SHEET TO CHOOSE SOURCE
  // ─────────────────────────────────────────
  static Future<File?> showImageSourceSheet(
      BuildContext context) async {
    File? result;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius:
          BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Image Source',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      Navigator.pop(ctx);
                      result = await pickFromGallery();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F4F0),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            '🖼️',
                            style: TextStyle(fontSize: 32),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Gallery',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      Navigator.pop(ctx);
                      result = await pickFromCamera();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F4F0),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            '📷',
                            style: TextStyle(fontSize: 32),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Camera',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return result;
  }
}