import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';

/// Shown for any address OnePress doesn't know.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    final l = context.l10n;
    final body = Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(context.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EmptyState(
              icon: OPIcons.search,
              title: l.notFoundTitle,
              message: l.notFoundMessage,
              actionLabel: l.notFoundGoHome,
              onAction: () => context.go(Routes.home),
            ),
            const SizedBox(height: OPSpace.sm),
            OPButton(
              label: l.notFoundSearchProducts,
              variant: OPButtonVariant.ghost,
              onPressed: () => context.go(Routes.search),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: mobile
            ? body
            : Column(
                children: [
                  const SiteHeader(),
                  Expanded(child: body),
                ],
              ),
      ),
    );
  }
}
