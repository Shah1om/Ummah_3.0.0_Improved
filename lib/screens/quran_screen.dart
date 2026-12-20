import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_settings.dart';
import '../data/models.dart';
import '../core/config.dart';
import '../state/quran_controller.dart';
import '../widgets/common.dart';

const _bismillah =
    'ШЁЩђШіЩ’Щ…Щђ Щ±Щ„Щ„ЩЋЩ‘Щ‡Щђ Щ±Щ„Ш±ЩЋЩ‘Ш­Щ’Щ…ЩЋЩ°Щ†Щђ Щ±Щ„Ш±ЩЋЩ‘Ш­ЩђЩЉЩ…Щђ';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  String _query = '';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<QuranController>().loadSurahs();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<QuranController>();
    final settings = context.watch<AppSettings>();
    final reading = c.current != null;

    return PopScope(
      canPop: !reading,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          c.closeSurah();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: reading
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: c.closeSurah,
                )
              : null,
          title: Text(
            reading ? c.current!.nameEn : 'Священный Коран',
          ),
          actions: [
            if (reading)
              IconButton(
                tooltip: 'Настройки чтения',
                icon: const Icon(Icons.tune),
                onPressed: () => _showReaderSettings(context),
              ),
          ],
        ),
        body: reading
            ? _Reader(
                c: c,
                settings: settings,
              )
            : _SurahList(
                c: c,
                settings: settings,
                query: _query,
                onQueryChanged: (q) {
                  setState(() => _query = q);
                },
              ),
        bottomNavigationBar:
            c.playingGlobal != null ? _QuranPlayerBar(c: c) : null,
      ),
    );
  }

  void _showReaderSettings(BuildContext context) {
    final controller = context.read<QuranController>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Consumer<AppSettings>(
        builder: (ctx, s, _) {
          final theme = Theme.of(ctx);
          final colors = theme.colorScheme;

          final selectedReciter = quranReciters.any(
            (reader) => reader.id == s.audioReciter,
          )
              ? s.audioReciter
              : 'ar.alafasy';

          final selectedTranslation =
              quranTranslations.containsKey(s.translationEdition)
                  ? s.translationEdition
                  : quranTranslations.keys.first;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Настройки чтения',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Перевод'),
                    value: s.showTranslation,
                    onChanged: s.setShowTranslation,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Транскрипция (латиница)'),
                    value: s.showTransliteration,
                    onChanged: s.setShowTransliteration,
                  ),
                  const Divider(height: 24),
                  Text(
                    'Чтец Корана',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedReciter,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    items: [
                      for (final reader in quranReciters)
                        DropdownMenuItem<String>(
                          value: reader.id,
                          child: Text(
                            reader.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (id) async {
                      if (id == null) return;
                      await s.setAudioReciter(id);
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Аудио аятов · потоковое воспроизведение',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.outline,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Язык перевода',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedTranslation,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    items: [
                      for (final entry in quranTranslations.entries)
                        DropdownMenuItem<String>(
                          value: entry.key,
                          child: Text(
                            entry.value,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) async {
                      if (value == null) return;

                      await s.setTranslationEdition(value);

                      final current = controller.current;
                      if (current != null) {
                        await controller.openSurah(current);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Тексты: fawazahmed0/quran-api. '
                    'Перевод Кулиева: tanzil.net.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.outline,
                    ),
                  ),
                  const Divider(height: 32),
                  Text(
                    'Размер арабского текста: '
                    '${s.arabicFontSize.round()}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Slider(
                    min: 18,
                    max: 40,
                    value: s.arabicFontSize,
                    onChanged: s.setArabicFontSize,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Размер перевода: ${s.textFontSize.round()}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Slider(
                    min: 12,
                    max: 26,
                    value: s.textFontSize,
                    onChanged: s.setTextFontSize,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SurahList extends StatelessWidget {
  const _SurahList({
    required this.c,
    required this.settings,
    required this.query,
    required this.onQueryChanged,
  });

  final QuranController c;
  final AppSettings settings;
  final String query;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    if (c.loadingList) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (c.listError != null) {
      return ErrorView(
        message: c.listError!,
        onRetry: c.loadSurahs,
      );
    }

    final q = query.trim().toLowerCase();

    final list = c.surahs.where((s) {
      if (q.isEmpty) return true;

      return s.nameEn.toLowerCase().contains(q) ||
          s.meaning.toLowerCase().contains(q) ||
          s.number.toString() == q;
    }).toList();

    final lastMatches =
        c.surahs.where((s) => s.number == settings.lastSurah).toList();

    final last = lastMatches.isEmpty ? null : lastMatches.first;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        TextField(
          decoration: const InputDecoration(
            hintText: 'Поиск суры по названию '
                'или номеру',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onChanged: onQueryChanged,
        ),
        const SizedBox(height: 12),
        if (last != null && q.isEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.bookmark),
              title: const Text('Продолжить чтение'),
              subtitle: Text(
                '${last.nameEn}, Р°СЏС‚ ${settings.lastAyah}',
              ),
              onTap: () => c.openSurah(last),
            ),
          ),
        for (final s in list)
          Card(
            margin: const EdgeInsets.only(bottom: 6),
            child: ListTile(
              leading: CircleAvatar(
                child: Text('${s.number}'),
              ),
              title: Text(s.nameEn),
              subtitle: Text(
                '${s.meaning} · ${s.nameAr}',
              ),
              trailing: Text(
                '${s.ayahCount} аятов',
              ),
              onTap: () => c.openSurah(s),
            ),
          ),
      ],
    );
  }
}

class _Reader extends StatelessWidget {
  const _Reader({
    required this.c,
    required this.settings,
  });

  final QuranController c;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    if (c.loadingSurah) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (c.surahError != null) {
      return ErrorView(
        message: c.surahError!,
        onRetry: () {
          final current = c.current;
          if (current != null) {
            c.openSurah(current);
          }
        },
      );
    }

    final surah = c.current!;

    final showBismillah = surah.number != 1 && surah.number != 9;

    final offset = showBismillah ? 1 : 0;

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: c.ayahs.length + offset,
      itemBuilder: (context, i) {
        if (showBismillah && i == 0) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              _bismillah,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontSize: settings.arabicFontSize + 2,
              ),
            ),
          );
        }

        final index = i - offset;
        final ayah = c.ayahs[index];

        return _AyahCard(
          surahNumber: surah.number,
          ayah: ayah,
          index: index,
          c: c,
          settings: settings,
        );
      },
    );
  }
}

class _AyahCard extends StatelessWidget {
  const _AyahCard({
    required this.surahNumber,
    required this.ayah,
    required this.index,
    required this.c,
    required this.settings,
  });

  final int surahNumber;
  final Ayah ayah;
  final int index;
  final QuranController c;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final isCurrent = c.playingGlobal == ayah.globalNumber;

    final isPlaying = isCurrent && c.isPlaying;

    final bookmarked = settings.isBookmarked(
      surahNumber,
      ayah.numberInSurah,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: isCurrent ? scheme.primaryContainer : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          c.rememberPosition(ayah.numberInSurah);
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    child: Text(
                      '${ayah.numberInSurah}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: isPlaying ? 'Пауза' : 'Слушать аят',
                    icon: Icon(
                      isPlaying ? Icons.pause_circle : Icons.play_circle,
                    ),
                    onPressed: () {
                      if (isPlaying) {
                        c.pause();
                      } else if (isCurrent) {
                        c.resume();
                      } else {
                        c.playFrom(index);
                      }
                    },
                  ),
                  IconButton(
                    tooltip: 'Закладка',
                    icon: Icon(
                      bookmarked ? Icons.bookmark : Icons.bookmark_border,
                    ),
                    onPressed: () async {
                      await settings.toggleBookmark(
                        surahNumber,
                        ayah.numberInSurah,
                      );
                    },
                  ),
                ],
              ),
              Text(
                ayah.arabic,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontSize: settings.arabicFontSize,
                  height: 1.9,
                ),
              ),
              if (settings.showTransliteration &&
                  ayah.transliteration.isNotEmpty) ...[
                const Divider(),
                Text(
                  ayah.transliteration,
                  style: TextStyle(
                    fontSize: settings.textFontSize,
                    fontStyle: FontStyle.italic,
                    color: scheme.primary,
                  ),
                ),
              ],
              if (settings.showTranslation && ayah.translation.isNotEmpty) ...[
                const Divider(),
                Text(
                  ayah.translation,
                  style: TextStyle(
                    fontSize: settings.textFontSize,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuranPlayerBar extends StatelessWidget {
  const _QuranPlayerBar({
    required this.c,
  });

  final QuranController c;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          border: Border(
            top: BorderSide(
              color: scheme.outlineVariant,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (c.playbackError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  c.playbackError!,
                  style: TextStyle(
                    color: scheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            Row(
              children: [
                Icon(
                  Icons.menu_book_rounded,
                  color: scheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Аят № ${c.playingGlobal}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Предыдущий аят',
                  onPressed: c.previousAyah,
                  icon: const Icon(
                    Icons.skip_previous_rounded,
                  ),
                ),
                IconButton.filled(
                  tooltip: c.isPlaying ? 'Пауза' : 'Продолжить',
                  onPressed: () {
                    if (c.isPlaying) {
                      c.pause();
                    } else {
                      c.resume();
                    }
                  },
                  icon: Icon(
                    c.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                ),
                IconButton(
                  tooltip: 'Следующий аят',
                  onPressed: c.nextAyah,
                  icon: const Icon(
                    Icons.skip_next_rounded,
                  ),
                ),
                PopupMenuButton<double>(
                  tooltip: 'Скорость воспроизведения',
                  initialValue: c.playbackSpeed,
                  onSelected: c.setPlaybackSpeed,
                  itemBuilder: (context) => [
                    for (final speed in [
                      0.5,
                      0.75,
                      1.0,
                      1.25,
                      1.5,
                      1.75,
                      2.0,
                    ])
                      PopupMenuItem<double>(
                        value: speed,
                        child: Text(
                          '${speed}x',
                          style: TextStyle(
                            fontWeight: c.playbackSpeed == speed
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                    ),
                    child: Text(
                      '${c.playbackSpeed}x',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
