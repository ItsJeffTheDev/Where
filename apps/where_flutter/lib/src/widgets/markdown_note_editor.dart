import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

/// Markdown editor for notes. The source stays plain Markdown in the local
/// object store; preview is rendered locally and never sends note content away.
class MarkdownNoteEditor extends StatefulWidget {
  const MarkdownNoteEditor({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  State<MarkdownNoteEditor> createState() => _MarkdownNoteEditorState();
}

class _MarkdownNoteEditorState extends State<MarkdownNoteEditor> {
  bool _preview = false;

  void _insert(String before, [String after = '']) {
    final value = widget.controller.value;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : value.text.length;
    final end = selection.isValid ? selection.end : start;
    final selected = value.text.substring(start, end);
    final replacement = '$before$selected$after';
    final text = value.text.replaceRange(start, end, replacement);
    final cursor = start + before.length + selected.length;
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
    widget.onChanged(text);
    if (_preview) setState(() => _preview = false);
  }

  Widget _tool(BuildContext context, String tip, IconData icon, VoidCallback action) {
    return IconButton(
      tooltip: tip,
      visualDensity: VisualDensity.compact,
      onPressed: action,
      icon: Icon(icon, size: 18),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 0,
                runSpacing: 0,
                children: [
                  _tool(context, 'Heading', Icons.title, () => _insert('## ')),
                  _tool(context, 'Bold', Icons.format_bold, () => _insert('**', '**')),
                  _tool(context, 'Italic', Icons.format_italic, () => _insert('*', '*')),
                  _tool(context, 'Bulleted list', Icons.format_list_bulleted, () => _insert('- ')),
                  _tool(context, 'Numbered list', Icons.format_list_numbered, () => _insert('1. ')),
                  _tool(context, 'Checklist', Icons.check_box_outlined, () => _insert('- [ ] ')),
                  _tool(context, 'Link', Icons.link, () => _insert('[', '](https://)')),
                  _tool(context, 'Inline code', Icons.code, () => _insert('`', '`')),
                  _tool(context, 'Quote', Icons.format_quote, () => _insert('> ')),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Edit'), icon: Icon(Icons.edit_outlined)),
                ButtonSegment(value: true, label: Text('Preview'), icon: Icon(Icons.visibility_outlined)),
              ],
              selected: {_preview},
              showSelectedIcon: false,
              onSelectionChanged: (value) => setState(() => _preview = value.first),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_preview)
          Container(
            constraints: const BoxConstraints(minHeight: 280),
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
              border: Border.all(color: scheme.outlineVariant),
              borderRadius: BorderRadius.circular(12),
            ),
            child: widget.controller.text.trim().isEmpty
                ? Text('Nothing to preview yet.', style: style?.copyWith(color: scheme.onSurfaceVariant))
                : MarkdownBody(
                    data: widget.controller.text,
                    selectable: true,
                    styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)),
                  ),
          )
        else
          TextField(
            controller: widget.controller,
            onChanged: widget.onChanged,
            maxLines: null,
            minLines: 12,
            style: style,
            decoration: const InputDecoration(
              hintText: 'Write in Markdown…',
              contentPadding: EdgeInsets.all(18),
              alignLabelWithHint: true,
            ),
          ),
        const SizedBox(height: 4),
        Text(
          'Markdown is saved as text on this device. Use Preview to see formatted notes.',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
