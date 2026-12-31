class ZikrModel {
  final String id;
  final String nameAr;
  final String nameTr;
  final String nameEn;
  final Map<String, String> localizedNames;
  final int defaultCount;
  final bool isCustom;
  final bool isEditable;

  ZikrModel({
    required this.id,
    required this.nameAr,
    required this.nameTr,
    required this.nameEn,
    Map<String, String>? localizedNames,
    required this.defaultCount,
    this.isCustom = false,
    this.isEditable = false,
  }) : localizedNames = localizedNames ?? const {};

  ZikrModel copyWith({
    String? id,
    String? nameAr,
    String? nameTr,
    String? nameEn,
    Map<String, String>? localizedNames,
    int? defaultCount,
    bool? isCustom,
    bool? isEditable,
  }) {
    return ZikrModel(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameTr: nameTr ?? this.nameTr,
      nameEn: nameEn ?? this.nameEn,
      localizedNames: localizedNames ?? this.localizedNames,
      defaultCount: defaultCount ?? this.defaultCount,
      isCustom: isCustom ?? this.isCustom,
      isEditable: isEditable ?? this.isEditable,
    );
  }

  String getNameForLanguage(String languageCode) {
    final lang = languageCode.trim().toLowerCase();
    final localized = localizedNames[lang];
    if (localized != null && localized.trim().isNotEmpty) {
      return localized.trim();
    }
    switch (lang) {
      case 'ar':
        return nameAr;
      case 'tr':
        return nameTr;
      case 'en':
        return nameEn;
      default:
        return nameEn;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nameAr': nameAr,
      'nameTr': nameTr,
      'nameEn': nameEn,
      'localizedNames': localizedNames,
      'defaultCount': defaultCount,
    };
  }

  factory ZikrModel.fromJson(Map<String, dynamic> json) {
    return ZikrModel(
      id: json['id'],
      nameAr: json['nameAr'],
      nameTr: json['nameTr'],
      nameEn: json['nameEn'],
      localizedNames: (json['localizedNames'] is Map<String, dynamic>)
          ? Map<String, String>.from(json['localizedNames'] as Map<String, dynamic>)
          : const {},
      defaultCount: json['defaultCount'],
    );
  }
}

class DefaultZikrs {
  static final List<ZikrModel> zikrs = [
    ZikrModel(
      id: '1',
      nameAr: 'سُبْحَانَ اللّٰهِ',
      nameTr: 'Sübhanallah',
      nameEn: 'Subhanallah',
      localizedNames: const {
        'tr': 'Sübhanallah',
        'en': 'Subhanallah',
        'ar': 'سُبْحَانَ اللّٰهِ',
        'id': 'Subhanallah',
        'ur': 'سبحان اللہ',
        'bn': 'সুবহানাল্লাহ',
        'ms': 'Subhanallah',
        'fa': 'سبحان الله',
        'fr': 'Soubhanallah',
        'zh': '苏卜哈纳安拉',
        'ja': 'スブハンアッラー',
        'ru': 'Субханаллах',
        'de': 'Subhanallah',
        'sw': 'Subhanallah',
        'ha': 'Subhanallah',
      },
      defaultCount: 33,
      isEditable: true,
    ),
    ZikrModel(
      id: '2',
      nameAr: 'اَلْحَمْدُ لِلّٰهِ',
      nameTr: 'Elhamdülillah',
      nameEn: 'Alhamdulillah',
      localizedNames: const {
        'tr': 'Elhamdülillah',
        'en': 'Alhamdulillah',
        'ar': 'اَلْحَمْدُ لِلّٰهِ',
        'id': 'Alhamdulillah',
        'ur': 'الحمد للہ',
        'bn': 'আলহামদুলিল্লাহ',
        'ms': 'Alhamdulillah',
        'fa': 'الحمد لله',
        'fr': 'Alhamdoulillah',
        'zh': '艾哈姆杜林拉',
        'ja': 'アルハムドゥリッラー',
        'ru': 'Альхамдулиллях',
        'de': 'Alhamdulillah',
        'sw': 'Alhamdulillah',
        'ha': 'Alhamdulillah',
      },
      defaultCount: 33,
      isEditable: true,
    ),
    ZikrModel(
      id: '3',
      nameAr: 'اَللّٰهُ اَكْبَرُ',
      nameTr: 'Allahu Ekber',
      nameEn: 'Allahu Akbar',
      localizedNames: const {
        'tr': 'Allahu Ekber',
        'en': 'Allahu Akbar',
        'ar': 'اَللّٰهُ اَكْبَرُ',
        'id': 'Allahu Akbar',
        'ur': 'اللہ اکبر',
        'bn': 'আল্লাহু আকবার',
        'ms': 'Allahu Akbar',
        'fa': 'الله اکبر',
        'fr': 'Allahu Akbar',
        'zh': '安拉至大',
        'ja': 'アッラーフ・アクバル',
        'ru': 'Аллаху Акбар',
        'de': 'Allahu Akbar',
        'sw': 'Allahu Akbar',
        'ha': 'Allahu Akbar',
      },
      defaultCount: 33,
      isEditable: true,
    ),
    ZikrModel(
      id: '4',
      nameAr: 'لَا إِلٰهَ إِلَّا اللّٰهُ',
      nameTr: 'La ilahe illallah',
      nameEn: 'La ilaha illallah',
      localizedNames: const {
        'tr': 'La ilahe illallah',
        'en': 'La ilaha illallah',
        'ar': 'لَا إِلٰهَ إِلَّا اللّٰهُ',
        'id': 'La ilaha illallah',
        'ur': 'لا الہ الا اللہ',
        'bn': 'লা ইলাহা ইল্লাল্লাহ',
        'ms': 'La ilaha illallah',
        'fa': 'لا إله إلا الله',
        'fr': 'La ilaha illallah',
        'zh': '万物非主，唯有安拉',
        'ja': 'ラー・イラーハ・イッラッラー',
        'ru': 'Ля иляха илляллах',
        'de': 'La ilaha illallah',
        'sw': 'La ilaha illallah',
        'ha': 'La ilaha illallah',
      },
      defaultCount: 100,
      isEditable: true,
    ),
    ZikrModel(
      id: '5',
      nameAr: 'اَسْتَغْفِرُ اللّٰهَ',
      nameTr: 'Estağfirullah',
      nameEn: 'Astaghfirullah',
      localizedNames: const {
        'tr': 'Estağfirullah',
        'en': 'Astaghfirullah',
        'ar': 'اَسْتَغْفِرُ اللّٰهَ',
        'id': 'Astaghfirullah',
        'ur': 'استغفر اللہ',
        'bn': 'আস্তাগফিরুল্লাহ',
        'ms': 'Astaghfirullah',
        'fa': 'استغفر الله',
        'fr': 'Astaghfirullah',
        'zh': '阿斯塔格菲尔拉',
        'ja': 'アスタグフィルッラー',
        'ru': 'Астагфируллах',
        'de': 'Astaghfirullah',
        'sw': 'Astaghfirullah',
        'ha': 'Astaghfirullah',
      },
      defaultCount: 100,
      isEditable: true,
    ),
    ZikrModel(
      id: '6',
      nameAr: 'صَلَّى اللّٰهُ عَلَيْهِ وَسَلَّمَ',
      nameTr: 'Salat-ı Şerif',
      nameEn: 'Salawat',
      localizedNames: const {
        'tr': 'Salat-ı Şerif',
        'en': 'Salawat',
        'ar': 'صَلَّى اللّٰهُ عَلَيْهِ وَسَلَّمَ',
        'id': 'Shalawat',
        'ur': 'درود شریف',
        'bn': 'দরূদ শরীফ',
        'ms': 'Selawat',
        'fa': 'صلوات',
        'fr': 'Salawat',
        'zh': '萨拉瓦特',
        'ja': 'サラワト',
        'ru': 'Салават',
        'de': 'Salawat',
        'sw': 'Salawati',
        'ha': 'Salati',
      },
      defaultCount: 100,
      isEditable: true,
    ),
  ];
}
