import '../models/zikr_model.dart';

/// Applies an edit-dialog save without overwriting another language's stored name.
class EditedZikrNames {
  static ZikrModel apply({
    required ZikrModel zikr,
    required String language,
    required String primary,
    required String secondary,
    required int defaultCount,
  }) {
    var nameAr = zikr.nameAr;
    var nameTr = zikr.nameTr;
    var nameEn = zikr.nameEn;

    if (language == 'ar') {
      nameAr = primary;
    } else if (language == 'en') {
      nameEn = primary;
      nameTr = primary;
      nameAr = secondary;
    } else if (language == 'tr') {
      nameTr = primary;
      nameAr = secondary;
    } else {
      if (secondary.isNotEmpty) {
        nameAr = secondary;
      }
    }

    return zikr.copyWith(
      nameAr: nameAr,
      nameTr: nameTr,
      nameEn: nameEn,
      localizedNames: {
        ...zikr.localizedNames,
        language: primary,
        if (language != 'ar' && secondary.isNotEmpty) 'ar': secondary,
      },
      defaultCount: defaultCount,
    );
  }
}
