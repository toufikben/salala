import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/contact.dart';
import '../../core/l10n/app_localizations.dart';
import '../widgets/qr_code_view.dart';

/// The listing, as something a breeder can hand to another person.
///
/// Two views of one string: text they can copy and a matrix another phone can
/// scan. Both come from [AppContact.playStoreUrl] so they cannot drift — a QR
/// code that points at a different package than the text beside it would send
/// half the people who scan it to the wrong app.
class ShareScreen extends StatelessWidget {
  const ShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final link = AppContact.playStoreUrl;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shareTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: <Widget>[
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: <Widget>[
                  QrCodeView(data: link),
                  const SizedBox(height: 14),
                  Text(
                    l10n.shareQrLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.shareQrBody,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            l10n.shareLinkLabel,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          // Selectable rather than a plain Text: on a phone where the clipboard
          // is refused, the breeder can still long-press and copy by hand.
          SelectableText(link, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => _copy(context, link, l10n.shareCopied),
            icon: const Icon(Icons.copy_all_outlined),
            label: Text(l10n.shareCopy),
          ),
        ],
      ),
    );
  }

  Future<void> _copy(BuildContext context, String link, String success) async {
    // Both messages are resolved before the await. The clipboard is a channel
    // call, and a build can happen while it is in flight — reaching back into
    // `context` afterwards would address a screen that may already be gone.
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).shareCopyFailed;
    try {
      await Clipboard.setData(ClipboardData(text: link));
      messenger.showSnackBar(SnackBar(content: Text(success)));
    } catch (error) {
      // A refused clipboard is still an answer. Without this the button would
      // look dead and the breeder would tap it again, assuming the first tap
      // had not registered.
      debugPrint('Copying the store link failed: $error');
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }
}
