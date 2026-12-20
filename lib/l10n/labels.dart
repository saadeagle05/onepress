// Translated names for the labels kept in the data models.
//
// The models keep their English `label` (search and saved data use it); screens
// show these instead.

import 'package:flutter/widgets.dart';

import '../data/models/garment.dart';
import '../data/models/product.dart';
import '../data/search.dart';
import 'l10n.dart';

extension ProductCategoryL10n on ProductCategory {
  String labelOf(BuildContext context) {
    final l = context.l10n;
    return switch (this) {
      ProductCategory.women => l.catWomen,
      ProductCategory.men => l.catMen,
      ProductCategory.tech => l.catTech,
      ProductCategory.home => l.catHome,
    };
  }
}

extension GenderL10n on Gender {
  String labelOf(BuildContext context) {
    final l = context.l10n;
    return switch (this) {
      Gender.women => l.genderWomen,
      Gender.men => l.genderMen,
      Gender.unisex => l.genderUnisex,
    };
  }
}

extension SubcategoryL10n on Subcategory {
  String labelOf(BuildContext context) {
    final l = context.l10n;
    return switch (this) {
      Subcategory.womenDresses => l.subWomenDresses,
      Subcategory.womenJeans => l.subWomenJeans,
      Subcategory.womenActivewear => l.subWomenActivewear,
      Subcategory.womenHandbags => l.subWomenHandbags,
      Subcategory.womenShoes => l.subWomenShoes,
      Subcategory.womenCoats => l.subWomenCoats,
      Subcategory.womenSwimwear => l.subWomenSwimwear,
      Subcategory.womenBeauty => l.subWomenBeauty,
      Subcategory.womenClothing => l.subWomenClothing,
      Subcategory.womenAccessories => l.subWomenAccessories,
      Subcategory.menJeans => l.subMenJeans,
      Subcategory.menShirts => l.subMenShirts,
      Subcategory.menOvershirts => l.subMenOvershirts,
      Subcategory.menSportswear => l.subMenSportswear,
      Subcategory.menShoes => l.subMenShoes,
      Subcategory.menWatches => l.subMenWatches,
      Subcategory.menAccessories => l.subMenAccessories,
      Subcategory.menGrooming => l.subMenGrooming,
      Subcategory.menCoats => l.subMenCoats,
      Subcategory.menClothing => l.subMenClothing,
      Subcategory.techAudio => l.subTechAudio,
      Subcategory.techSmartwatches => l.subTechSmartwatches,
      Subcategory.techPhoneAccessories => l.subTechPhoneAccessories,
      Subcategory.techChargers => l.subTechChargers,
      Subcategory.techSpeakers => l.subTechSpeakers,
      Subcategory.techGadgets => l.subTechGadgets,
      Subcategory.homeLamps => l.subHomeLamps,
      Subcategory.homeBedding => l.subHomeBedding,
      Subcategory.homeKitchen => l.subHomeKitchen,
      Subcategory.homeStorage => l.subHomeStorage,
      Subcategory.homeDecor => l.subHomeDecor,
      Subcategory.homeOutdoor => l.subHomeOutdoor,
    };
  }
}

extension SearchSortL10n on SearchSort {
  String labelOf(BuildContext context) {
    final l = context.l10n;
    return switch (this) {
      SearchSort.relevance => l.sortRelevance,
      SearchSort.priceLow => l.sortPriceLow,
      SearchSort.priceHigh => l.sortPriceHigh,
      SearchSort.rating => l.sortRating,
    };
  }
}

extension GarmentSlotL10n on GarmentSlot {
  String labelOf(BuildContext context) {
    final l = context.l10n;
    return switch (this) {
      GarmentSlot.bottom => l.slotBottom,
      GarmentSlot.top => l.slotTop,
      GarmentSlot.shoes => l.slotShoes,
      GarmentSlot.outerwear => l.slotJacket,
      GarmentSlot.accessory => l.slotAccessory,
    };
  }
}

extension SkinToneL10n on SkinTone {
  String labelOf(BuildContext context) {
    final l = context.l10n;
    return switch (this) {
      SkinTone.light => l.skinLight,
      SkinTone.lightMedium => l.skinLightMedium,
      SkinTone.medium => l.skinMedium,
      SkinTone.mediumDeep => l.skinMediumDeep,
      SkinTone.deep => l.skinDeep,
    };
  }
}

extension ModelFigureL10n on ModelFigure {
  String labelOf(BuildContext context) {
    final l = context.l10n;
    return switch (this) {
      ModelFigure.woman => l.figureWoman,
      ModelFigure.man => l.figureMan,
    };
  }
}

extension HairColourL10n on HairColour {
  String labelOf(BuildContext context) {
    final l = context.l10n;
    return switch (this) {
      HairColour.black => l.hairBlack,
      HairColour.brunette => l.hairBrunette,
      HairColour.blonde => l.hairBlonde,
      HairColour.auburn => l.hairAuburn,
      HairColour.platinum => l.hairPlatinum,
    };
  }
}

extension HijabColourL10n on HijabColour {
  String labelOf(BuildContext context) => colourName(context.l10n, label);
}

extension HairStyleL10n on HairStyle {
  String labelOf(BuildContext context, ModelFigure figure) {
    final l = context.l10n;
    return switch ((figure, this)) {
      (ModelFigure.woman, HairStyle.signature) => l.hairstyleLong,
      (ModelFigure.woman, HairStyle.alternate) => l.hairstyleBob,
      (ModelFigure.woman, HairStyle.third) => l.hairstylePonytail,
      (ModelFigure.woman, HairStyle.fourth) => l.hairstyleBraid,
      (ModelFigure.man, HairStyle.signature) => l.hairstyleShort,
      (ModelFigure.man, HairStyle.alternate) => l.hairstyleMedium,
      (ModelFigure.man, HairStyle.third) => l.hairstyleSwept,
      (ModelFigure.man, HairStyle.fourth) => l.hairstyleAfro,
    };
  }
}

extension NamedColourL10n on NamedColour {
  String labelOf(BuildContext context) => colourName(context.l10n, name);
}

/// A colour's English name ('Navy') in the current language. Unknown names
/// are shown as they are.
String colourName(AppLocalizations l, String english) => switch (english) {
  'Ecru' => l.colourEcru,
  'White' => l.colourWhite,
  'Black' => l.colourBlack,
  'Camel' => l.colourCamel,
  'Denim' => l.colourDenim,
  'Stone' => l.colourStone,
  'Olive' => l.colourOlive,
  'Navy' => l.colourNavy,
  'Sand' => l.colourSand,
  'Sage' => l.colourSage,
  'Rust' => l.colourRust,
  'Blush' => l.colourBlush,
  'Cocoa' => l.colourCocoa,
  'Silver' => l.colourSilver,
  'Gold' => l.colourGold,
  'Amber' => l.colourAmber,
  'Charcoal' => l.colourCharcoal,
  'Terracotta' => l.colourTerracotta,
  'Emerald' => l.colourEmerald,
  'Burgundy' => l.colourBurgundy,
  'Lilac' => l.colourLilac,
  'Ivory' => l.colourIvory,
  _ => english,
};

/// A profile style tag ('Smart casual', see styleOptions) in the current
/// language.
String styleName(BuildContext context, String english) {
  final l = context.l10n;
  return switch (english) {
    'Minimal' => l.styleMinimal,
    'Classic' => l.styleClassic,
    'Smart casual' => l.styleSmartCasual,
    'Streetwear' => l.styleStreetwear,
    'Modest' => l.styleModest,
    'Athleisure' => l.styleAthleisure,
    'Boho' => l.styleBoho,
    _ => english,
  };
}

/// A popular search ([ProductSearch.popular]) in the shopper's language.
/// Tapping it still searches the English word, which is what the catalogue
/// is written in.
String popularSearchLabel(BuildContext context, String term) {
  final l = context.l10n;
  return switch (term) {
    'Jeans' => l.searchTermJeans,
    'Dresses' => l.searchTermDresses,
    'Sneakers' => l.searchTermSneakers,
    'Overshirt' => l.searchTermOvershirt,
    'Earbuds' => l.searchTermEarbuds,
    'Air fryer' => l.searchTermAirFryer,
    _ => term,
  };
}
