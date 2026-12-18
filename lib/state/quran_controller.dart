import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../core/errors.dart';
import '../data/models.dart';
import '../data/quran_api.dart';
import '../services/app_services.dart';

/// Коран: защита от устаревших запросов, безопасная очередь аудио и закладки.
class QuranController extends ChangeNotifier {
  QuranController(this._services) {
    _completionSubscription = _player.onPlayerComplete.listen((_) {
      unawaited(_playNext());
    });
  }

  final AppServices _services;
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<void>? _completionSubscription;
  int _surahRequestId = 0;
  int _playRequestId = 0;
  bool _disposed = false;

  List<SurahInfo> surahs = [];
  bool loadingList = false;
  String? listError;

  SurahInfo? current;
  List<Ayah> ayahs = [];
  bool loadingSurah = false;
  String? surahError;
  String? playbackError;

  int? playingGlobal;
  List<Ayah> _queue = [];
  int _queueIndex = 0;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> loadSurahs() async {
    if (surahs.isNotEmpty || loadingList) return;
    loadingList = true;
    listError = null;
    _notify();
    try {
      surahs = await _services.quran.surahs();
    } catch (e) {
      listError = userMessage(e);
    } finally {
      loadingList = false;
      _notify();
    }
  }

  Future<void> openSurah(SurahInfo surah) async {
    final requestId = ++_surahRequestId;
    current = surah;
    ayahs = [];
    surahError = null;
    loadingSurah = true;
    _notify();
    try {
      final offset = surahs
          .where((s) => s.number < surah.number)
          .fold<int>(0, (sum, s) => sum + s.ayahCount);
      final result = await _services.quran.surah(
        surah.number,
        translation: _services.settings.translationEdition,
        globalOffset: offset,
      );
      // Не позволяем старому сетевому ответу перезаписать выбранную пользователем суру.
      if (requestId != _surahRequestId || _disposed) return;
      ayahs = result;
    } catch (e) {
      if (requestId == _surahRequestId) surahError = userMessage(e);
    } finally {
      if (requestId == _surahRequestId) {
        loadingSurah = false;
        _notify();
      }
    }
  }

  Future<void> rememberPosition(int ayahNumber) async {
    final s = current;
    if (s == null) return;
    await _services.settings.setLastRead(s.number, ayahNumber);
  }

  Future<void> closeSurah() async {
    ++_surahRequestId; // Инвалидируем ещё не завершившиеся запросы.
    await stop();
    current = null;
    ayahs = [];
    loadingSurah = false;
    _notify();
  }

  Future<void> playFrom(int index) async {
    if (index < 0 || index >= ayahs.length) return;
    _queue = List<Ayah>.unmodifiable(ayahs);
    _queueIndex = index;
    playbackError = null;
    await _playCurrentQueueItem();
  }

  Future<void> _playCurrentQueueItem() async {
    if (_queueIndex < 0 || _queueIndex >= _queue.length) return;
    final requestId = ++_playRequestId;
    final ayah = _queue[_queueIndex];
    try {
      await _player.stop();
      if (requestId != _playRequestId || _disposed) return;
      final audioUrl = await _services.quran.audioUrl(
        ayah.globalNumber,
        reciterId: _services.settings.audioReciter,
      );
      if (requestId != _playRequestId || _disposed) return;
      playingGlobal = ayah.globalNumber;
      _notify();
      await _player.play(UrlSource(audioUrl));
    } catch (e) {
      if (requestId == _playRequestId) {
        playbackError = 'Не удалось воспроизвести аят. Проверьте интернет и попробуйте ещё раз.';
        playingGlobal = null;
        _notify();
      }
    }
  }

  Future<void> _playNext() async {
    if (playingGlobal == null || _queue.isEmpty) return;
    _queueIndex++;
    if (_queueIndex >= _queue.length) {
      await stop();
      return;
    }
    await _playCurrentQueueItem();
  }

  Future<void> stop() async {
    ++_playRequestId;
    try {
      await _player.stop();
    } catch (_) {}
    playingGlobal = null;
    _queue = [];
    _queueIndex = 0;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    ++_surahRequestId;
    ++_playRequestId;
    _completionSubscription?.cancel();
    unawaited(_player.dispose());
    super.dispose();
  }
}
