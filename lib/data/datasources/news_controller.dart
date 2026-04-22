import 'dart:convert';
import 'package:myfschools/data/datasources/api_service.dart';

class News {
  final int newsID;
  final String title;
  final String content;
  final String author;
  final String createdAt;
  final String status;

  News({
    required this.newsID,
    required this.title,
    required this.content,
    required this.author,
    required this.createdAt,
    required this.status,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      newsID: json['newsID'] ?? 0,
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      author: json['author'] ?? 'Admin',
      createdAt: json['createdAt']?.toString() ?? '',
      status: json['status'] ?? 'ACTIVE',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'author': author,
      'status': status,
    };
  }
}

class NewsController {
  Future<List<News>> fetchAllNews() async {
    try {
      final response = await ApiService.get('/news');
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => News.fromJson(json)).toList();
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Cannot fetch news: $e');
    }
  }

  Future<bool> addNews(News news) async {
    try {
      final response = await ApiService.post('/news', news.toJson());
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return result['status'] == 'success';
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateNews(News news) async {
    try {
      final response = await ApiService.put('/news/${news.newsID}', news.toJson());
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return result['status'] == 'success';
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteNews(int id) async {
    try {
      final response = await ApiService.delete('/news/$id');
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return result['status'] == 'success';
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
