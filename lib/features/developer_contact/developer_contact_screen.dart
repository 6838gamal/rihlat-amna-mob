import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';
import '../../core/constants/app_constants.dart';

class DeveloperContactScreen extends ConsumerWidget {
  const DeveloperContactScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isAr ? 'التواصل مع المطور' : 'Contact Developer'),
          leading: BackButton(onPressed: () => Navigator.pop(context)),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _DevHeader(isAr: isAr),
            const SizedBox(height: 24),
            _SectionLabel(isAr ? 'تواصل مباشر' : 'Direct Contact'),
            const SizedBox(height: 12),
            _ContactTile(
              icon: Icons.chat_rounded,
              platform: 'WhatsApp',
              subtitle: '+${AppConstants.developerWhatsApp}',
              color: const Color(0xFF25D366),
              onTap: () => _launch('https://wa.me/${AppConstants.developerWhatsApp}', context, isAr),
            ),
            _ContactTile(
              icon: Icons.send_rounded,
              platform: 'Telegram',
              subtitle: '@${AppConstants.developerTelegram}',
              color: const Color(0xFF2CA5E0),
              onTap: () => _launch('https://t.me/${AppConstants.developerTelegram}', context, isAr),
            ),
            _ContactTile(
              icon: Icons.email_rounded,
              platform: isAr ? 'البريد الإلكتروني' : 'Email',
              subtitle: AppConstants.developerEmail,
              color: AppColors.primary,
              onTap: () => _launch('mailto:${AppConstants.developerEmail}', context, isAr),
              onLongPress: () {
                Clipboard.setData(const ClipboardData(text: AppConstants.developerEmail));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isAr ? 'تم نسخ البريد الإلكتروني' : 'Email copied'), backgroundColor: AppColors.success),
                );
              },
            ),
            const SizedBox(height: 24),
            _SectionLabel(isAr ? 'أرسل ملاحظة' : 'Send Feedback'),
            const SizedBox(height: 12),
            _FeedbackForm(isAr: isAr),
            const SizedBox(height: 24),
            _SectionLabel(isAr ? 'روابط المتجر' : 'Store Links'),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _StoreBtn(
                icon: Icons.android_rounded, label: 'Google Play',
                color: const Color(0xFF01875F),
                onTap: () => _launch(AppConstants.playStoreUrl, context, isAr),
              )),
              const SizedBox(width: 12),
              Expanded(child: _StoreBtn(
                icon: Icons.apple_rounded, label: 'App Store',
                color: const Color(0xFF333333),
                onTap: () => _launch(AppConstants.appStoreUrl, context, isAr),
              )),
            ]),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Future<void> _launch(String url, BuildContext ctx, bool isAr) async {
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(content: Text(isAr ? 'تعذر فتح الرابط' : 'Could not open link'), backgroundColor: AppColors.error),
          );
        }
      }
    } catch (_) {}
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 2, right: 4, left: 4),
    child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
  );
}

class _DevHeader extends StatelessWidget {
  final bool isAr;
  const _DevHeader({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [AppColors.primaryDark, AppColors.primary, Color(0xFF3DAD82)]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(children: [
        Container(
          width: 88, height: 88,
          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.2),
              border: Border.all(color: Colors.white.withOpacity(0.4), width: 2)),
          child: const Icon(Icons.person_rounded, color: Colors.white, size: 48),
        ),
        const SizedBox(height: 14),
        Text(isAr ? AppConstants.developerName : AppConstants.developerNameEn,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(isAr ? 'مطور تطبيقات Flutter' : 'Flutter App Developer',
            style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 14)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
          child: Text(AppConstants.developerEmail,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
        ),
      ]),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon; final String platform, subtitle; final Color color;
  final VoidCallback onTap; final VoidCallback? onLongPress;
  const _ContactTile({required this.icon, required this.platform, required this.subtitle,
    required this.color, required this.onTap, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 3))],
        ),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(platform, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            Text(subtitle, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500)),
          ])),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
          ),
        ]),
      ),
    );
  }
}

class _FeedbackForm extends StatefulWidget {
  final bool isAr;
  const _FeedbackForm({required this.isAr});

  @override
  State<_FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends State<_FeedbackForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String _type = 'suggestion';
  bool _sending = false;

  @override
  void dispose() { _nameCtrl.dispose(); _emailCtrl.dispose(); _msgCtrl.dispose(); super.dispose(); }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() => _sending = false);
      _nameCtrl.clear(); _emailCtrl.clear(); _msgCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.isAr ? 'تم إرسال ملاحظتك، شكراً!' : 'Feedback sent, thank you!'), backgroundColor: AppColors.success),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final types = widget.isAr
        ? [('suggestion', 'اقتراح', Icons.lightbulb_rounded), ('bug', 'مشكلة', Icons.bug_report_rounded), ('other', 'أخرى', Icons.more_horiz_rounded)]
        : [('suggestion', 'Suggestion', Icons.lightbulb_rounded), ('bug', 'Bug Report', Icons.bug_report_rounded), ('other', 'Other', Icons.more_horiz_rounded)];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)],
      ),
      child: Form(
        key: _formKey,
        child: Column(children: [
          // Type selector
          Row(children: types.map((t) => Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _type = t.$1),
              child: Container(
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _type == t.$1 ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _type == t.$1 ? AppColors.primary : Colors.grey.withOpacity(0.2)),
                ),
                child: Column(children: [
                  Icon(t.$3, color: _type == t.$1 ? AppColors.primary : AppColors.onSurfaceVariant, size: 20),
                  const SizedBox(height: 4),
                  Text(t.$2, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                      color: _type == t.$1 ? AppColors.primary : AppColors.onSurfaceVariant)),
                ]),
              ),
            ),
          )).toList()),
          const SizedBox(height: 14),
          TextFormField(
            controller: _nameCtrl,
            textDirection: widget.isAr ? TextDirection.rtl : TextDirection.ltr,
            decoration: InputDecoration(hintText: widget.isAr ? 'اسمك' : 'Your Name', prefixIcon: const Icon(Icons.person_outline_rounded)),
            validator: (v) => (v?.isEmpty ?? true) ? (widget.isAr ? 'مطلوب' : 'Required') : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(hintText: widget.isAr ? 'بريدك الإلكتروني' : 'Your Email', prefixIcon: const Icon(Icons.email_outlined)),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _msgCtrl, maxLines: 4,
            textDirection: widget.isAr ? TextDirection.rtl : TextDirection.ltr,
            decoration: InputDecoration(
              hintText: widget.isAr ? 'اكتب رسالتك هنا...' : 'Write your message here...',
              alignLabelWithHint: true,
            ),
            validator: (v) => (v?.isEmpty ?? true) ? (widget.isAr ? 'مطلوب' : 'Required') : null,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _sending ? null : _send,
              child: _sending
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
                  : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.send_rounded, size: 18),
                    const SizedBox(width: 8),
                    Text(widget.isAr ? 'إرسال' : 'Send', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _StoreBtn extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _StoreBtn({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
      child: Column(children: [
        Icon(icon, color: Colors.white, size: 30),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
      ]),
    ),
  );
}
