import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';

class DuasScreen extends ConsumerStatefulWidget {
  const DuasScreen({super.key});

  @override
  ConsumerState<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends ConsumerState<DuasScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';

    final tabs = [
      isAr ? 'دعاء السفر' : 'Travel Dua',
      isAr ? 'أذكار الطريق' : 'Road Dhikr',
      isAr ? 'دعاء الوصول' : 'Arrival Dua',
    ];

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isAr ? 'الأدعية والأذكار' : 'Duas & Dhikr'),
          leading: BackButton(onPressed: () => Navigator.pop(context)),
          bottom: TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.onSurfaceVariant,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            tabs: tabs.map((t) => Tab(text: t)).toList(),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _DuaList(category: 'travel', isAr: isAr),
            _DuaList(category: 'road', isAr: isAr),
            _DuaList(category: 'arrival', isAr: isAr),
          ],
        ),
      ),
    );
  }
}

class _DuaList extends StatelessWidget {
  final String category;
  final bool isAr;

  const _DuaList({required this.category, required this.isAr});

  List<_DuaItem> get _duas {
    switch (category) {
      case 'travel':
        return [
          _DuaItem(
            arabic:
                'اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى، وَمِنَ الْعَمَلِ مَا تَرْضَى',
            transliteration:
                'Allahuma inna nasaluka fi safarina hadha al-birra wat-taqwa...',
            translation: isAr
                ? 'اللهم إنا نسألك في سفرنا هذا البر والتقوى'
                : 'O Allah, we ask You on this journey for goodness and piety',
            reference: isAr ? 'صحيح مسلم' : 'Sahih Muslim',
          ),
          _DuaItem(
            arabic:
                'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
            transliteration: 'Subhana alladhi sakhkhara lana hadha...',
            translation: isAr
                ? 'سبحان الذي سخر لنا هذا وما كنا له مقرنين'
                : 'Glory be to the One who has subjected this to us',
            reference: isAr ? 'سورة الزخرف، آية 13' : 'Quran 43:13',
          ),
        ];
      case 'road':
        return [
          _DuaItem(
            arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
            transliteration: 'Subhanallahi wa bihamdihi',
            translation: isAr
                ? 'سبحان الله وبحمده'
                : 'Glory be to Allah and all praise is due to Him',
            reference: isAr ? 'صحيح البخاري' : 'Sahih Bukhari',
          ),
          _DuaItem(
            arabic: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
            transliteration: 'La ilaha illallahu wahdahu la sharika lah',
            translation: isAr
                ? 'لا إله إلا الله وحده لا شريك له'
                : 'There is no deity except Allah alone, with no partner',
            reference: isAr ? 'صحيح مسلم' : 'Sahih Muslim',
          ),
          _DuaItem(
            arabic: 'اللَّهُمَّ اغْفِرْ لِي وَارْحَمْنِي وَاهْدِنِي',
            transliteration: 'Allahumma ighfir li warhamni wahdini',
            translation: isAr
                ? 'اللهم اغفر لي وارحمني واهدني'
                : 'O Allah, forgive me, have mercy on me, and guide me',
            reference: isAr ? 'صحيح البخاري' : 'Sahih Bukhari',
          ),
        ];
      case 'arrival':
        return [
          _DuaItem(
            arabic:
                'آيِبُونَ تَائِبُونَ عَابِدُونَ لِرَبِّنَا حَامِدُونَ',
            transliteration: 'Ayibuna, taibuna, abiduna, lirabbina hamidun',
            translation: isAr
                ? 'عائدون تائبون عابدون لربنا حامدون'
                : 'We return, repent, worship, and praise our Lord',
            reference: isAr ? 'صحيح مسلم' : 'Sahih Muslim',
          ),
          _DuaItem(
            arabic:
                'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَهَا وَخَيْرَ أَهْلِهَا',
            transliteration: 'Allahumma inni asaluka khairaha...',
            translation: isAr
                ? 'اللهم إني أسألك خيرها وخير أهلها'
                : 'O Allah, I ask You for its goodness and the goodness of its people',
            reference: isAr ? 'صحيح البخاري' : 'Sahih Bukhari',
          ),
        ];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _duas;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, i) => _DuaCard(dua: items[i], isAr: isAr),
    );
  }
}

class _DuaItem {
  final String arabic;
  final String transliteration;
  final String translation;
  final String reference;

  const _DuaItem({
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.reference,
  });
}

class _DuaCard extends StatefulWidget {
  final _DuaItem dua;
  final bool isAr;

  const _DuaCard({required this.dua, required this.isAr});

  @override
  State<_DuaCard> createState() => _DuaCardState();
}

class _DuaCardState extends State<_DuaCard> {
  bool _isPlaying = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.secondaryContainer,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                const Icon(Icons.menu_book_rounded,
                    color: AppColors.secondary, size: 18),
                const SizedBox(width: 8),
                Text(
                  widget.dua.reference,
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Arabic text
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.dua.arabic,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    height: 2,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  widget.dua.translation,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ActionButton(
                      icon: _isPlaying
                          ? Icons.stop_rounded
                          : Icons.volume_up_rounded,
                      label: widget.isAr
                          ? (_isPlaying ? 'إيقاف' : 'استمع')
                          : (_isPlaying ? 'Stop' : 'Listen'),
                      color: AppColors.primary,
                      onTap: () => setState(() => _isPlaying = !_isPlaying),
                    ),
                    const SizedBox(width: 12),
                    _ActionButton(
                      icon: Icons.copy_rounded,
                      label: widget.isAr ? 'نسخ' : 'Copy',
                      color: AppColors.secondary,
                      onTap: () {},
                    ),
                    const SizedBox(width: 12),
                    _ActionButton(
                      icon: Icons.share_rounded,
                      label: widget.isAr ? 'مشاركة' : 'Share',
                      color: AppColors.info,
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
