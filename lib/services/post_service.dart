import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/post.dart';

class PostService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration _timeout = Duration(seconds: 10);

  /// GET /posts
  Future<List<Post>> fetchPosts() async {
    return _guard(() async {
      // 1. Buat alamat
      final uri = Uri.parse('$_baseUrl/posts');
      // 2. Kirim request
      final response = await http.get(uri).timeout(_timeout);
      // 3. Cek status code
      if (response.statusCode != 200) {
        throw Exception('Gagal memuat pengumuman (kode ${response.statusCode})');
      }
      // 4. Ubah JSON menjadi objek
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((e) => Post.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  /// GET /posts/{id}/comments
  Future<List<Comment>> fetchComments(int postId) async {
    return _guard(() async {
      final uri = Uri.parse('$_baseUrl/posts/$postId/comments');
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw Exception('Gagal memuat komentar (kode ${response.statusCode})');
      }
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((e) => Comment.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  /// POST /posts
  Future<Post> createPost({
    required String title,
    required String body,
    int userId = 1,
  }) async {
    return _guard(() async {
      final uri = Uri.parse('$_baseUrl/posts');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({
              'title': title,
              'body': body,
              'userId': userId,
            }),
          )
          .timeout(_timeout);
      if (response.statusCode != 201) {
        throw Exception('Gagal membuat pengumuman (kode ${response.statusCode})');
      }
      return Post.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    });
  }

  /// Mengubah error jaringan menjadi pesan yang ramah pengguna.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on TimeoutException {
      throw Exception('Koneksi timeout. Silakan coba lagi.');
    } on http.ClientException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on FormatException {
      throw Exception('Format data dari server tidak valid.');
    }
  }
}