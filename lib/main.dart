import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'core/theme_provider.dart';
import 'presentation/screens/kanban_screen.dart';

void main() {
  runApp(const ProviderScope(child: App()));
}

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'KPI-Drive Kanban',
      theme: appLightTheme(),
      darkTheme: appDarkTheme(),
      themeMode: themeMode, 
      debugShowCheckedModeBanner: false,
      home: const KanbanScreen(),
    );
  }
}
