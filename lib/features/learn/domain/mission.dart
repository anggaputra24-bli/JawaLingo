import '../../../core/content/content_validator.dart';
import '../../../core/content/review_status.dart';

typedef Example = ({String jawa, String arti});

Example exampleFromJson(Map<String, dynamic> json) =>
    (jawa: json['jawa'] as String, arti: json['arti'] as String);

class Mission {
  const Mission({
    required this.missionId,
    required this.order,
    required this.category,
    required this.title,
    required this.objective,
    required this.body,
    required this.examples,
    required this.version,
    required this.reviewStatus,
  });

  Mission.fromJson(Map<String, dynamic> json)
    : missionId = json['missionId'] as String,
      order = json['order'] as int,
      category = json['category'] as String,
      title = json['title'] as String,
      objective = json['objective'] as String,
      body = json['body'] as String,
      examples = [
        for (final e in json['examples'] as List) exampleFromJson(e as Map<String, dynamic>),
      ],
      version = json['version'] as int,
      reviewStatus = ReviewStatus.values.byName(json['reviewStatus'] as String);

  final String missionId;
  final int order;
  final String category;
  final String title;
  final String objective;
  final String body;
  final List<Example> examples;
  final int version;
  final ReviewStatus reviewStatus;

  /// [body] tanpa kalimat yang terpotong, supaya tanda kerja penyusun tidak tampil ke pengguna.
  String get shownBody => body.contains(truncatedMarker)
      ? body.substring(0, body.lastIndexOf('.', body.indexOf(truncatedMarker)) + 1)
      : body;
}
