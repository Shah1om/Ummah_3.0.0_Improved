import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';

import '../core/config.dart';
import '../core/errors.dart';
import '../data/models.dart';
import '../data/quran_api.dart';
import '../services/app_services.dart';

class QuranController extends ChangeNotifier {
  QuranController(this._services) {
    _mediaItemSubscription =
        _services.quranAudio.mediaItem.listen(_onMediaItem);

    _playbackSubscription =
        _services.quranAudio.playbackState.listen(_onPlaybackState);
  }

  final AppServices _services;

  StreamSubscription<MediaItem?>? _mediaItemSubscription;
  StreamSubscription<PlaybackState>? _playbackSubscription;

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
  bool isPlaying = false;
  bool isPaused = false;
  double playbackSpeed = 1.0;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _onMediaItem(MediaItem? item) {
    if (item == null) return;

    final global = item.extras?['globalNumber'];

    if (global is int) {
      playingGlobal = global;

      final surahNumber = item.extras?['surahNumber'];
      final ayahNumber = item.extras?['ayahNumber'];

      if (surahNumber is int && ayahNumber is int) {
        unawaited(
          _services.settings.setLastRead(
            surahNumber,
            ayahNumber,
          ),
        );
      }

      _notify();
    }
  }

  void _onPlaybackState(PlaybackState state) {
    isPlaying = state.playing;

    isPaused =
        !state.playing && state.processingState == AudioProcessingState.ready;

    if (state.processingState == AudioProcessingState.error) {
      playbackError = 'Не удалось воспроизвести аудио.';
    }

    _notify();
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
      if (surahs.isEmpty) {
        await loadSurahs();
      }

      if (requestId != _surahRequestId || _disposed) return;

      final offset = surahs
          .where((s) => s.number < surah.number)
          .fold<int>(0, (sum, s) => sum + s.ayahCount);

      final result = await _services.quran.surah(
        surah.number,
        translation: _services.settings.translationEdition,
        globalOffset: offset,
      );

      if (requestId != _surahRequestId || _disposed) return;

      ayahs = result;
    } catch (e) {
      if (requestId == _surahRequestId && !_disposed) {
        surahError = userMessage(e);
      }
    } finally {
      if (requestId == _surahRequestId && !_disposed) {
        loadingSurah = false;
        _notify();
      }
    }
  }

  Future<void> rememberPosition(int ayahNumber) async {
    final surah = current;
    if (surah == null) return;

    await _services.settings.setLastRead(
      surah.number,
      ayahNumber,
    );
  }

  /// Создаёт очередь только для выбранной суры.
  /// Воспроизведение начинается с выбранного аята.
  List<MediaItem> _buildSurahQueue(
    SurahInfo surah,
    int startAyahNumber,
  ) {
    final reciterId = _services.settings.audioReciter;

    final reciter = quranReciters.firstWhere(
      (reader) => reader.id == reciterId,
      orElse: () => quranReciters.first,
    );

    if (startAyahNumber < 1 || startAyahNumber > surah.ayahCount) {
      throw RangeError.range(
        startAyahNumber,
        1,
        surah.ayahCount,
        'startAyahNumber',
      );
    }

    final offset = surahs
        .where((s) => s.number < surah.number)
        .fold<int>(0, (sum, s) => sum + s.ayahCount);

    return List<MediaItem>.generate(
      surah.ayahCount - startAyahNumber + 1,
      (index) {
        final ayahNumber = startAyahNumber + index;
        final globalNumber = offset + ayahNumber;

        return MediaItem(
          id: QuranApi.audioUrl(
            globalNumber,
            reciterId: reciterId,
          ),
          title: 'Аят $ayahNumber',
          album: '${surah.nameAr} — ${surah.nameEn}',
          artist: reciter.name,
          extras: {
            'globalNumber': globalNumber,
            'surahNumber': surah.number,
            'ayahNumber': ayahNumber,
          },
        );
      },
    );
  }

  Future<void> playFrom(int index) async {
    if (index < 0 || index >= ayahs.length) return;

    final surah = current;
    if (surah == null) return;

    final requestId = ++_playRequestId;

    playbackError = null;
    _notify();

    try {
      if (surahs.isEmpty) {
        await loadSurahs();
      }

      if (requestId != _playRequestId || _disposed) return;

      final ayah = ayahs[index];

      final queue = _buildSurahQueue(
        surah,
        ayah.numberInSurah,
      );

      await _services.quranAudio.setQuranQueue(
        queue,
        initialIndex: 0,
        autoplay: true,
      );
    } catch (e) {
      if (requestId == _playRequestId && !_disposed) {
        playbackError = userMessage(e);
        isPlaying = false;
        isPaused = false;
        _notify();
      }
    }
  }

  Future<void> pause() async {
    await _services.quranAudio.pause();
  }

  Future<void> resume() async {
    playbackError = null;
    await _services.quranAudio.play();
  }

  Future<void> togglePlayback() async {
    if (isPlaying) {
      await pause();
    } else if (isPaused) {
      await resume();
    }
  }

  Future<void> nextAyah() async {
    await _services.quranAudio.skipToNext();
  }

  Future<void> previousAyah() async {
    await _services.quranAudio.skipToPrevious();
  }

  Future<void> setPlaybackSpeed(double speed) async {
    if (speed < 0.5 || speed > 2.0) return;

    await _services.quranAudio.setSpeed(speed);
    playbackSpeed = speed;
    _notify();
  }

  Future<void> stop() async {
    ++_playRequestId;

    try {
      await _services.quranAudio.stop();
    } catch (_) {}

    playingGlobal = null;
    isPlaying = false;
    isPaused = false;
    playbackError = null;
    _notify();
  }

  /// Закрытие экрана чтения не останавливает фоновое аудио.
  Future<void> closeSurah() async {
    ++_surahRequestId;

    current = null;
    ayahs = [];
    loadingSurah = false;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;

    ++_surahRequestId;
    ++_playRequestId;

    _mediaItemSubscription?.cancel();
    _playbackSubscription?.cancel();

    super.dispose();
  }
}
