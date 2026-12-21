import 'package:flutter/material.dart';

import 'screens/mode_select_screen.dart';
import 'theme/app_theme.dart';

class MatheJeopardyApp extends StatelessWidget {
  const MatheJeopardyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MatheJeopardy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: const ModeSelectScreen(),
    );
  }
}
