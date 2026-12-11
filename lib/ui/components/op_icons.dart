import 'package:flutter/material.dart';

/// The single line-icon set used across OnePress.
///
/// Always use these instead of picking from [Icons] directly, so every icon in
/// the app shares the same rounded, outlined style. Filled variants exist only
/// for selected states (a saved heart, a rated star).
abstract final class OPIcons {
  // Navigation
  static const home = Icons.home_outlined;
  static const search = Icons.search_rounded;
  static const outfit = Icons.checkroom_outlined;
  static const saved = Icons.favorite_border_rounded;
  static const savedFilled = Icons.favorite_rounded;
  static const account = Icons.person_outline_rounded;
  static const back = Icons.arrow_back_rounded;
  static const forward = Icons.arrow_forward_rounded;
  static const chevronRight = Icons.chevron_right_rounded;
  static const chevronLeft = Icons.chevron_left_rounded;
  static const chevronDown = Icons.expand_more_rounded;
  static const menu = Icons.menu_rounded;
  static const close = Icons.close_rounded;

  // Actions
  static const bell = Icons.notifications_none_rounded;
  static const bag = Icons.shopping_bag_outlined;
  static const external = Icons.open_in_new_rounded;
  static const shuffle = Icons.shuffle_rounded;
  static const bookmark = Icons.bookmark_border_rounded;
  static const clear = Icons.delete_outline_rounded;
  static const filter = Icons.tune_rounded;
  static const sort = Icons.swap_vert_rounded;
  static const compare = Icons.compare_arrows_rounded;
  static const add = Icons.add_rounded;
  static const remove = Icons.remove_rounded;
  static const check = Icons.check_rounded;
  static const share = Icons.ios_share_rounded;

  // Forms
  static const mail = Icons.mail_outline_rounded;
  static const lock = Icons.lock_outline_rounded;
  static const person = Icons.person_outline_rounded;
  static const eye = Icons.visibility_outlined;
  static const eyeOff = Icons.visibility_off_outlined;

  // Commerce
  static const star = Icons.star_rounded;
  static const starHalf = Icons.star_half_rounded;
  static const starEmpty = Icons.star_outline_rounded;
  static const store = Icons.storefront_outlined;
  static const tag = Icons.sell_outlined;
  static const priceDrop = Icons.trending_down_rounded;
  static const clock = Icons.schedule_rounded;
  static const history = Icons.history_rounded;
  static const truck = Icons.local_shipping_outlined;
  static const ruler = Icons.straighten_rounded;

  // Settings
  static const details = Icons.badge_outlined;
  static const preferences = Icons.palette_outlined;
  static const language = Icons.language_rounded;
  static const help = Icons.help_outline_rounded;
  static const alerts = Icons.notifications_active_outlined;
  static const darkMode = Icons.dark_mode_outlined;
  static const lightMode = Icons.light_mode_outlined;
  static const logout = Icons.logout_rounded;
  static const info = Icons.info_outline_rounded;
}
