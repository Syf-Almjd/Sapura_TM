// ignore_for_file: depend_on_referenced_packages
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sapura_tm/src/config/theme/app_theme.dart';
import 'package:sapura_tm/src/data/remote/RemoteData_cubit/RemoteData_cubit.dart';
import 'package:sapura_tm/src/data/task_source.dart';
import 'package:sapura_tm/src/domain/models/TaskModel.dart';
import 'package:sapura_tm/src/presentation/Cubits/appNavi_cubit/navi_cubit.dart';
import 'package:sapura_tm/src/presentation/Modules/Authentication/AuthenticationLayout.dart';
import 'package:sapura_tm/src/presentation/Modules/Home/HomePage.dart';
import 'package:sapura_tm/src/presentation/Modules/Tasks/addTasks/addTasksPage.dart';
import 'package:sapura_tm/src/presentation/Modules/Tasks/allTask/TasksPage.dart';
import 'package:sapura_tm/src/presentation/Modules/Tasks/searchTasks/searchTaskPage.dart';
import 'package:sapura_tm/src/presentation/Modules/Tasks/updateTasks/editTaskPage.dart';

/// Renders every screen in light and dark at 2x with fake data.
/// RENDER_PREFIX=/tmp/after flutter test test/screens_render_test.dart

final _tasks = [
  Task(id: '1', project: 'Pipeline Survey', task: 'Inspect valve station 4', assignedTo: 'admin', dateFrom: '2026-12-01', dateTo: '2026-12-09', status: 'In Process'),
  Task(id: '2', project: 'Pipeline Survey', task: 'Upload weld reports', assignedTo: 'Layla', dateFrom: '2026-11-20', dateTo: '2026-11-28', status: 'Closed'),
  Task(id: '3', project: 'Offshore Rig 12', task: 'Safety checklist review', assignedTo: 'Omar', dateFrom: '2026-12-05', dateTo: '2026-12-15', status: 'Open'),
  Task(id: '4', project: 'Warehouse Audit', task: 'Count spare parts', assignedTo: 'admin', dateFrom: '2026-12-02', dateTo: '2026-12-04', status: 'Open'),
  Task(id: '5', project: 'Offshore Rig 12', task: 'Order replacement gaskets', assignedTo: 'Layla', dateFrom: '2026-12-03', dateTo: '2026-12-12', status: 'In Process'),
];

class _Fake implements TaskSource {
  _Fake({this.error = false});
  final bool error;
  @override
  Stream<List<Task>> watchTasks() => error
      ? Stream.error('offline')
      : Stream.value(_tasks);
  @override
  Future<List<String>> statuses() async => ['Closed', 'In Process', 'Open'];
  @override
  Future<List<String>> users() async => ['admin', 'Layla', 'Omar'];
}

bool _fontsLoaded = false;

Future<void> _loadFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  final root = Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/flutter';
  ByteData b(String p) => ByteData.sublistView(File(p).readAsBytesSync());
  final fonts = '$root/bin/cache/artifacts/material_fonts';
  final r = FontLoader('Roboto')
    ..addFont(Future.value(b('$fonts/Roboto-Regular.ttf')))
    ..addFont(Future.value(b('$fonts/Roboto-Medium.ttf')))
    ..addFont(Future.value(b('$fonts/Roboto-Bold.ttf')));
  await r.load();
  final i = FontLoader('MaterialIcons')
    ..addFont(Future.value(b('$fonts/MaterialIcons-Regular.otf')));
  await i.load();
}

Future<void> _drain(WidgetTester tester) async {
  await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('screens render in light and dark', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final prefix = Platform.environment['RENDER_PREFIX'];
    final key = GlobalKey();

    final screens = <String, (Widget, TaskSource)>{
      'login': (const SignLayout(), _Fake()),
      'home': (const HomePage(), _Fake()),
      'tasks': (const TasksPage(), _Fake()),
      'search': (const SearchTasks(taskName: 'rig'), _Fake()),
      'empty': (const SearchTasks(taskName: 'zzz'), _Fake()),
      'error': (const TasksPage(), _Fake(error: true)),
      'add': (const AddTaskPage(), _Fake()),
      'edit': (EditTaskPage(task: _tasks.first), _Fake()),
    };

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final e in screens.entries) {
        TaskSource.instance = e.value.$2;
        await tester.pumpWidget(RepaintBoundary(
          key: key,
          child: MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => RemoteDataCubit()),
              BlocProvider(create: (_) => NaviCubit()),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: mode,
              home: e.value.$1,
            ),
          ),
        ));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 150));
        }
        expect(tester.takeException(), isNull, reason: '${e.key} $mode');
        if (prefix != null) {
          await tester.runAsync(() async {
            final b = key.currentContext!.findRenderObject()
                as RenderRepaintBoundary;
            final img = await b.toImage(pixelRatio: 2);
            final d = await img.toByteData(format: ui.ImageByteFormat.png);
            File('${prefix}_${e.key}_${mode.name}.png')
                .writeAsBytesSync(d!.buffer.asUint8List());
          });
        }
      }
    }
    await _drain(tester);
  });

  testWidgets('search filters by contains, case-insensitive', (tester) async {
    await _loadFonts();
    TaskSource.instance = _Fake();
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => RemoteDataCubit()),
        BlocProvider(create: (_) => NaviCubit()),
      ],
      child: MaterialApp(
          theme: AppTheme.light, home: const SearchTasks(taskName: 'RIG')),
    ));
    await tester.pump();
    await tester.pump();
    expect(find.text('Safety checklist review'), findsOneWidget);
    expect(find.text('Order replacement gaskets'), findsOneWidget);
    expect(find.text('Count spare parts'), findsNothing);
    await _drain(tester);
  });
}
