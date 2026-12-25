import 'dart:convert';

import '../../features/culture/domain/article.dart';
import '../../features/dictionary/domain/dictionary_entry.dart';
import '../../features/learn/domain/mission.dart';
import '../../features/learn/domain/question.dart';

/// Seluruh materi lokal.
class Content {
  const Content({
    required this.missions,
    required this.questions,
    required this.dictionary,
    required this.articles,
  });

  final List<Mission> missions;
  final List<Question> questions;
  final List<DictionaryEntry> dictionary;
  final List<Article> articles;

  List<Question> questionsOf(String missionId) => [
    for (final question in questions)
      if (question.missionId == missionId) question,
  ];

  /// [read] membaca isi berkas dari path-nya: `rootBundle.loadString` di aplikasi, `File` di alat.
  static Future<Content> load(Future<String> Function(String path) read) async {
    Future<List<T>> list<T>(String name, T Function(Map<String, dynamic>) fromJson) async => [
      for (final item in jsonDecode(await read('assets/content/$name.json')) as List)
        fromJson(item as Map<String, dynamic>),
    ];
    return Content(
      missions: await list('missions', Mission.fromJson),
      questions: await list('questions', Question.fromJson),
      dictionary: await list('dictionary', DictionaryEntry.fromJson),
      articles: await list('articles', Article.fromJson),
    );
  }
}
