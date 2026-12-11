import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/auth.dart';
import '../../data/models/store.dart';
import '../../data/preferences.dart';
import '../../data/site_content.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';

/// Opens an admin-entered link: a shop page (/search?…) or a web address.
void openSiteLink(BuildContext context, String link) {
  if (link.isEmpty) return;
  if (link.startsWith('/')) {
    context.go(link);
  } else if (link.startsWith('http')) {
    launchUrl(Uri.parse(link), webOnlyWindowName: '_blank');
  }
}

/// Banners from Admin → Home page, inside their dates; side by side on
/// wide screens, scrolling on phones.
class HomeBanners extends StatelessWidget {
  const HomeBanners({super.key, required this.banners, required this.lang});
  final List<Map<String, dynamic>> banners;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    final cards = [
      for (final b in banners)
        _Banner(
          image: '${b['image'] ?? ''}',
          title: pick(b['title'], lang),
          onTap: () => openSiteLink(context, '${b['link'] ?? ''}'),
        ),
    ];
    if (mobile || cards.length > 2) {
      return SizedBox(
        height: mobile ? 170 : 220,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: context.gutter),
          itemCount: cards.length,
          separatorBuilder: (_, _) => const SizedBox(width: OPSpace.md),
          itemBuilder: (_, i) => SizedBox(
            width: mobile ? context.screenWidth * 0.82 : 520,
            child: cards[i],
          ),
        ),
      );
    }
    return PageContainer(
      child: SizedBox(
        height: 240,
        child: Row(
          spacing: OPSpace.lg,
          children: [for (final c in cards) Expanded(child: c)],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.image,
    required this.title,
    required this.onTap,
  });
  final String image;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: Material(
        color: context.op.tint,
        borderRadius: OPRadius.cardAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (image.startsWith('http'))
                Image.network(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              if (title.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(OPSpace.lg),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0x99000000)],
                      ),
                    ),
                    child: Text(
                      title,
                      style: context.text.titleLarge!.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Live coupons (Admin → Coupons): code to copy and a link to the store.
class CouponsRow extends StatelessWidget {
  const CouponsRow({super.key, required this.coupons, required this.lang});
  final List<Map<String, dynamic>> coupons;
  final String lang;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: context.isMobile
              ? context.gutter
              : (context.screenWidth - OPBreakpoints.maxContent).clamp(
                      context.gutter * 2,
                      double.infinity,
                    ) /
                    2,
        ),
        itemCount: coupons.length,
        separatorBuilder: (_, _) => const SizedBox(width: OPSpace.md),
        itemBuilder: (_, i) => SizedBox(
          width: 300,
          child: _Coupon(c: coupons[i], lang: lang),
        ),
      ),
    );
  }
}

class _Coupon extends StatelessWidget {
  const _Coupon({required this.c, required this.lang});
  final Map<String, dynamic> c;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final store = Store.fromKey('${c['store'] ?? ''}');
    final code = '${c['code'] ?? ''}';
    final link = '${c['link'] ?? ''}';
    final end = c['expiresAt'] is Timestamp
        ? (c['expiresAt'] as Timestamp).toDate()
        : null;
    final title = pick(c['title'], lang);
    return Container(
      padding: const EdgeInsets.all(OPSpace.lg),
      decoration: BoxDecoration(
        color: context.op.card,
        border: Border.all(color: context.op.border),
        borderRadius: OPRadius.cardAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            store?.label ?? '',
            style: context.text.labelMedium!.copyWith(color: context.op.muted),
          ),
          const SizedBox(height: OPSpace.xs),
          Text(
            title.isEmpty ? code : title,
            style: context.text.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (pick(c['description'], lang).isNotEmpty)
            Text(
              pick(c['description'], lang),
              style: context.text.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          const Spacer(),
          if (end != null)
            Text(
              l.siteCouponEnds(
                MaterialLocalizations.of(context).formatMediumDate(end),
              ),
              style: context.text.bodySmall!.copyWith(color: context.op.muted),
            ),
          const SizedBox(height: OPSpace.sm),
          Row(
            children: [
              if (code.isNotEmpty)
                OPButton(
                  label: code,
                  icon: Icons.copy_rounded,
                  compact: true,
                  variant: OPButtonVariant.secondary,
                  semanticLabel: l.siteCouponCopy,
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: code));
                    showOPToast(context, l.siteCouponCopied);
                  },
                ),
              const Spacer(),
              if (link.startsWith('http') || link.startsWith('/'))
                OPButton(
                  label: l.siteCouponOpen,
                  trailingIcon: OPIcons.external,
                  compact: true,
                  variant: OPButtonVariant.ghost,
                  onPressed: () => openSiteLink(context, link),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Newsletter sign-up with a consent box (KVKK); goes to Admin → Newsletter.
class NewsletterBox extends ConsumerStatefulWidget {
  const NewsletterBox({super.key});

  @override
  ConsumerState<NewsletterBox> createState() => _NewsletterBoxState();
}

class _NewsletterBoxState extends ConsumerState<NewsletterBox> {
  final _email = TextEditingController();
  bool _consent = false;
  bool _busy = false;
  bool _done = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _subscribe() async {
    final l = context.l10n;
    final problem =
        AuthValidators.email(_email.text, l10n: l) ??
        (_consent ? null : l.siteNewsletterNeedConsent);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ok = await subscribeNewsletter(
        ref.read(siteDbProvider),
        email: _email.text,
        lang: ref.read(preferencesProvider).language.code,
        consentText: l.siteNewsletterConsent,
      );
      if (mounted) {
        setState(() {
          if (ok) {
            _done = true;
          } else {
            _error = l.siteSendFailed;
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = l.siteSendFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.text;
    return PageContainer(
      child: Container(
        padding: EdgeInsets.all(context.isMobile ? OPSpace.lg : OPSpace.xxl),
        decoration: BoxDecoration(
          color: context.op.tint,
          borderRadius: OPRadius.panelAll,
        ),
        child: _done
            ? Row(
                children: [
                  Icon(OPIcons.check, color: context.op.primary),
                  const SizedBox(width: OPSpace.md),
                  Expanded(
                    child: Text(l.siteNewsletterThanks, style: t.titleMedium),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.siteNewsletterTitle, style: t.headlineSmall),
                  const SizedBox(height: OPSpace.sm),
                  Text(
                    l.siteNewsletterBody,
                    style: t.bodyMedium!.copyWith(color: context.op.muted),
                  ),
                  const SizedBox(height: OPSpace.lg),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OPTextField(
                          label: l.loginEmail,
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                        ),
                        const SizedBox(height: OPSpace.sm),
                        Semantics(
                          container: true,
                          checked: _consent,
                          label: l.siteNewsletterConsent,
                          onTap: () => setState(() => _consent = !_consent),
                          child: ExcludeSemantics(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => setState(() => _consent = !_consent),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Checkbox(
                                    value: _consent,
                                    onChanged: (v) =>
                                        setState(() => _consent = v ?? false),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        top: OPSpace.sm,
                                      ),
                                      child: Text(
                                        l.siteNewsletterConsent,
                                        style: t.bodySmall,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_error != null)
                          Text(
                            _error!,
                            style: t.bodySmall!.copyWith(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        const SizedBox(height: OPSpace.sm),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: OPButton(
                            label: l.siteNewsletterButton,
                            state: _busy
                                ? OPButtonState.loading
                                : OPButtonState.idle,
                            onPressed: _busy ? null : _subscribe,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
