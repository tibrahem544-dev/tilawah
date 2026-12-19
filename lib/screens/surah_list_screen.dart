import 'package:flutter/material.dart';

import '../data/quran.dart';
import '../state/player.dart';
import 'surah_screen.dart';

class SurahListScreen extends StatelessWidget {
  const SurahListScreen({
    super.key,
    required this.quran,
    required this.player,
    required this.lastPosition,
    required this.onPositionChanged,
  });

  final Quran quran;
  final TilawahPlayer player;
  final (int, int)? lastPosition;
  final ValueChanged<(int, int)?> onPositionChanged;

  void _open(BuildContext context, int surahNumber, {int? ayah}) {
    final surah = quran.byNumber(surahNumber);
    Navigator.of(context)
        .push(MaterialPageRoute(
          builder: (_) => SurahScreen(
            quran: quran,
            player: player,
            surah: surah,
            initialAyah: ayah,
            onPositionChanged: onPositionChanged,
          ),
        ))
        .then((_) => onPositionChanged(lastPosition));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          itemCount: quran.surahs.length + 2,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Text('القرآن الكريم',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('الحصري والمنشاوي · تلاوة آية آية',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 16),
                  if (lastPosition != null) _continueCard(context, scheme),
                  const SizedBox(height: 8),
                ],
              );
            }
            if (index == quran.surahs.length + 1) {
              return _sourcesFooter(context, theme);
            }
            final surah = quran.surahs[index - 1];
            return _SurahTile(
              surah: surah,
              onTap: () => _open(context, surah.number),
            );
          },
        ),
      ),
    );
  }

  Widget _sourcesFooter(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          Text(
            'نص القرآن من مشروع تنزيل · التلاوة من EveryAyah',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('المصادر والتراخيص'),
                content: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('نص القرآن: ${quran.sourceText}', style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 6),
                      SelectableText(quran.sourceUrl, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 6),
                      Text(quran.license, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 16),
                      Text('التلاوة: أرشيف EveryAyah — everyayah.com', style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 6),
                      Text(
                        'تسجيلات الحصري والمنشاوي آية آية من EveryAyah (VerseByVerseQuran)، '
                        'متاحة للاستخدام غير التجاري مع ذكر المصدر. '
                        'التطبيق مجاني بلا إعلانات ولا اشتراكات.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      Text('الخط: Amiri Quran — SIL Open Font License 1.1',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('تم'),
                  ),
                ],
              ),
            ),
            child: const Text('المصادر والتراخيص'),
          ),
        ],
      ),
    );
  }

  Widget _continueCard(BuildContext context, ColorScheme scheme) {
    final (surahNumber, ayah) = lastPosition!;
    final surah = quran.byNumber(surahNumber);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _open(context, surahNumber, ayah: ayah),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: scheme.primaryContainer,
                child: Icon(Icons.play_arrow_rounded,
                    color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('أكمل من حيث توقفت',
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(color: scheme.primary)),
                    const SizedBox(height: 2),
                    Text('سورة ${surah.name} · آية ${arabicNumber(ayah)}',
                        style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
              Icon(Icons.chevron_left, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({required this.surah, required this.onTap});

  final Surah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final type = surah.revelationType == 'Meccan' ? 'مكية' : 'مدنية';
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(arabicNumber(surah.number),
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: scheme.onPrimaryContainer)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(surah.name,
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text('$type · ${ayahCountLabel(surah.ayahCount)}',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.chevron_left, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
