import 'dart:convert';

import 'package:gradeup/models/course.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Keys

const _kCourses         = 'courses';
const _kDefaultTarget   = 'defaultTargetGPA';
const _kTargetGPA       = 'targetGPA';
const _kOnboardingDone  = 'onboardingDone';

// All persisted app data, returned by AppStorage.load().
class AppStorageData {
  final List<Course> courses;
  final double       targetGPA;
  final double       defaultTargetGPA;
  final bool         onboardingDone;

  const AppStorageData({
    required this.courses,
    required this.targetGPA,
    required this.defaultTargetGPA,
    required this.onboardingDone,
  });
}

// Static helpers for reading/writing all persisted app state.
class AppStorage {
  AppStorage._();

  static Future<AppStorageData> load() async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString(_kCourses);
    List<Course> courses = const [];
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        courses = list
            .map((e) => Course.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        // Corrupt data — start fresh.
        courses = const [];
      }
    }

    final targetGPA      = prefs.getDouble(_kTargetGPA)     ?? 3.0;
    final defaultTarget  = prefs.getDouble(_kDefaultTarget)  ?? 3.0;
    final onboardingDone = prefs.getBool(_kOnboardingDone)   ?? false;

    return AppStorageData(
      courses:          courses,
      targetGPA:        targetGPA,
      defaultTargetGPA: defaultTarget,
      onboardingDone:   onboardingDone,
    );
  }

  static Future<void> saveCourses(List<Course> courses) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCourses, jsonEncode(courses.map((c) => c.toJson()).toList()));
  }

  static Future<void> saveTargetGPA(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kTargetGPA, value);
  }

  static Future<void> saveDefaultTargetGPA(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kDefaultTarget, value);
  }

  // Onboarding

  static Future<void> saveOnboardingDone(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingDone, value);
  }

  static Future<bool> loadOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kOnboardingDone) ?? false;
  }

  // Clear — preserves onboardingDone so onboarding doesn't reappear.
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCourses);
    await prefs.remove(_kTargetGPA);
    await prefs.remove(_kDefaultTarget);
  }
}
