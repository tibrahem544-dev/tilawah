import 'dart:async';

import 'package:flutter/material.dart';

import '../data/quran.dart';
import '../data/reciters.dart';
import '../state/player.dart';
import '../state/position_store.dart';

class SurahScreen extends StatefulWidget {
  const SurahScreen({
    super.key,
    required this.quran,
    required this.player,
    required this.surah,
    this.initialAyah,
    required this.onPositionChanged,
  });

  final Quran quran;
  final TilawahPlayer player;
  final Surah surah;
  final int? initialAyah;
  final ValueChanged<(int, int)?> onPositionChanged;

  @override
  State<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends State<SurahScreen> {
  final Map<int, GlobalKey> _ayahKeys = {};
  final ScrollController _scroll = ScrollController();
  int _lastScrolled = -1;

  @override
  void initState() {
    super.initState();
    final at = widget.initialAyah ?? 1;
    widget.player.attachSurah(widget.surah, at: at);
    widget.player.addListener(_onPlayerChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(at));
  }

  @override
  void dispose() {
    widget.player.removeListener(_onPlayerChanged);
    _scroll.dispose();
    super.dispose();
  }

  void _onPlayerChanged() {
    if (!mounted) return;
    setState(() {});
    final p = widget.player;
    if (p.surah?.number == widget.surah.number && p.isPlaying) {
      _scrollTo(p.currentAyah);
    }
  }

  void _scrollTo(int ayah) {
    if (_lastScrolled == ayah) return;
    final key = _ayahKeys[ayah];
    final ctx = key?.currentContext;
    if (ctx == null) return;
    _lastScrolled = ayah;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 350),
      alignment: 0.25,
    );
  }

  bool get _isCurrentSurah => widget.player.surah?.number == widget.surah.number;

  Future<void> _togglePlay() async {
    final p = widget.player;
    if (!_isCurrentSurah) {
      await p.playSurah(widget.surah, from: 1);
    } else if (p.isPlaying) {
      await p.toggle();
    } else if (p.error != null) {
      await p.playSurah(widget.surah, from: p.currentAyah, to: p.endAyah);
    } else {
      await p.toggle();
    }
    _reportPosition();
  }

  void _reportPosition() {
    final p = widget.player;
    if (p.surah?.number == widget.surah.number) {
      widget.onPositionChanged((widget.surah.number, p.currentAyah));
    }
  }

  Future<void> _openRangeSheet() async {
    final p = widget.player;
    var from = p.startAyah;
    var to = p.endAyah;
    var repeat = p.repeatCount;
    final count = widget.surah.ayahCount;

    final apply = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('نطاق التلاوة والتكرار',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _AyahDropdown(
                        label: 'من آية',
                        value: from,
                        count: count,
                        onChanged: (v) => setSheetState(() {
                          from = v!;
                          if (to < from) to = from;
                        }),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _AyahDropdown(
                        label: 'إلى آية',
                        value: to,
                        count: count,
                        first: from,
                        onChanged: (v) => setSheetState(() => to = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('عدد التكرار', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final r in const [1, 2, 3, 5, 10, 0])
                      ChoiceChip(
                        label: Text(r == 0 ? '∞' : arabicNumber(r)),
                        selected: repeat == r,
                        onSelected: (_) => setSheetState(() => repeat = r),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('ابدأ التلاوة'),
                ),
              ],
            ),
          );
        },
      ),
    );

    if (apply == true) {
      await p.playSurah(widget.surah, from: from, to: to, repeat: repeat);
      _reportPosition();
    }
  }

  Future<void> _openReciterSheet() async {
    final selected = await showModalBottomSheet<Reciter>(
      context: context,
      showDragHandle: true,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('القارئ', style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          for (final r in reciters)
            ListTile(
              title: Text(r.name),
              subtitle: Text(r.note),
              trailing: widget.player.reciter.id == r.id
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.of(context).pop(r),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
    if (selected != null) {
      await widget.player.selectReciter(selected);
      await PositionStore.saveReciter(selected.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final surah = widget.surah;
    final type = surah.revelationType == 'Meccan' ? 'مكية' : 'مدنية';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(surah.name),
            Text('$type · ${arabicNumber(surah.ayahCount)} آيات',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'القارئ',
            onPressed: _openReciterSheet,
            icon: const Icon(Icons.record_voice_over_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: surah.ayahCount + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return surah.hasBasmalaHeader
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          child: Text(
                            widget.quran.basmala,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'AmiriQuran',
                              fontSize: 26,
                              height: 1.9,
                              color: scheme.primary,
                            ),
                          ),
                        )
                      : const SizedBox(height: 12);
                }
                final ayah = index;
                final key = _ayahKeys.putIfAbsent(ayah, () => GlobalKey());
                final isCurrent =
                    _isCurrentSurah && widget.player.currentAyah == ayah;
                return _AyahTile(
                  key: key,
                  text: surah.ayah(ayah),
                  number: ayah,
                  highlighted: isCurrent,
                  onTap: () async {
                    await widget.player.playFrom(ayah);
                    _reportPosition();
                  },
                );
              },
            ),
          ),
          _PlayerPanel(
            player: widget.player,
            surah: surah,
            onPlayPause: _togglePlay,
            onRange: _openRangeSheet,
            isCurrentSurah: _isCurrentSurah,
          ),
        ],
      ),
    );
  }
}

class _AyahTile extends StatelessWidget {
  const _AyahTile({
    super.key,
    required this.text,
    required this.number,
    required this.highlighted,
    required this.onTap,
  });

  final String text;
  final int number;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: highlighted ? scheme.primaryContainer.withValues(alpha: 0.55) : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$text '),
                TextSpan(
                  text: '﴿${arabicNumber(number)}﴾',
                  style: TextStyle(
                    fontFamily: null,
                    fontSize: 17,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.justify,
            style: const TextStyle(
              fontFamily: 'AmiriQuran',
              fontSize: 25,
              height: 2.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerPanel extends StatelessWidget {
  const _PlayerPanel({
    required this.player,
    required this.surah,
    required this.onPlayPause,
    required this.onRange,
    required this.isCurrentSurah,
  });

  final TilawahPlayer player;
  final Surah surah;
  final VoidCallback onPlayPause;
  final VoidCallback onRange;
  final bool isCurrentSurah;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ayah = isCurrentSurah ? player.currentAyah : 1;
    final range = isCurrentSurah
        ? 'آية ${arabicNumber(player.startAyah)}–${arabicNumber(player.endAyah)} · تكرار ${player.repeatLabel}'
        : 'كل السورة';
    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (player.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(player.error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.error, fontSize: 12)),
                ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('آية ${arabicNumber(ayah)} من ${arabicNumber(surah.ayahCount)}',
                            style: theme.textTheme.titleSmall),
                        const SizedBox(height: 2),
                        Text('${player.reciter.name} · $range',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'النطاق والتكرار',
                    onPressed: onRange,
                    icon: const Icon(Icons.repeat),
                  ),
                  IconButton(
                    tooltip: 'الآية السابقة',
                    onPressed: () => player.skip(-1),
                    icon: const Icon(Icons.skip_previous_rounded),
                  ),
                  if (player.loading)
                    const SizedBox(
                      width: 52,
                      height: 52,
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    SizedBox(
                      width: 52,
                      height: 52,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: const CircleBorder(),
                        ),
                        onPressed: onPlayPause,
                        child: Icon(
                          player.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 30,
                        ),
                      ),
                    ),
                  IconButton(
                    tooltip: 'الآية التالية',
                    onPressed: () => player.skip(1),
                    icon: const Icon(Icons.skip_next_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AyahDropdown extends StatelessWidget {
  const _AyahDropdown({
    required this.label,
    required this.value,
    required this.count,
    required this.onChanged,
    this.first = 1,
  });

  final String label;
  final int value;
  final int count;
  final int first;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      items: [
        for (var i = first; i <= count; i++)
          DropdownMenuItem(value: i, child: Text(arabicNumber(i))),
      ],
      onChanged: onChanged,
    );
  }
}
