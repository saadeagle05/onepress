/// Facts about the OnePress business shown on the trust pages (About,
/// Contact, Privacy, Terms, Affiliate disclosure) and in the footer.
///
/// Keep these accurate: Amazon Associates and other affiliate programmes
/// check them when you apply.
abstract final class OPSite {
  static const name = 'OnePress';

  /// Where shoppers and partners can reach a person. Set it when you build:
  ///   flutter build web --dart-define=CONTACT_EMAIL=you@yourdomain.com
  /// Use an address on your own domain if you can; affiliate programmes
  /// look for a working contact address.
  static const contactEmail = String.fromEnvironment(
    'CONTACT_EMAIL',
    defaultValue: 'SET-CONTACT-EMAIL',
  );

  // How quickly we aim to answer emails is part of the Contact page text
  // (`infoContactIntro` in lib/l10n/parts/info*.json).

  /// Shown at the top of the Privacy Policy, Terms and disclosure, formatted
  /// for the shopper's language (English: "26 November 2026").
  static final policiesUpdated = DateTime(2026, 11, 26);

  /// The exact sentence Amazon Associates asks every member to display.
  static const amazonDisclosure =
      'As an Amazon Associate, we earn from qualifying purchases.';
}
