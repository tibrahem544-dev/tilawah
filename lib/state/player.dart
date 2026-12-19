import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../data/quran.dart';
import '../data/reciters.dart';

/// Plays ayah-by-ayah recitation, either the whole surah or a chosen range,
/// optionally repeated. The audio player is created on first use so the UI can
/// be built (and widget-tested) without touching platform audio channels.
class TilawahPlayer extends ChangeNotifier {
  TilawahPlayer({this.onAyahChanged});

  final void Function(Surah surah, int ayah)? onAyahChanged;

  AudioPlayer? _player;
  StreamSubscription<ProcessingState>? _stateSub;
  StreamSubscription<PlayerState>? _playerStateSub;
  int _loadToken = 0;

  Surah? surah;
  Reciter reciter = reciters.first;

  /// Inclusive 1-based ayah range currently set.
  int startAyah = 1;
  int endAyah = 1;

  /// How many times the range plays. 0 means keep repeating.
  int repeatCount = 1;
  int _pass = 0;

  int currentAyah = 1;
  bool loading = false;
  String? error;

  bool get isPlaying => _player?.playing ?? false;
  bool get hasSurah => surah != null;
  bool get isEndless => repeatCount == 0;
  String get repeatLabel => isEndless ? '∞' : '×$repeatCount';

  AudioPlayer _ensurePlayer() {
    if (_player != null) return _player!;
    final p = AudioPlayer();
    _player = p;
    _stateSub = p.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) _onAyahFinished();
    });
    _playerStateSub = p.playerStateStream.listen((_) => notifyListeners());
    return p;
  }

  Future<void> selectReciter(Reciter r) async {
    if (r.id == reciter.id) return;
    reciter = r;
    notifyListeners();
    if (surah != null && isPlaying) await _loadAndPlay();
  }

  /// Starts playing [s] from [from], stopping at [to] (defaults to the end of
  /// the surah), repeating the range [repeat] times (0 = endless).
  Future<void> playSurah(
    Surah s, {
    int? from,
    int? to,
    int? repeat,
  }) async {
    surah = s;
    startAyah = (from ?? startAyah).clamp(1, s.ayahCount);
    endAyah = (to ?? s.ayahCount).clamp(startAyah, s.ayahCount);
    if (repeat != null) repeatCount = repeat;
    currentAyah = startAyah;
    _pass = 0;
    notifyListeners();
    await _loadAndPlay();
  }

  /// Points the screen at [s] without loading any audio, so the panel shows
  /// the right place before the listener presses play.
  Future<void> attachSurah(Surah s, {int at = 1}) async {
    final wasOtherSurah = surah?.number != s.number;
    if (wasOtherSurah && isPlaying) await stop();
    surah = s;
    startAyah = at.clamp(1, s.ayahCount);
    endAyah = s.ayahCount;
    currentAyah = startAyah;
    repeatCount = 1;
    _pass = 0;
    error = null;
    notifyListeners();
  }

  Future<void> playFrom(int ayah) async {
    final s = surah;
    if (s == null) return;
    currentAyah = ayah.clamp(1, s.ayahCount);
    if (endAyah < currentAyah) endAyah = s.ayahCount;
    startAyah = currentAyah;
    _pass = 0;
    notifyListeners();
    await _loadAndPlay();
  }

  Future<void> toggle() async {
    final s = surah;
    if (s == null) return;
    final p = _ensurePlayer();
    if (p.playing) {
      await p.pause();
    } else {
      if (p.processingState == ProcessingState.completed ||
          p.duration == null) {
        await _loadAndPlay();
      } else {
        unawaited(p.play());
      }
    }
    notifyListeners();
  }

  Future<void> skip(int delta) async {
    final s = surah;
    if (s == null) return;
    final target = currentAyah + delta;
    if (target < 1 || target > s.ayahCount) return;
    currentAyah = target;
    if (currentAyah < startAyah) startAyah = currentAyah;
    if (currentAyah > endAyah) endAyah = currentAyah;
    notifyListeners();
    await _loadAndPlay();
  }

  Future<void> stop() async {
    await _player?.stop();
    notifyListeners();
  }

  Future<void> _loadAndPlay() async {
    final s = surah;
    if (s == null) return;
    final p = _ensurePlayer();
    final token = ++_loadToken;
    loading = true;
    error = null;
    notifyListeners();
    try {
      await p.setUrl(reciter.urlFor(s.number, currentAyah));
      if (token != _loadToken) return;
      loading = false;
      notifyListeners();
      unawaited(p.play());
      onAyahChanged?.call(s, currentAyah);
    } catch (_) {
      if (token != _loadToken) return;
      loading = false;
      error = 'تعذر تشغيل التلاوة. تأكد من اتصال الإنترنت وحاول تاني.';
      notifyListeners();
    }
  }

  void _onAyahFinished() {
    final s = surah;
    if (s == null) return;
    if (currentAyah < endAyah) {
      currentAyah += 1;
      notifyListeners();
      unawaited(_loadAndPlay());
      return;
    }
    // Reached the end of the range.
    _pass += 1;
    final done = !isEndless && _pass >= repeatCount;
    if (done) {
      currentAyah = endAyah;
      notifyListeners();
      return;
    }
    currentAyah = startAyah;
    notifyListeners();
    unawaited(_loadAndPlay());
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _playerStateSub?.cancel();
    _player?.dispose();
    super.dispose();
  }
}
