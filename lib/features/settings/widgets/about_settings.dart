import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../screens/terms_screen.dart';

/// Settings → About: Sela, the app version and the open-source licenses.
class AboutSettings extends ConsumerWidget {
  const AboutSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final version = ref.watch(appVersionProvider).value;
    final versionText = version == null ? null : l10n.aboutVersion(version);
    return Column(
      children: [
        ListTile(
          key: const ValueKey('aboutVersion'),
          contentPadding: EdgeInsets.zero,
          leading: const SelaMascot(
            size: SelaMascotSize.inline,
            animate: false,
          ),
          title: const Text('Sela'),
          subtitle: Text(
            [?versionText, l10n.aboutTagline].join('\n'),
            style: TextStyle(color: t.inkMuted),
          ),
        ),
        ListTile(
          key: const ValueKey('aboutLicenses'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.description_outlined),
          title: Text(l10n.aboutLicenses),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'Sela',
            applicationVersion: version,
          ),
        ),
        ListTile(
          key: const ValueKey('aboutTerms'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.privacy_tip_outlined),
          title: Text(l10n.termsTitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => TermsScreen.open(context),
        ),
      ],
    );
  }
}
