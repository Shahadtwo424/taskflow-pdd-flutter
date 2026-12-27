import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/widgets/empty_state_widget.dart';
import 'package:taskflow/widgets/error_state_widget.dart';
import 'package:taskflow/widgets/loading_widget.dart';

void main() {
  testWidgets('LoadingWidget renders Turkish loading message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: LoadingWidget(message: 'Görevler yükleniyor...')),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Görevler yükleniyor...'), findsOneWidget);
  });

  testWidgets('ErrorStateWidget retry callback is actionable', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorStateWidget(
            message: 'Görevler yüklenemedi.',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('Görevler yüklenemedi.'), findsOneWidget);
    expect(find.text('Tekrar Dene'), findsOneWidget);
    await tester.tap(find.text('Tekrar Dene'));
    expect(retried, isTrue);
  });

  testWidgets('EmptyStateWidget renders action for empty data', (tester) async {
    var actionCalled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateWidget(
            message: 'Görev bulunmuyor.',
            icon: Icons.task_alt_outlined,
            actionLabel: 'Yeni Görev',
            onAction: () => actionCalled = true,
          ),
        ),
      ),
    );

    expect(find.text('Görev bulunmuyor.'), findsOneWidget);
    expect(find.text('Yeni Görev'), findsOneWidget);
    await tester.tap(find.text('Yeni Görev'));
    expect(actionCalled, isTrue);
  });
}
