import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/ui/design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'design_system_harness.dart';

void main() {
  group('AppButton', () {
    testWidgets('calls onPressed and shows a tooltip', (tester) async {
      var presses = 0;
      await pumpInApp(
        tester,
        AppButton(
          label: 'Start round',
          icon: Icons.play_arrow,
          tooltip: 'Ctrl+R',
          onPressed: () => presses++,
        ),
      );
      await tester.tap(find.text('Start round'));
      expect(presses, 1);
      expect(find.byTooltip('Ctrl+R'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    });

    testWidgets('cannot be pressed while busy', (tester) async {
      var presses = 0;
      await pumpInApp(
        tester,
        AppButton(
          label: 'Save',
          icon: Icons.save,
          busy: true,
          onPressed: () => presses++,
        ),
      );
      await tester.tap(find.text('Save'), warnIfMissed: false);
      expect(presses, 0);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byIcon(Icons.save), findsNothing);
    });

    testWidgets('each variant builds its Material button', (tester) async {
      await pumpInApp(
        tester,
        Column(
          children: [
            AppButton(label: 'a', onPressed: () {}),
            AppButton.tonal(label: 'b', onPressed: () {}),
            AppButton.outlined(label: 'c', onPressed: () {}),
            AppButton.text(label: 'd', onPressed: () {}),
            AppButton.destructive(label: 'e', onPressed: () {}),
          ],
        ),
      );
      expect(find.byType(FilledButton), findsNWidgets(3));
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);

      final destructive = tester.widget<FilledButton>(
        find.ancestor(of: find.text('e'), matching: find.byType(FilledButton)),
      );
      expect(
        destructive.style?.backgroundColor?.resolve({}),
        appLightTheme.colorScheme.error,
      );
    });
  });

  group('AppTextField', () {
    testWidgets('marks required fields and validates on input', (tester) async {
      await pumpInApp(
        tester,
        AppTextField(
          label: 'Last name',
          isRequired: true,
          validator: (v) => v == null || v.isEmpty ? 'Enter a name' : null,
        ),
      );
      expect(find.text('Last name *'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'x');
      await tester.enterText(find.byType(TextFormField), '');
      await tester.pump();
      expect(find.text('Enter a name'), findsOneWidget);
    });
  });

  group('AppDropdown', () {
    testWidgets('picks an option and follows a new value', (tester) async {
      String? picked;
      Widget dropdown(String? value) => AppDropdown<String>(
        label: 'Federation',
        options: const ['NOR', 'SWE'],
        optionLabel: (o) => o,
        value: value,
        noneLabel: 'None',
        onChanged: (v) => picked = v,
      );

      await pumpInApp(tester, dropdown('NOR'));
      expect(find.text('NOR'), findsOneWidget);

      await tester.tap(find.text('NOR'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SWE').last);
      await tester.pumpAndSettle();
      expect(picked, 'SWE');

      await pumpInApp(tester, dropdown(null));
      await tester.pumpAndSettle();
      expect(find.text('None'), findsOneWidget);
    });
  });

  group('SectionCard', () {
    testWidgets('shows title, subtitle, actions and content', (tester) async {
      await pumpInApp(
        tester,
        SectionCard(
          title: 'Players',
          subtitle: '12 registered',
          actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.add))],
          child: const Text('content'),
        ),
      );
      expect(find.text('Players'), findsOneWidget);
      expect(find.text('12 registered'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.text('content'), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('EmptyState shows its message and actions', (tester) async {
      await pumpInApp(
        tester,
        EmptyState(
          icon: Icons.people_outline,
          title: 'No players yet',
          message: 'Add a player to get started.',
          actions: [AppButton(label: 'Add player', onPressed: () {})],
        ),
      );
      expect(find.text('No players yet'), findsOneWidget);
      expect(find.text('Add a player to get started.'), findsOneWidget);
      expect(find.text('Add player'), findsOneWidget);
    });

    testWidgets('ErrorState offers a retry', (tester) async {
      var retries = 0;
      await pumpInApp(
        tester,
        ErrorState(error: 'disk full', onRetry: () => retries++),
      );
      expect(find.text('disk full'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retries, 1);
    });

    testWidgets('AsyncValueView shows loading, error and data', (tester) async {
      Widget view(AsyncValue<int> value) => AsyncValueView<int>(
        value: value,
        loadingMessage: 'Loading players…',
        data: (n) => Text('$n players'),
      );

      await pumpInApp(tester, view(const AsyncLoading()));
      expect(find.byType(LoadingState), findsOneWidget);
      expect(find.text('Loading players…'), findsOneWidget);

      await pumpInApp(tester, view(const AsyncError('boom', StackTrace.empty)));
      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.text('boom'), findsOneWidget);

      await pumpInApp(tester, view(const AsyncData(3)));
      expect(find.text('3 players'), findsOneWidget);
    });
  });

  group('showConfirmDialog', () {
    /// Opens the dialog; the returned function gives its result once closed.
    Future<bool? Function()> open(
      WidgetTester tester, {
      bool destructive = false,
    }) async {
      bool? result;
      await pumpInApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showConfirmDialog(
              context,
              title: 'Delete player?',
              message: 'This cannot be undone.',
              confirmLabel: 'Delete',
              destructive: destructive,
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Delete player?'), findsOneWidget);
      expect(find.text('This cannot be undone.'), findsOneWidget);
      return () => result;
    }

    testWidgets('returns true when confirmed', (tester) async {
      bool? result;
      await pumpInApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showConfirmDialog(
              context,
              title: 'Start round?',
              message: 'Pairings are then fixed.',
              confirmLabel: 'Start',
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.text('Start round?'), findsNothing);
    });

    testWidgets('returns false when cancelled', (tester) async {
      final result = await open(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Delete player?'), findsNothing);
      expect(result(), isFalse);
    });

    testWidgets('returns false when dismissed', (tester) async {
      final result = await open(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Delete player?'), findsNothing);
      expect(result(), isFalse);
    });

    testWidgets('destructive dialogs have a red confirm button', (
      tester,
    ) async {
      await open(tester, destructive: true);
      final button = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text('Delete'),
          matching: find.byType(FilledButton),
        ),
      );
      expect(
        button.style?.backgroundColor?.resolve({}),
        appLightTheme.colorScheme.error,
      );
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });
  });

  group('showAppSnackBar', () {
    Future<void> show(
      WidgetTester tester,
      void Function(BuildContext context) show,
    ) async {
      await pumpInApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => show(context),
            child: const Text('show'),
          ),
        ),
      );
      await tester.tap(find.text('show'));
      await tester.pump();
    }

    testWidgets('shows the message as a floating snackbar', (tester) async {
      await show(tester, (context) => showAppSnackBar(context, 'Saved'));
      expect(find.text('Saved'), findsOneWidget);
      final bar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(bar.action, isNull);
      expect(
        Theme.of(tester.element(find.byType(SnackBar))).snackBarTheme.behavior,
        SnackBarBehavior.floating,
      );
    });

    testWidgets('errors use the error colors', (tester) async {
      await show(
        tester,
        (context) =>
            showAppSnackBar(context, 'Failed', kind: SnackBarKind.error),
      );
      final bar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(bar.backgroundColor, appLightTheme.colorScheme.errorContainer);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('offers an action', (tester) async {
      var undone = false;
      await show(
        tester,
        (context) => showAppSnackBar(
          context,
          'Player removed',
          actionLabel: 'Undo',
          onAction: () => undone = true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Undo'));
      expect(undone, isTrue);
    });
  });
}
