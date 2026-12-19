import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/router.dart';
import '../../app/site.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/auth.dart';
import '../../data/preferences.dart';
import '../../data/site_content.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';

/// One block of a trust page: a heading, paragraphs and optional bullets.
class InfoSection {
  const InfoSection(this.heading, this.paragraphs, {this.bullets = const []});

  final String heading;
  final List<String> paragraphs;
  final List<String> bullets;
}

/// Shared layout for About, Contact, Privacy, Terms and the affiliate
/// disclosure: site header and footer on larger screens, a back button on
/// phones, and a comfortable reading width.
class InfoPage extends ConsumerWidget {
  const InfoPage({
    super.key,
    this.slug,
    required this.eyebrow,
    required this.title,
    required this.intro,
    this.updated,
    this.sections = const [],
    this.extra,
  });

  /// The page's id in Admin → Pages. When the admin has published a text
  /// for it, that text replaces [title], [intro] and [sections].
  final String? slug;
  final String eyebrow;
  final String title;
  final String intro;

  /// "Last updated" date for policies.
  final String? updated;
  final List<InfoSection> sections;

  /// Shown between the intro and the sections (e.g. the contact card).
  final Widget? extra;

  /// Longer lines than this are hard to read.
  static const double readingWidth = 720;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mobile = context.isMobile;
    final op = context.op;
    final t = context.text;
    var title = this.title;
    var intro = this.intro;
    String? updated = this.updated;
    var sections = this.sections;
    final published = slug == null
        ? null
        : ref.watch(sitePageProvider(slug!)).value;
    if (published != null) {
      final lang = ref.watch(
        preferencesProvider.select((p) => p.language.code),
      );
      final body = parsePageBody(pick(published['body'], lang));
      final custom = pick(published['title'], lang);
      if (custom.isNotEmpty) title = custom;
      intro = body.intro.join('\n\n');
      sections = [
        for (final s in body.sections)
          InfoSection(s.heading, s.paragraphs, bullets: s.bullets),
      ];
      final at = published['updatedAt'];
      if (at is Timestamp) {
        updated = DateFormat.yMMMMd(
          Localizations.localeOf(context).toLanguageTag(),
        ).format(at.toDate());
      }
    }

    final content = PageContainer(
      maxWidth: readingWidth,
      padding: EdgeInsets.symmetric(
        vertical: mobile ? OPSpace.lg : OPSpace.huge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(eyebrow),
          const SizedBox(height: OPSpace.sm),
          Semantics(
            header: true,
            child: Text(title, style: context.pageTitleStyle),
          ),
          if (updated != null) ...[
            const SizedBox(height: OPSpace.md),
            Text(context.l10n.infoLastUpdated(updated), style: t.bodySmall),
          ],
          if (intro.isNotEmpty) ...[
            const SizedBox(height: OPSpace.lg),
            Text(intro, style: t.bodyLarge!.copyWith(color: op.muted)),
          ],
          if (extra != null) ...[const SizedBox(height: OPSpace.xl), extra!],
          for (final s in sections) ...[
            const SizedBox(height: OPSpace.xxl),
            Semantics(
              header: true,
              child: Text(s.heading, style: t.titleLarge),
            ),
            for (final p in s.paragraphs) ...[
              const SizedBox(height: OPSpace.sm),
              Text(p, style: t.bodyMedium),
            ],
            if (s.bullets.isNotEmpty) const SizedBox(height: OPSpace.xs),
            for (final b in s.bullets)
              Padding(
                padding: const EdgeInsets.only(top: OPSpace.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        OPSpace.xs,
                        OPSpace.sm,
                        OPSpace.md,
                        0,
                      ),
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: op.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Expanded(child: Text(b, style: t.bodyMedium)),
                  ],
                ),
              ),
          ],
        ],
      ),
    );

    final scroll = CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: content),
        if (!mobile) const SliverToBoxAdapter(child: SiteFooter()),
      ],
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (mobile)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  OPSpace.sm,
                  OPSpace.xs,
                  OPSpace.sm,
                  0,
                ),
                child: Row(
                  children: [
                    OPIconButton(
                      icon: OPIcons.back,
                      tooltip: context.l10n.infoBack,
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go(Routes.account),
                    ),
                  ],
                ),
              )
            else
              const SiteHeader(),
            Expanded(child: scroll),
          ],
        ),
      ),
    );
  }
}

/// The date the policies were last changed, written the way the shopper's
/// language writes dates (English: "26 November 2026"), with 0-9 digits.
String policiesUpdatedText(BuildContext context) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  try {
    return (DateFormat(
      'd MMMM y',
      locale,
    )..useNativeDigits = false).format(OPSite.policiesUpdated);
  } catch (_) {
    return DateFormat('d MMMM y', 'en').format(OPSite.policiesUpdated);
  }
}

// ---------------------------------------------------------------------------
// Pages
// ---------------------------------------------------------------------------

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InfoPage(
      slug: 'about',
      eyebrow: l.infoAboutEyebrow,
      title: l.infoAboutTitle,
      intro: l.infoAboutIntro,
      sections: [
        InfoSection(l.infoAboutWhatHeading, [l.infoAboutWhatBody]),
        InfoSection(l.infoAboutNotHeading, [l.infoAboutNotBody]),
        InfoSection(l.infoAboutPaidHeading, [l.infoAboutPaidBody]),
        InfoSection(l.infoAboutTurkeyHeading, [l.infoAboutTurkeyBody]),
        InfoSection(l.infoAboutFounderHeading, [
          l.infoAboutFounderBody1,
          l.infoAboutFounderBody2,
        ]),
      ],
    );
  }
}

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InfoPage(
      slug: 'contact',
      eyebrow: l.infoContactEyebrow,
      title: l.infoContactTitle,
      intro: l.infoContactIntro,
      extra: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ContactCard(),
          SizedBox(height: OPSpace.xl),
          ContactForm(),
        ],
      ),
      sections: [
        InfoSection(l.infoContactOrderHeading, [l.infoContactOrderBody]),
        InfoSection(l.infoContactDataHeading, [l.infoContactDataBody]),
      ],
    );
  }
}

class _ContactCard extends ConsumerWidget {
  const _ContactCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final email = ref.watch(contactEmailProvider);
    final op = context.op;
    final t = context.text;
    final l = context.l10n;
    if (email == null) return const SizedBox.shrink();
    return OPCard(
      hoverLift: false,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: OPSpace.lg,
        runSpacing: OPSpace.md,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(OPIcons.mail, color: op.primary, size: OPSize.icon),
              const SizedBox(width: OPSpace.md),
              SelectableText(email, style: t.titleMedium),
            ],
          ),
          Wrap(
            spacing: OPSpace.sm,
            children: [
              OPButton(
                label: l.infoContactEmailUs,
                compact: true,
                onPressed: () => launchUrl(Uri(scheme: 'mailto', path: email)),
              ),
              OPButton(
                label: l.infoContactCopyAddress,
                variant: OPButtonVariant.secondary,
                compact: true,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: email));
                  showOPToast(context, l.infoContactCopied);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final email = ref.watch(contactEmailProvider);
    final l = context.l10n;
    return InfoPage(
      slug: 'privacy',
      eyebrow: l.infoPrivacyEyebrow,
      title: l.infoPrivacyTitle,
      updated: policiesUpdatedText(context),
      intro: l.infoPrivacyIntro,
      sections: [
        InfoSection(
          l.infoPrivacyKeepHeading,
          [l.infoPrivacyKeepBody],
          bullets: [
            l.infoPrivacyKeepAccount,
            l.infoPrivacyKeepItems,
            l.infoPrivacyKeepSettings,
          ],
        ),
        InfoSection(l.infoPrivacyWhereHeading, [l.infoPrivacyWhereBody]),
        InfoSection(l.infoPrivacyLinksHeading, [l.infoPrivacyLinksBody]),
        InfoSection(l.infoPrivacyChoicesHeading, [
          l.infoPrivacyChoicesBody(email ?? l.navContact),
        ]),
        InfoSection(l.infoPrivacyChangesHeading, [l.infoPrivacyChangesBody]),
      ],
    );
  }
}

class TermsScreen extends ConsumerWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final email = ref.watch(contactEmailProvider);
    final l = context.l10n;
    return InfoPage(
      slug: 'terms',
      eyebrow: l.infoTermsEyebrow,
      title: l.infoTermsTitle,
      updated: policiesUpdatedText(context),
      intro: l.infoTermsIntro,
      sections: [
        InfoSection(l.infoTermsServiceHeading, [l.infoTermsServiceBody]),
        InfoSection(l.infoTermsPricesHeading, [l.infoTermsPricesBody]),
        InfoSection(l.infoTermsBuyingHeading, [l.infoTermsBuyingBody]),
        InfoSection(l.infoTermsAccountHeading, [l.infoTermsAccountBody]),
        InfoSection(l.infoTermsFairUseHeading, [l.infoTermsFairUseBody]),
        InfoSection(l.infoTermsLiabilityHeading, [l.infoTermsLiabilityBody]),
        InfoSection(l.infoTermsContactHeading, [
          l.infoTermsContactBody(email ?? l.navContact),
        ]),
      ],
    );
  }
}

class AffiliateDisclosureScreen extends StatelessWidget {
  const AffiliateDisclosureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InfoPage(
      slug: 'affiliate-disclosure',
      eyebrow: l.infoAffiliateEyebrow,
      title: l.infoAffiliateTitle,
      updated: policiesUpdatedText(context),
      intro: l.infoAffiliateIntro,
      sections: [
        InfoSection(l.infoAffiliateLinksHeading, [l.infoAffiliateLinksBody]),
        // English is OPSite.amazonDisclosure, word for word (Amazon requires
        // that exact sentence).
        InfoSection(l.infoAffiliateAmazonHeading, [l.infoAffiliateAmazonBody]),
        InfoSection(l.infoAffiliateOtherHeading, [l.infoAffiliateOtherBody]),
        InfoSection(l.infoAffiliateFairHeading, [l.infoAffiliateFairBody]),
      ],
    );
  }
}

/// Frequently asked questions: the text comes from Admin → Pages (FAQ),
/// each "## " heading being a question.
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InfoPage(
      slug: 'faq',
      eyebrow: l.infoContactEyebrow,
      title: l.siteFaq,
      intro: l.infoContactIntro,
      extra: const _ContactCard(),
    );
  }
}

/// The contact form: goes to Admin → Support, answered by email.
class ContactForm extends ConsumerStatefulWidget {
  const ContactForm({super.key});

  @override
  ConsumerState<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends ConsumerState<ContactForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _subject = TextEditingController();
  final _message = TextEditingController();
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider);
    if (user != null && !user.isGuest) {
      _name.text = user.name;
      _email.text = user.email ?? '';
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _subject, _message]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    final l = context.l10n;
    final emailError = AuthValidators.email(_email.text, l10n: l);
    if (emailError != null || _message.text.trim().isEmpty) {
      setState(() => _error = emailError ?? l.siteContactNeedMessage);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final user = ref.read(authProvider);
      final ok = await sendContactMessage(
        ref.read(siteDbProvider),
        name: _name.text,
        email: _email.text,
        subject: _subject.text,
        message: _message.text.length > 5000
            ? _message.text.substring(0, 5000)
            : _message.text,
        lang: ref.read(preferencesProvider).language.code,
        uid: user?.uid,
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _sent = ok;
        if (!ok) _error = l.siteSendFailed;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = l.siteSendFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.text;
    if (_sent) {
      return OPCard(
        hoverLift: false,
        child: Row(
          children: [
            Icon(OPIcons.check, color: context.op.primary),
            const SizedBox(width: OPSpace.md),
            Expanded(child: Text(l.siteContactSent, style: t.titleMedium)),
          ],
        ),
      );
    }
    return OPCard(
      hoverLift: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.siteContactTitle, style: t.titleLarge),
          const SizedBox(height: OPSpace.lg),
          OPTextField(
            label: l.siteContactName,
            controller: _name,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: OPSpace.md),
          OPTextField(
            label: l.loginEmail,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: OPSpace.md),
          OPTextField(
            label: l.siteContactSubject,
            controller: _subject,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: OPSpace.md),
          Text(l.siteContactMessage, style: t.labelLarge),
          const SizedBox(height: OPSpace.xs),
          TextField(
            controller: _message,
            minLines: 4,
            maxLines: 10,
            maxLength: 5000,
          ),
          if (_error != null) ...[
            const SizedBox(height: OPSpace.sm),
            Text(
              _error!,
              style: t.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: OPSpace.md),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OPButton(
              label: l.siteContactSend,
              state: _busy ? OPButtonState.loading : OPButtonState.idle,
              onPressed: _busy ? null : _send,
            ),
          ),
        ],
      ),
    );
  }
}
