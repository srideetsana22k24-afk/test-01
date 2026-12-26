import 'package:flutter/material.dart';
import 'screens/onboarding_screen.dart';
import 'state/app_state.dart';
import 'theme/exam_calm_theme.dart';
import 'widgets/app_shell.dart';
import 'widgets/exam_calm_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = ExamCalmState();
  runApp(ExamCalmApp(state: state));
  state.loadFromDisk();
}

class ExamCalmApp extends StatelessWidget {
  const ExamCalmApp({super.key, required this.state});

  final ExamCalmState state;

  @override
  Widget build(BuildContext context) {
    return ExamCalmScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          return MaterialApp(
            title: 'ExamCalm',
            debugShowCheckedModeBanner: false,
            theme: ExamCalmTheme.light,
            darkTheme: ExamCalmTheme.evening,
            themeMode: state.flutterThemeMode,
            home: AnimatedSwitcher(
              duration: state.settings.reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              child: state.isHydrating
                  ? const _LoadingCalmScreen(key: ValueKey('loading'))
                  : state.settings.hasCompletedOnboarding
                      ? const ExamCalmAppShell(key: ValueKey('shell'))
                      : const OnboardingScreen(key: ValueKey('onboarding')),
            ),
          );
        },
      ),
    );
  }
}

class _LoadingCalmScreen extends StatelessWidget {
  const _LoadingCalmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Scaffold(
      backgroundColor: p.canvas,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ExamCalmLogo(size: 44),
            const SizedBox(height: 18),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: p.lavender,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Opening your calm study space…',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
