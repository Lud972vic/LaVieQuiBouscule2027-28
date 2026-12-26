import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'beta_service.dart';

Future<bool> showBetaFeedbackDialog(
  BuildContext context, {
  String? page,
}) async {
  final sent = await showDialog<bool>(
    context: context,
    builder: (_) => BetaFeedbackDialog(page: page),
  );
  return sent ?? false;
}

class BetaFeedbackDialog extends ConsumerStatefulWidget {
  const BetaFeedbackDialog({super.key, this.page});

  final String? page;

  @override
  ConsumerState<BetaFeedbackDialog> createState() => _BetaFeedbackDialogState();
}

class _BetaFeedbackDialogState extends ConsumerState<BetaFeedbackDialog> {
  final _message = TextEditingController();
  String _category = 'other';
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(betaServiceProvider).sendFeedback(
            category: _category,
            message: text,
            page: widget.page,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = AppLocalizations.of(context)!.betaFeedbackError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.betaFeedbackTitle),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Catégorie'),
              items: [
                DropdownMenuItem(
                  value: 'bug',
                  child: Text(l10n.betaFeedbackCategoryBug),
                ),
                DropdownMenuItem(
                  value: 'idea',
                  child: Text(l10n.betaFeedbackCategoryIdea),
                ),
                DropdownMenuItem(
                  value: 'other',
                  child: Text(l10n.betaFeedbackCategoryOther),
                ),
              ],
              onChanged: _sending
                  ? null
                  : (value) => setState(() => _category = value ?? 'other'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _message,
              minLines: 4,
              maxLines: 8,
              maxLength: 4000,
              enabled: !_sending,
              decoration: InputDecoration(
                hintText: l10n.betaFeedbackHint,
                alignLabelWithHint: true,
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: _sending ? null : _send,
          child: _sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.betaFeedbackSend),
        ),
      ],
    );
  }
}
