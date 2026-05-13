import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';
import '../../shared/providers/dua_provider.dart';

class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key});

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  bool _voicePlaying = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';
        final tabs = isAr
            ? ['دعاء السفر', 'أذكار الطريق', 'دعاء الوصول', 'المفضلة']
            : ['Travel Dua', 'Road Dhikr', 'Arrival Dua', 'Favorites'];

        return Directionality(
          textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            appBar: AppBar(
              title: Text(isAr ? 'الأدعية والأذكار' : 'Duas & Dhikr'),
              leading: BackButton(onPressed: () => Navigator.pop(context)),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(left: 8, right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _voicePlaying = !_voicePlaying),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _voicePlaying ? AppColors.primary : AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(_voicePlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: _voicePlaying ? Colors.white : AppColors.primary, size: 16),
                        const SizedBox(width: 4),
                        Text(isAr ? 'تشغيل تلقائي' : 'Auto Play',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                                color: _voicePlaying ? Colors.white : AppColors.primary)),
                      ]),
                    ),
                  ),
                ),
              ],
              bottom: TabBar(
                controller: _tabCtrl,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.onSurfaceVariant,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: tabs.map((t) => Tab(text: t)).toList(),
              ),
            ),
            body: Column(
              children: [
                if (_voicePlaying) _AutoPlayBanner(isAr: isAr),
                Expanded(
                  child: TabBarView(
                    controller: _tabCtrl,
                    children: [
                      _DuaList(category: 'travel', isAr: isAr),
                      _DuaList(category: 'road', isAr: isAr),
                      _DuaList(category: 'arrival', isAr: isAr),
                      _FavoritesList(isAr: isAr),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AutoPlayBanner extends StatelessWidget {
  final bool isAr;
  const _AutoPlayBanner({required this.isAr});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    color: AppColors.primary.withOpacity(0.1),
    child: Row(children: [
      const Icon(Icons.volume_up_rounded, color: AppColors.primary, size: 18),
      const SizedBox(width: 8),
      Text(isAr ? 'التشغيل التلقائي نشط أثناء القيادة' : 'Auto-play active while driving',
          style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600)),
      const Spacer(),
      Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.success)),
    ]),
  );
}

class _DuaList extends ConsumerWidget {
  final String category; final bool isAr;
  const _DuaList({required this.category, required this.isAr});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(duaProvider.notifier);
    final duas = ref.watch(duaProvider).where((d) => d.category == category).toList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: duas.length,
      itemBuilder: (ctx, i) => _DuaCard(dua: duas[i], isAr: isAr, onFavorite: () => notifier.toggleFavorite(duas[i].id)),
    );
  }
}

class _FavoritesList extends ConsumerWidget {
  final bool isAr;
  const _FavoritesList({required this.isAr});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(duaProvider.notifier);
    final favs = ref.watch(duaProvider).where((d) => d.isFavorite).toList();
    if (favs.isEmpty) return _EmptyFavorites(isAr: isAr);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: favs.length,
      itemBuilder: (ctx, i) => _DuaCard(dua: favs[i], isAr: isAr, onFavorite: () => notifier.toggleFavorite(favs[i].id)),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  final bool isAr;
  const _EmptyFavorites({required this.isAr});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.favorite_border_rounded, size: 60, color: AppColors.primary.withOpacity(0.3)),
      const SizedBox(height: 16),
      Text(isAr ? 'لا توجد أدعية مفضلة بعد' : 'No favorite duas yet',
          style: TextStyle(color: AppColors.onSurface.withOpacity(0.5), fontSize: 15)),
      const SizedBox(height: 8),
      Text(isAr ? 'اضغط ❤️ لإضافة دعاء للمفضلة' : 'Tap ❤️ to add duas to favorites',
          style: TextStyle(color: AppColors.onSurface.withOpacity(0.4), fontSize: 13)),
    ]),
  );
}

class _DuaCard extends StatefulWidget {
  final DuaModel dua; final bool isAr; final VoidCallback onFavorite;
  const _DuaCard({required this.dua, required this.isAr, required this.onFavorite});

  @override
  State<_DuaCard> createState() => _DuaCardState();
}

class _DuaCardState extends State<_DuaCard> with SingleTickerProviderStateMixin {
  bool _playing = false;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _pulse = Tween<double>(begin: 1.0, end: 1.05).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) _pulseCtrl.repeat(reverse: true);
    else _pulseCtrl.stop();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (ctx, child) => Transform.scale(
        scale: _playing ? _pulse.value : 1.0,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _playing ? AppColors.secondary.withOpacity(0.2) : AppColors.secondary.withOpacity(0.06),
                blurRadius: _playing ? 20 : 12, offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(children: [
                const Icon(Icons.menu_book_rounded, color: AppColors.secondary, size: 16),
                const SizedBox(width: 8),
                Text(widget.isAr ? widget.dua.referenceAr : widget.dua.referenceEn,
                    style: const TextStyle(color: AppColors.secondary, fontSize: 12, fontWeight: FontWeight.w600)),
                const Spacer(),
                GestureDetector(
                  onTap: widget.onFavorite,
                  child: Icon(
                    widget.dua.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: widget.dua.isFavorite ? AppColors.error : AppColors.onSurfaceVariant,
                    size: 20,
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(
                  widget.dua.arabic,
                  textDirection: TextDirection.rtl, textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, height: 2.0, fontWeight: FontWeight.w600,
                      color: _playing ? AppColors.primaryDark : null),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  widget.isAr ? widget.dua.translationAr : widget.dua.translationEn,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, height: 1.6, color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _ActionBtn(
                    icon: _playing ? Icons.pause_circle_rounded : Icons.play_circle_rounded,
                    label: widget.isAr ? (_playing ? 'إيقاف' : 'استمع') : (_playing ? 'Stop' : 'Listen'),
                    color: AppColors.primary, onTap: _togglePlay,
                  ),
                  const SizedBox(width: 10),
                  _ActionBtn(
                    icon: Icons.copy_rounded, label: widget.isAr ? 'نسخ' : 'Copy',
                    color: AppColors.secondary,
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: widget.dua.arabic));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(widget.isAr ? 'تم نسخ الدعاء' : 'Dua copied'), backgroundColor: AppColors.success),
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  _ActionBtn(icon: Icons.share_rounded, label: widget.isAr ? 'مشاركة' : 'Share', color: AppColors.info, onTap: () {}),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.2))),
      child: Row(children: [
        Icon(icon, color: color, size: 16), const SizedBox(width: 5),
        Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}
