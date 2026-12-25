import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide MaterialApp;
import 'package:material_ui/material_ui.dart' as material_ui;
import 'package:waterflyiii/generated/l10n/app_localizations.dart';
import 'package:waterflyiii/notifications/presentation/dialogs/samples/sample_notification_editor_context.dart';
import 'package:waterflyiii/notifications/presentation/dialogs/samples/sample_notification_editor_dialog.dart';
import 'package:waterflyiii/notifications/presentation/shared/notification_dialog.dart';

class MaterialApp extends material_ui.MaterialApp {
  const MaterialApp({super.key, required super.home})
    : super(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
      );
}

Widget sampleDialog({
  String title = '',
  String body = '',
  SampleNotificationEditorContext editorContext =
      SampleNotificationEditorContext.definition,
}) => MaterialApp(
  home: Scaffold(
    body: SampleNotificationEditorDialog(
      title: title,
      body: body,
      receivedAt: DateTime(2026, 9, 23, 13, 47),
      editorContext: editorContext,
    ),
  ),
);

void main() {
  testWidgets('labels an empty sample as an addition', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(sampleDialog());

    expect(find.text('Add sample notification'), findsOneWidget);
    expect(find.text('Change sample notification'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Continue'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Apply'), findsNothing);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.enterText(
      find.byKey(const Key('sample-notification-title')),
      '   ',
    );
    await tester.enterText(
      find.byKey(const Key('sample-notification-body')),
      ' \n ',
    );
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(
      find.text(
        'Enter a representative notification title, message, and received time to preview your extractors and rules.',
      ),
      findsOneWidget,
    );
  });

  for (final bool titleOnly in <bool>[true, false]) {
    final String field = titleOnly ? 'title' : 'body';
    testWidgets('saves a $field-only sample with the other field empty', (
      WidgetTester tester,
    ) async {
      SampleNotificationInput? result;
      final DateTime receivedAt = DateTime(2026, 9, 23, 13, 47);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) => TextButton(
                onPressed: () async {
                  result = await showDialog<SampleNotificationInput>(
                    context: context,
                    builder: (BuildContext context) =>
                        SampleNotificationEditorDialog(
                          title: '',
                          body: '',
                          receivedAt: receivedAt,
                          editorContext:
                              SampleNotificationEditorContext.definition,
                        ),
                  );
                },
                child: const Text('Open editor'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open editor'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(Key('sample-notification-$field')),
        '  Payment received  ',
      );
      await tester.enterText(
        find.byKey(Key('sample-notification-${titleOnly ? 'body' : 'title'}')),
        '   ',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.title, titleOnly ? 'Payment received' : '');
      expect(result!.body, titleOnly ? '' : 'Payment received');
      expect(result!.receivedAt, receivedAt);
    });

    testWidgets('reopens a $field-only sample as an editable existing sample', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        sampleDialog(
          title: titleOnly ? 'Payment received' : '',
          body: titleOnly ? '' : 'Payment received',
        ),
      );
      expect(find.text('Change sample notification'), findsOneWidget);
      final Finder apply = find.widgetWithText(FilledButton, 'Apply');
      expect(tester.widget<FilledButton>(apply).onPressed, isNotNull);
      await tester.enterText(find.byKey(Key('sample-notification-$field')), '');
      await tester.pump();
      expect(tester.widget<FilledButton>(apply).onPressed, isNull);
    });
  }

  testWidgets('labels a complete sample as a change', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      sampleDialog(title: 'Payment received', body: 'You received 10 CAD.'),
    );

    expect(find.text('Add sample notification'), findsNothing);
    expect(find.text('Change sample notification'), findsOneWidget);
    expect(find.byType(NotificationDialogTitle), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Continue'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Apply'), findsOneWidget);
    expect(find.text('Example Bank'), findsNothing);
    expect(find.text('Notification source'), findsNothing);
  });

  for (final (SampleNotificationEditorContext, String) contextDescription
      in <(SampleNotificationEditorContext, String)>[
        (
          SampleNotificationEditorContext.extractor,
          'Enter a notification title, message, and received time to test this extractor. This sample applies only to this extractor.',
        ),
        (
          SampleNotificationEditorContext.rule,
          'Enter a notification title, message, and received time to test this rule. This sample applies to the rule and its conditional actions.',
        ),
        (
          SampleNotificationEditorContext.conditionalAction,
          'Enter a notification title, message, and received time to test this conditional action. This sample applies only to this conditional action.',
        ),
      ]) {
    testWidgets('describes the ${contextDescription.$1.name} sample context', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        sampleDialog(editorContext: contextDescription.$1),
      );

      expect(find.text(contextDescription.$2), findsOneWidget);
    });
  }
}
