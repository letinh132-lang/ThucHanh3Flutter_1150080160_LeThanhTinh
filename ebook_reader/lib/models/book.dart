class Book {
  final String id;
  final String title;
  final String author;
  final String description;
  final String coverUrl;
  final String assetPath;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.coverUrl,
    required this.assetPath,
  });

  factory Book.fromApiJson(Map<String, dynamic> json, {required String assetPath}) {
    final authors = (json['authors'] as List?) ?? [];
    String author = 'Unknown';
    if (authors.isNotEmpty && authors.first is Map) {
      author = (authors.first['name'] as String?) ?? 'Unknown';
    }

    final formats = (json['formats'] as Map?) ?? {};
    final cover = (formats['image/jpeg'] as String?) ?? '';

    final title = json['title'] ?? 'Untitled';
    final subjects = (json['subjects'] as List?) ?? [];
    final description = subjects.isNotEmpty
        ? subjects.take(2).join(" • ")
        : 'Không có mô tả.';

    return Book(
      id: json['id'].toString(),
      title: title,
      author: author,
      description: description,
      coverUrl: cover,
      assetPath: assetPath,
    );
  }
}
