import '../../../core/content/review_status.dart';
import '../../learn/domain/mission.dart';

class DictionaryEntry {
  DictionaryEntry.fromJson(Map<String, dynamic> json)
    : wordId = json['wordId'] as String,
      artiIndonesia = json['artiIndonesia'] as String,
      category = json['category'] as String,
      ngoko = json['ngoko'] as String?,
      krama = json['krama'] as String?,
      istilahJawa = json['istilahJawa'] as String?,
      honorific = json['honorific'] as String?,
      aksara = Map<String, String>.from(json['aksara'] as Map? ?? const {}),
      usage = json['usage'] as String?,
      example = exampleFromJson(json['example'] as Map<String, dynamic>),
      source = json['source'] as String?,
      reviewStatus = ReviewStatus.values.byName(json['reviewStatus'] as String);

  final String wordId;
  final String artiIndonesia;

  /// `umum` punya ngoko dan krama; `budaya` hanya punya [istilahJawa].
  final String category;
  final String? ngoko;
  final String? krama;
  final String? istilahJawa;
  final String? honorific;

  /// Tulisan aksara Jawa untuk tiap bentuk yang ada; kuncinya `ngoko`, `krama`, `istilahJawa`, dan
  /// `honorific`. Tulisannya draf sampai [reviewStatus] disetujui.
  final Map<String, String> aksara;
  final String? usage;
  final Example example;
  final String? source;
  final ReviewStatus reviewStatus;

  /// Bentuk Jawa yang tercatat, dengan kunci yang sama seperti [aksara].
  Map<String, String> get forms => {
    'ngoko': ?ngoko,
    'krama': ?krama,
    'istilahJawa': ?istilahJawa,
    'honorific': ?honorific,
  };
}
