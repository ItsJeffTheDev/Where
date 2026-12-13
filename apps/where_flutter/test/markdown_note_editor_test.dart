import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:where_flutter/src/widgets/markdown_note_editor.dart';

void main() {
  testWidgets('switches between Markdown editing and rendered preview', (tester) async {
    final controller = TextEditingController(text: '# Tree Host\n\nA **bold** note.');
    var latest = controller.text;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MarkdownNoteEditor(
          controller: controller,
          onChanged: (value) => latest = value,
        ),
      ),
    ));

    expect(find.byType(TextField), findsOneWidget);
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Tree Host'), findsOneWidget);
    expect(find.text('A bold note.'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(latest, '# Tree Host\n\nA **bold** note.');
    controller.dispose();
  });

  testWidgets('formatting toolbar wraps selected text in Markdown', (tester) async {
    final controller = TextEditingController(text: 'hello');
    controller.selection = const TextSelection(baseOffset: 0, extentOffset: 5);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MarkdownNoteEditor(controller: controller, onChanged: (_) {}),
      ),
    ));

    await tester.tap(find.byTooltip('Bold'));
    await tester.pump();

    expect(controller.text, '**hello**');
    controller.dispose();
  });
}
