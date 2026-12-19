import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:notee/core/network/api_client.dart';
import 'package:notee/core/network/token_storage.dart';
import 'package:notee/core/theme/app_theme.dart';
import 'package:notee/core/theme/theme_provider.dart';
import 'package:notee/features/authentication/data/models/user_model.dart';
import 'package:notee/features/authentication/data/repositories/auth_repository.dart';
import 'package:notee/features/authentication/presentation/providers/auth_provider.dart';
import 'package:notee/features/authentication/presentation/screens/onboarding_screen.dart';
import 'package:notee/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:notee/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:notee/features/settings/presentation/screens/settings_screen.dart';
import 'package:notee/features/tasks/data/models/task_model.dart';
import 'package:notee/features/tasks/data/repositories/task_repository.dart';
import 'package:notee/features/tasks/presentation/providers/task_provider.dart';
import 'package:notee/features/tasks/presentation/screens/all_tasks_screen.dart';

class _MemTokenStore implements SecureTokenStore {
  String? _token = 'preview-token';
  @override
  Future<void> clearToken() async => _token = null;
  @override
  Future<bool> isOnboardingSeen() async => true;
  @override
  Future<void> markOnboardingSeen() async {}
  @override
  Future<String?> readRememberedEmail() async => null;
  @override
  Future<String?> readToken() async => _token;
  @override
  Future<void> saveRememberedEmail(String? email) async {}
  @override
  Future<void> saveToken(String token) async => _token = token;
}

class _PreviewAuthRepo extends AuthRepository {
  _PreviewAuthRepo(super.api);
  @override
  Future<UserModel> getMe() async => UserModel(
        id: 'u1',
        name: 'Jane Doe',
        email: 'jane@notee.app',
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      );
}

class _PreviewTaskRepo extends TaskRepository {
  _PreviewTaskRepo(super.api);

  @override
  Future<TaskPageResult> fetchTasks({
    int page = 1,
    int limit = 50,
    String? search,
    TaskStatusFilter status = TaskStatusFilter.all,
    TaskPriority? priority,
    DateTime? dateFrom,
    DateTime? dateTo,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 14, 30);
    final tomorrow = DateTime(now.year, now.month, now.day + 1, 9, 30);
    final inThreeDays = DateTime(now.year, now.month, now.day + 3, 18, 0);
    final yesterday = DateTime(now.year, now.month, now.day - 1, 17, 0);

    final tasks = [
      TaskModel(
        id: 't1',
        userId: 'u1',
        title: 'Finalize UI design notes',
        description: 'Review spacing, typography, and dark theme contrast',
        priority: TaskPriority.high,
        dueDate: today,
        isCompleted: false,
        completedAt: null,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now,
      ),
      TaskModel(
        id: 't2',
        userId: 'u1',
        title: 'Pick up groceries & espresso beans',
        description: 'Oat milk, fresh berries, medium roast beans',
        priority: TaskPriority.medium,
        dueDate: tomorrow,
        isCompleted: false,
        completedAt: null,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
      ),
      TaskModel(
        id: 't3',
        userId: 'u1',
        title: 'Morning run in the park',
        description: '5 km easy recovery pace',
        priority: TaskPriority.low,
        dueDate: today,
        isCompleted: true,
        completedAt: now.subtract(const Duration(hours: 3)),
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
      ),
      TaskModel(
        id: 't4',
        userId: 'u1',
        title: 'Renew gym membership',
        description: 'Confirm annual billing plan before weekend',
        priority: TaskPriority.high,
        dueDate: yesterday,
        isCompleted: false,
        completedAt: null,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now,
      ),
      TaskModel(
        id: 't5',
        userId: 'u1',
        title: 'Plan weekend hike route',
        description: 'Download offline trail map',
        priority: TaskPriority.low,
        dueDate: inThreeDays,
        isCompleted: false,
        completedAt: null,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    return TaskPageResult(
      tasks: tasks,
      summary: const TaskSummary(
        total: 5,
        pending: 4,
        completed: 1,
        overdue: 1,
        upcoming: 3,
      ),
      page: 1,
      totalPages: 1,
      totalItems: tasks.length,
      hasNextPage: false,
    );
  }
}

Future<void> _loadPreviewFonts() async {
  // Load Lucide icon font from package assets so icons render instead of tofu boxes
  final lucideLoader = FontLoader('packages/lucide_icons_flutter/Lucide');
  lucideLoader.addFont(
    rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
  );
  await lucideLoader.load();

  final segoeRegular = File(r'C:\Windows\Fonts\segoeui.ttf');
  final segoeSemi = File(r'C:\Windows\Fonts\segoeuisl.ttf');
  final segoeBold = File(r'C:\Windows\Fonts\segoeuib.ttf');

  Future<void> registerFamily(String familyName) async {
    final loader = FontLoader(familyName);
    for (final file in [segoeRegular, segoeSemi, segoeBold]) {
      if (file.existsSync()) {
        final bytes = await file.readAsBytes();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
    }
    await loader.load();
  }

  for (final family in [
    'PreviewSans',
    'Inter',
    'Inter_regular',
    'Inter_medium',
    'Inter_semiBold',
    'Inter_bold',
  ]) {
    await registerFamily(family);
  }
}

ThemeData _withPreviewFont(ThemeData base) {
  final textTheme = base.textTheme.apply(fontFamily: 'PreviewSans');
  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: base.appBarTheme.copyWith(
      titleTextStyle:
          base.appBarTheme.titleTextStyle?.copyWith(fontFamily: 'PreviewSans'),
    ),
    textButtonTheme: TextButtonThemeData(
      style: base.textButtonTheme.style?.copyWith(
        textStyle: WidgetStateProperty.all(
          textTheme.labelLarge?.copyWith(fontFamily: 'PreviewSans'),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: base.outlinedButtonTheme.style?.copyWith(
        textStyle: WidgetStateProperty.all(
          textTheme.labelLarge?.copyWith(fontFamily: 'PreviewSans'),
        ),
      ),
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      hintStyle:
          base.inputDecorationTheme.hintStyle?.copyWith(fontFamily: 'PreviewSans'),
      labelStyle:
          base.inputDecorationTheme.labelStyle?.copyWith(fontFamily: 'PreviewSans'),
    ),
  );
}

Future<void> _captureWidget(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String filename,
) async {
  final boundary = boundaryKey.currentContext!.findRenderObject()!
      as RenderRepaintBoundary;
  final ui.Image image = await boundary.toImage(pixelRatio: 2.0);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  final outDir = Directory('../screenshots');
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }
  final outFile = File('${outDir.path}/$filename');
  await outFile.writeAsBytes(byteData!.buffer.asUint8List());
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await _loadPreviewFonts();
  });

  testWidgets('Render Notee screenshots in Light and Dark themes', (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final store = _MemTokenStore();
    final api = ApiClient(tokenStorage: store);
    final auth = AuthProvider(
      repository: _PreviewAuthRepo(api),
      tokenStorage: store,
    );
    await auth.initialize();
    final tasks = TaskProvider(_PreviewTaskRepo(api));
    final theme = ThemeProvider();

    Future<void> pumpAndSave(
      Widget child,
      ThemeData themeData,
      String filename,
    ) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider.value(value: tasks),
            ChangeNotifierProvider.value(value: theme),
          ],
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: _withPreviewFont(themeData),
              home: child,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() => _captureWidget(tester, key, filename));
    }

    await pumpAndSave(
      const OnboardingScreen(),
      AppTheme.light(),
      '01_onboarding_light.png',
    );
    await pumpAndSave(
      const DashboardScreen(),
      AppTheme.light(),
      '02_dashboard_light.png',
    );
    await pumpAndSave(
      const DashboardScreen(),
      AppTheme.dark(),
      '03_dashboard_dark.png',
    );
    await pumpAndSave(
      const AllTasksScreen(),
      AppTheme.dark(),
      '04_all_tasks_dark.png',
    );
    await pumpAndSave(
      const CalendarScreen(),
      AppTheme.light(),
      '05_calendar_light.png',
    );
    await pumpAndSave(
      const SettingsScreen(),
      AppTheme.dark(),
      '06_settings_dark.png',
    );
  });
}
