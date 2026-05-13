import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class DuaModel {
  final String id;
  final String arabic;
  final String transliteration;
  final String translationAr;
  final String translationEn;
  final String referenceAr;
  final String referenceEn;
  final String category; // travel, road, arrival
  bool isFavorite;

  DuaModel({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.translationAr,
    required this.translationEn,
    required this.referenceAr,
    required this.referenceEn,
    required this.category,
    this.isFavorite = false,
  });
}

class DuaNotifier extends StateNotifier<List<DuaModel>> {
  DuaNotifier() : super(_allDuas) {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList(AppConstants.prefDuaFavorites) ?? [];
    state = state.map((d) {
      d.isFavorite = favs.contains(d.id);
      return d;
    }).toList();
  }

  Future<void> toggleFavorite(String id) async {
    state = state.map((d) {
      if (d.id == id) d.isFavorite = !d.isFavorite;
      return d;
    }).toList();
    final prefs = await SharedPreferences.getInstance();
    final favs = state.where((d) => d.isFavorite).map((d) => d.id).toList();
    await prefs.setStringList(AppConstants.prefDuaFavorites, favs);
  }

  List<DuaModel> getByCategory(String category) =>
      state.where((d) => d.category == category).toList();

  List<DuaModel> get favorites =>
      state.where((d) => d.isFavorite).toList();
}

final duaProvider = StateNotifierProvider<DuaNotifier, List<DuaModel>>(
  (ref) => DuaNotifier(),
);

final List<DuaModel> _allDuas = [
  DuaModel(
    id: 'travel_1',
    arabic: 'اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى، وَمِنَ الْعَمَلِ مَا تَرْضَى، اللَّهُمَّ هَوِّنْ عَلَيْنَا سَفَرَنَا هَذَا، وَاطْوِ عَنَّا بُعْدَهُ',
    transliteration: 'Allahumma inna nasaluka fi safarina hadha al-birra wat-taqwa...',
    translationAr: 'اللهم إنا نسألك في سفرنا هذا البر والتقوى، ومن العمل ما ترضى',
    translationEn: 'O Allah, we ask You on this journey for goodness and piety, and deeds that please You',
    referenceAr: 'صحيح مسلم',
    referenceEn: 'Sahih Muslim',
    category: 'travel',
  ),
  DuaModel(
    id: 'travel_2',
    arabic: 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
    transliteration: 'Subhana alladhi sakhkhara lana hadha wa ma kunna lahu muqrinin...',
    translationAr: 'سبحان الذي سخر لنا هذا وما كنا له مقرنين',
    translationEn: 'Glory be to Him who has subjected this to us, and we were not able to do it ourselves',
    referenceAr: 'سورة الزخرف: 13-14',
    referenceEn: 'Quran 43:13-14',
    category: 'travel',
  ),
  DuaModel(
    id: 'travel_3',
    arabic: 'اللَّهُمَّ أَنْتَ الصَّاحِبُ فِي السَّفَرِ، وَالْخَلِيفَةُ فِي الأَهْلِ',
    transliteration: 'Allahumma anta as-sahibu fis-safar, wal-khalifatu fil-ahl',
    translationAr: 'اللهم أنت الصاحب في السفر والخليفة في الأهل',
    translationEn: 'O Allah, You are the Companion in travel and the Guardian of the family',
    referenceAr: 'صحيح مسلم',
    referenceEn: 'Sahih Muslim',
    category: 'travel',
  ),
  DuaModel(
    id: 'road_1',
    arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
    transliteration: 'Subhanallahi wa bihamdihi, subhanallahil-adhim',
    translationAr: 'سبحان الله وبحمده، سبحان الله العظيم',
    translationEn: 'Glory be to Allah and His praise, Glory be to Allah the Almighty',
    referenceAr: 'صحيح البخاري',
    referenceEn: 'Sahih Bukhari',
    category: 'road',
  ),
  DuaModel(
    id: 'road_2',
    arabic: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    transliteration: 'La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamdu wa huwa ala kulli shay-in qadir',
    translationAr: 'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد',
    translationEn: 'There is no deity except Allah alone, with no partner. To Him belongs dominion and praise',
    referenceAr: 'صحيح مسلم',
    referenceEn: 'Sahih Muslim',
    category: 'road',
  ),
  DuaModel(
    id: 'road_3',
    arabic: 'اللَّهُمَّ اغْفِرْ لِي وَارْحَمْنِي وَاهْدِنِي وَعَافِنِي وَارْزُقْنِي',
    transliteration: 'Allahumma ighfir li warhamni wahdini wa afini warzuqni',
    translationAr: 'اللهم اغفر لي وارحمني واهدني وعافني وارزقني',
    translationEn: 'O Allah, forgive me, have mercy on me, guide me, give me health and provide for me',
    referenceAr: 'صحيح مسلم',
    referenceEn: 'Sahih Muslim',
    category: 'road',
  ),
  DuaModel(
    id: 'road_4',
    arabic: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ وَأَتُوبُ إِلَيْهِ',
    transliteration: 'Astaghfirullaha al-adheem allathi la ilaha illa huwal-Hayyul-Qayyoom wa atoobu ilayh',
    translationAr: 'أستغفر الله العظيم الذي لا إله إلا هو الحي القيوم وأتوب إليه',
    translationEn: 'I seek forgiveness from Allah the Almighty, there is no deity except Him, the Ever-Living, the Sustainer',
    referenceAr: 'سنن الترمذي',
    referenceEn: 'Tirmidhi',
    category: 'road',
  ),
  DuaModel(
    id: 'arrival_1',
    arabic: 'آيِبُونَ تَائِبُونَ عَابِدُونَ لِرَبِّنَا حَامِدُونَ',
    transliteration: 'Ayibuna, taibuna, abiduna, lirabbina hamidun',
    translationAr: 'عائدون تائبون عابدون لربنا حامدون',
    translationEn: 'We return, repent, worship, and praise our Lord',
    referenceAr: 'صحيح مسلم',
    referenceEn: 'Sahih Muslim',
    category: 'arrival',
  ),
  DuaModel(
    id: 'arrival_2',
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَهَا وَخَيْرَ أَهْلِهَا وَخَيْرَ مَا فِيهَا، وَأَعُوذُ بِكَ مِنْ شَرِّهَا وَشَرِّ أَهْلِهَا وَشَرِّ مَا فِيهَا',
    transliteration: 'Allahumma inni asaluka khairaha wa khayra ahliha wa khayra ma fiha...',
    translationAr: 'اللهم إني أسألك خيرها وخير أهلها وخير ما فيها',
    translationEn: 'O Allah, I ask You for its goodness, the goodness of its people and what is in it',
    referenceAr: 'صحيح البخاري',
    referenceEn: 'Sahih Bukhari',
    category: 'arrival',
  ),
  DuaModel(
    id: 'arrival_3',
    arabic: 'الْحَمْدُ لِلَّهِ الَّذِي سَلَّمَنَا وَأَوَانَا، فَنِعْمَ الْمَوْلَى وَنِعْمَ الْمَآبُ',
    transliteration: 'Alhamdulillahi alladhi sallamana wa awana, fani-mal-mawla wa ni-mal-ma-ab',
    translationAr: 'الحمد لله الذي سلمنا وآوانا، فنعم المولى ونعم المآب',
    translationEn: 'Praise be to Allah who kept us safe and gave us shelter, the Best Master and the Best Refuge',
    referenceAr: 'سنن أبي داود',
    referenceEn: 'Abu Dawud',
    category: 'arrival',
  ),
];
