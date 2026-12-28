import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:art_marketplace/services/image_picker_service.dart';
//import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:art_marketplace/services/storage_service.dart';
import 'package:art_marketplace/services/post_service.dart';
import 'package:art_marketplace/models/post.dart';

class PostProvider extends ChangeNotifier {
  final imagePickerService _imagePickerService = imagePickerService();
  final storageService _storageService = storageService();
  final PostService _postService = PostService();
  File? _selectedImage;
  bool _isLoading = false;
  File? get selectedImage => _selectedImage;
  bool get isLoading => _isLoading;
  List<Post> posts = [];
  // Post? post;

  String? _error;
  String? get error => _error;
  Future<void> pickImage() async {
    File? imageFile = await _imagePickerService.pickImage();
    if (imageFile != null) {
      _selectedImage = imageFile;
      notifyListeners();
    }
  }

  Future<bool> createPost(
    String description,
    String title,
    double price,
  ) async {
    if (_selectedImage == null) {
      _error = 'an error ocurred';
      return false;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final imageUrl = await _storageService.uploadPost(_selectedImage!);

      await _postService.createpost(
        imageUrl: imageUrl,
        title: title,
        price: price,
        description: description,
      );

      return true;
    } on Exception catch (e) {
      _error = 'Error creating post';
      print("Error creating post: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFeedPosts() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      posts = await _postService.fetchFeedPosts().timeout(
        const Duration(seconds: 15),
      );
    } on TimeoutException {
      _error = 'Connection error, try again.';
    } catch (e) {
      _error = 'an error occurred ,please check your internet connection';
      debugPrint(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  //   Future<void> initPost(Post initpost) async {
  //     post = initpost;
  //  _error = null;
  //     notifyListeners();
  //     if (initpost.profile == null) {
  //       await getPostInfo(initpost.id);
  //     }
  //   }

  //   Future<void> getPostInfo(String id) async {
  //     _error = null;
  //     _isLoading = true;
  //     notifyListeners();
  //     try {
  //       post = await _postService.getPostInfo(id);
  //     } catch (e) {
  //       _error = ' error occurred';
  //       debugPrint('error occurred:$e');
  //     } finally {
  //       _isLoading = false;
  //       notifyListeners();
  //     }
  //   }
}
