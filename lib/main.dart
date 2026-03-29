import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gradeup/models/course.dart';
import 'package:gradeup/screens/dashboard_screen.dart';
import 'package:gradeup/screens/onboarding_screen.dart';
import 'package:gradeup/screens/impact_ranker_screen.dart';
import 'package:gradeup/screens/rescue_plan_screen.dart';
import 'package:gradeup/screens/settings_screen.dart';
import 'package:gradeup/screens/splash_screen.dart';
import 'package:gradeup/theme/app_colors.dart';
import 'package:gradeup/theme/app_theme.dart';
import 'package:gradeup/utils/app_storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Lock to portrait orientation
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const GradeUpApp());
}

// Root app

class GradeUpApp extends StatelessWidget {
  const GradeUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GradeUp',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const _AppRoot(),
    );
  }
}

// App root: manages splash → main transition

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

// Tracks which step of the launch sequence we are in.
enum _LaunchStep { splash, onboarding, main }

class _AppRootState extends State<_AppRoot> {
  _LaunchStep _step           = _LaunchStep.splash;
  bool        _onboardingDone = false;

  @override
  void initState() {
    super.initState();
    // Load persisted onboarding flag while the splash is showing.
    // The splash delay (~1.5s) is long enough for SharedPreferences to load.
    AppStorage.loadOnboardingDone().then((done) {
      if (done && mounted) setState(() => _onboardingDone = true);
    });
  }

  void _onSplashComplete() {
    setState(() {
      _step = _onboardingDone ? _LaunchStep.main : _LaunchStep.onboarding;
    });
  }

  void _onOnboardingComplete() {
    setState(() {
      _onboardingDone = true;
      _step           = _LaunchStep.main;
    });
    AppStorage.saveOnboardingDone(true);
  }

  @override
  Widget build(BuildContext context) {
    switch (_step) {
      case _LaunchStep.splash:
        return SplashScreen(onComplete: _onSplashComplete);
      case _LaunchStep.onboarding:
        return OnboardingScreen(onComplete: _onOnboardingComplete);
      case _LaunchStep.main:
        return const _MainApp();
    }
  }
}

// Main app with bottom navigation

class _MainApp extends StatefulWidget {
  const _MainApp();

  @override
  State<_MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<_MainApp> {
  int _selectedTab = 0;

  // State lives here, passed down as constructor params. setState only.

  List<Course> _courses = const [];

  double _targetGPA        = 3.0;
  double _defaultTargetGPA = 3.0;

  // Lifecycle

  @override
  void initState() {
    super.initState();
    _loadPersistedData();
  }

  Future<void> _loadPersistedData() async {
    final data = await AppStorage.load();
    if (!mounted) return;
    setState(() {
      _courses          = data.courses;
      _targetGPA        = data.targetGPA;
      _defaultTargetGPA = data.defaultTargetGPA;
    });
  }

  // State mutators

  void _addCourse(Course course) {
    final updated = [..._courses, course];
    setState(() => _courses = updated);
    AppStorage.saveCourses(updated);
  }

  void _editCourse(Course updated) {
    final list = _courses.map((c) => c.id == updated.id ? updated : c).toList();
    setState(() => _courses = list);
    AppStorage.saveCourses(list);
  }

  void _deleteCourse(String id) {
    final list = _courses.where((c) => c.id != id).toList();
    setState(() => _courses = list);
    AppStorage.saveCourses(list);
  }

  void _setTargetGPA(double value) {
    setState(() => _targetGPA = value);
    AppStorage.saveTargetGPA(value);
  }

  void _setDefaultTargetGPA(double value) {
    setState(() {
      _defaultTargetGPA = value;
      _targetGPA        = value;
    });
    AppStorage.saveDefaultTargetGPA(value);
    AppStorage.saveTargetGPA(value);
  }

  void _resetAll() {
    setState(() {
      _courses          = const [];
      _targetGPA        = 3.0;
      _defaultTargetGPA = 3.0;
    });
    AppStorage.clear();
  }

  // Navigation items

  static const _navItems = <BottomNavigationBarItem>[
    BottomNavigationBarItem(
      icon:       Icon(Icons.dashboard_outlined),
      activeIcon: Icon(Icons.dashboard_rounded),
      label:      'Dashboard',
    ),
    BottomNavigationBarItem(
      icon:       Icon(Icons.track_changes_outlined),
      activeIcon: Icon(Icons.track_changes),
      label:      'Rescue',
    ),
    BottomNavigationBarItem(
      icon:       Icon(Icons.bar_chart_outlined),
      activeIcon: Icon(Icons.bar_chart_rounded),
      label:      'Impact',
    ),
    BottomNavigationBarItem(
      icon:       Icon(Icons.tune_outlined),
      activeIcon: Icon(Icons.tune_rounded),
      label:      'Settings',
    ),
  ];

  // Build

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      // Tab 0: Dashboard — real screen
      DashboardScreen(
        courses:        _courses,
        targetGPA:      _targetGPA,
        onAddCourse:    _addCourse,
        onEditCourse:   _editCourse,
        onDeleteCourse: _deleteCourse,
      ),
      // Tab 1: Rescue Plan
      RescuePlanScreen(
        courses:             _courses,
        targetGPA:           _targetGPA,
        onTargetGPAChanged:  _setTargetGPA,
      ),
      // Tab 2: Impact Ranker
      ImpactRankerScreen(
        courses: _courses,
      ),
      // Tab 3: Settings
      SettingsScreen(
        defaultTargetGPA:     _defaultTargetGPA,
        onSetDefaultTargetGPA: _setDefaultTargetGPA,
        onResetAll:            _resetAll,
      ),
    ];

    return Scaffold(
      // IndexedStack keeps each tab alive between switches
      body: IndexedStack(index: _selectedTab, children: screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedTab,
          onTap: (i) => setState(() => _selectedTab = i),
          items: _navItems,
        ),
      ),
    );
  }
}

