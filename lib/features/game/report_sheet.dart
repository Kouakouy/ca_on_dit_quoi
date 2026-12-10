import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api.dart';
import 'game_data.dart';

Future<void> showReportSheet(BuildContext context, String questionId) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _ReportSheet(questionId: questionId),
    );

const _reasons = {
  'ERROR': 'Erreur',
  'AMBIGUITY': 'Question ambiguë',
  'INAPPROPRIATE': 'Contenu inapproprié',
  'MISSING_IMAGE': 'Image manquante',
  'DUPLICATE': 'Doublon',
};

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet({required this.questionId});

  final String questionId;

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  final _details = TextEditingController();
  String _reason = _reasons.keys.first;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      await ref
          .read(gameApiProvider)
          .report(widget.questionId, _reason, _details.text.trim());
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Signalement envoyé.')),
      );
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Signaler la question',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _reason,
            decoration: const InputDecoration(labelText: 'Motif'),
            items: [
              for (final entry in _reasons.entries)
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
            onChanged: _busy
                ? null
                : (value) => setState(() => _reason = value!),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _details,
            enabled: !_busy,
            minLines: 2,
            maxLines: 4,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Précisions facultatives',
            ),
          ),
          if (_error case final text?) ...[
            Text(
              text,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 10),
          ],
          FilledButton(
            onPressed: _busy ? null : _send,
            child: Text(_busy ? 'Envoi…' : 'Envoyer'),
          ),
        ],
      ),
    ),
  );
}
