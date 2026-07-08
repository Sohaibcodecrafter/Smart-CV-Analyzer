import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String?> uploadCV(String uid, File file) async {
    try {
      final fileName = path.basename(file.path);
      final ref = _storage.ref().child('users/$uid/cvs/$fileName');

      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;

      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading CV: $e');
      return null;
    }
  }

  Future<String?> uploadProfileImage(String uid, File file) async {
    try {
      final ref = _storage.ref().child('users/$uid/profile_image.jpg');
      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading profile image: $e');
      return null;
    }
  }
}
