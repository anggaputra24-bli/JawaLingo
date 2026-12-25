import '../../../core/content/review_status.dart';

class Article {
  Article.fromJson(Map<String, dynamic> json)
    : articleId = json['articleId'] as String,
      name = json['name'] as String,
      category = json['category'] as String,
      title = json['title'] as String,
      body = json['body'] as String,
      wordIds = List<String>.from(json['wordIds'] as List),
      source = json['source'] as String?,
      version = json['version'] as int,
      reviewStatus = ReviewStatus.values.byName(json['reviewStatus'] as String);

  final String articleId;
  final String name;
  final String category;
  final String title;
  final String body;

  /// Istilah terkait; menunjuk ke wordId di kamus.
  final List<String> wordIds;
  final String? source;
  final int version;
  final ReviewStatus reviewStatus;
}
