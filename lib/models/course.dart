import 'package:gradeup/models/grading_scale.dart';

class Course {
  final String id;
  final String name;
  final int credits;          // 1–6 credit hours
  final String? letterGrade;  // null = not graded yet

  const Course({
    required this.id,
    required this.name,
    required this.credits,
    this.letterGrade,
  });

  /// Grade points on the Turkish scale. Returns 0.0 when not graded.
  double get gradePoints => GradingScale.pointsFor(letterGrade);

  bool get isGraded => letterGrade != null;

  // Pass clearGrade: true to null out letterGrade.
  Course copyWith({
    String? name,
    int? credits,
    String? letterGrade,
    bool clearGrade = false,
  }) {
    return Course(
      id: id,
      name: name ?? this.name,
      credits: credits ?? this.credits,
      letterGrade: clearGrade ? null : (letterGrade ?? this.letterGrade),
    );
  }

  // JSON serialization for SharedPreferences.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'credits': credits,
        if (letterGrade != null) 'letterGrade': letterGrade,
      };

  // Inverse of toJson().
  factory Course.fromJson(Map<String, dynamic> json) => Course(
        id: json['id'] as String,
        name: json['name'] as String,
        credits: json['credits'] as int,
        letterGrade: json['letterGrade'] as String?,
      );

  @override
  String toString() =>
      'Course(id: $id, name: $name, credits: $credits, grade: $letterGrade)';
}
