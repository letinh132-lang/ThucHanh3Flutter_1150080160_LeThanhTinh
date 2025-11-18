import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/book.dart';

class ApiService {
  ApiService._();
  static final instance = ApiService._();

  Future<List<Book>> fetchBooks() async {
    final url = Uri.parse("https://gutendex.com/books/?topic=fiction");
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception("Lỗi API");

    final data = jsonDecode(res.body);
    final results = (data["results"] as List).cast<Map<String, dynamic>>();

    final assetPaths = [
      "assets/books/sample1.txt",
      "assets/books/sample2.txt",
      "assets/books/sample3.txt",
    ];

    final List<Book> books = [];
    for (int i = 0; i < results.length && i < assetPaths.length; i++) {
      books.add(Book.fromApiJson(results[i], assetPath: assetPaths[i]));
    }
    return books;
  }
}
