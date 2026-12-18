import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_settings.dart';
import '../data/models.dart';
import '../core/config.dart';
import '../state/quran_controller.dart';
import '../widgets/common.dart';

const _bismillah = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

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
      if (mounted) context.read<QuranController>().loadSurahs();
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
        if (!didPop) c.closeSurah();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: reading
              ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: c.closeSurah)
              : null,
          title: Text(reading ? c.current!.nameEn : 'Священный Коран'),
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
            ? _Reader(c: c, settings: settings)
            : _SurahList(
                c: c,
                settings: settings,
                query: _query,
                onQueryChanged: (q) => setState(() => _query = q),
              ),
      ),
    );
  }

  void _showReaderSettings(BuildContext context) {
    final c = context.read<QuranController>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Consumer<AppSettings>(
        builder: (ctx, s, _) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Настройки чтения', style: Theme.of(ctx).textTheme.titleLarge),
                SwitchListTile(
                  title: const Text('Перевод'),
                  value: s.showTranslation,
                  onChanged: s.setShowTranslation,
                ),
                SwitchListTile(
                  title: const Text('Транскрипция (латиница)'),
                  value: s.showTransliteration,
                  onChanged: s.setShowTransliteration,
                ),
                const SizedBox(height: 12),
                const Text('Чтец Корана', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  'Аудио аятов · потоковое воспроизведение',
                  style: TextStyle(fontSize: 12, color: Theme.of(ctx).colorScheme.outline),
                ),
                DropdownButton<String>(
                  isExpanded: true,
                  value: quranReciters.any((reader) => reader.id == s.audioReciter)
                      ? s.audioReciter
                      : 'ar.alafasy',
                  items: [
                    for (final reader in quranReciters)
                      DropdownMenuItem(
                        value: reader.id,
                        child: Text(reader.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (id) async {
                    if (id == null) return;
                    await s.setAudioReciter(id);
                    await c.stop();
                  },
                ),
                const SizedBox(height: 12),
                const Text('Язык перевода', style: TextStyle(fontWeight: FontWeight.w600)),
                DropdownButton<String>(
                  isExpanded: true,
                  value: quranTranslations.containsKey(s.translationEdition)
                      ? s.translationEdition
                      : quranTranslations.keys.first,
                  items: [
                    for (final e in quranTranslations.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) async {
                    if (v == null) return;
                    await s.setTranslationEdition(v);
                    final current = c.current;
                    if (current != null) c.openSurah(current);
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'Тексты: fawazahmed0/quran-api. Перевод Кулиева: tanzil.net.',
                  style: TextStyle(fontSize: 12, color: Theme.of(ctx).colorScheme.outline),
                ),
                const SizedBox(height: 8),
                Text('Размер арабского текста: ${s.arabicFontSize.round()}'),
                Slider(
                  min: 18,
                  max: 40,
                  value: s.arabicFontSize,
                  onChanged: s.setArabicFontSize,
                ),
                Text('Размер перевода: ${s.textFontSize.round()}'),
                Slider(
                  min: 12,
                  max: 26,
                  value: s.textFontSize,
                  onChanged: s.setTextFontSize,
                ),
              ],
            ),
          ),
        ),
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
    if (c.loadingList) return const Center(child: CircularProgressIndicator());
    if (c.listError != null) {
      return ErrorView(message: c.listError!, onRetry: c.loadSurahs);
    }

    final q = query.trim().toLowerCase();
    final list = c.surahs.where((s) {
      if (q.isEmpty) return true;
      return s.nameEn.toLowerCase().contains(q) ||
          s.meaning.toLowerCase().contains(q) ||
          s.number.toString() == q;
    }).toList();

    final lastMatches = c.surahs.where((s) => s.number == settings.lastSurah).toList();
    final last = lastMatches.isEmpty ? null : lastMatches.first;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        TextField(
          decoration: const InputDecoration(
            hintText: 'Поиск суры по названию или номеру',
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
              subtitle: Text('${last.nameEn}, аят ${settings.lastAyah}'),
              onTap: () => c.openSurah(last),
            ),
          ),
        for (final s in list)
          Card(
            margin: const EdgeInsets.only(bottom: 6),
            child: ListTile(
              leading: CircleAvatar(child: Text('${s.number}')),
              title: Text(s.nameEn),
              subtitle: Text('${s.meaning}  ·  ${s.nameAr}'),
              trailing: Text('${s.ayahCount} аятов'),
              onTap: () => c.openSurah(s),
            ),
          ),
      ],
    );
  }
}

class _Reader extends StatelessWidget {
  const _Reader({required this.c, required this.settings});

  final QuranController c;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    if (c.loadingSurah) return const Center(child: CircularProgressIndicator());
    if (c.surahError != null) {
      return ErrorView(message: c.surahError!, onRetry: () => c.openSurah(c.current!));
    }
    final surah = c.current!;
    // В аятах alquran.cloud Бисмиллях входит только в суру 1; в остальных (кроме 9) выводим отдельно.
    final showBismillah = surah.number != 1 && surah.number != 9;
    final offset = showBismillah ? 1 : 0;

    final errorOffset = c.playbackError == null ? 0 : 1;

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: c.ayahs.length + offset + errorOffset,
      itemBuilder: (context, i) {
        if (errorOffset == 1 && i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InfoCard(
              child: Text(c.playbackError!),
            ),
          );
        }
        final contentIndex = i - errorOffset;
        if (showBismillah && contentIndex == 0) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              _bismillah,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(fontSize: settings.arabicFontSize + 2),
            ),
          );
        }
        final index = contentIndex - offset;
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
    final isPlaying = c.playingGlobal == ayah.globalNumber;
    final bookmarked = settings.isBookmarked(surahNumber, ayah.numberInSurah);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: isPlaying ? scheme.primaryContainer : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => c.rememberPosition(ayah.numberInSurah),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(radius: 14, child: Text('${ayah.numberInSurah}', style: const TextStyle(fontSize: 12))),
                  const Spacer(),
                  IconButton(
                    tooltip: isPlaying ? 'Стоп' : 'Слушать с этого аята',
                    icon: Icon(isPlaying ? Icons.stop_circle : Icons.play_circle),
                    onPressed: () => isPlaying ? c.stop() : c.playFrom(index),
                  ),
                  IconButton(
                    tooltip: 'Закладка',
                    icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border),
                    onPressed: () async {
                      await settings.toggleBookmark(surahNumber, ayah.numberInSurah);
                    },
                  ),
                ],
              ),
              Text(
                ayah.arabic,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: TextStyle(fontSize: settings.arabicFontSize, height: 1.9),
              ),
              if (settings.showTransliteration && ayah.transliteration.isNotEmpty) ...[
                const Divider(),
                Text(
                  ayah.transliteration,
                  style: TextStyle(fontSize: settings.textFontSize, fontStyle: FontStyle.italic, color: scheme.primary),
                ),
              ],
              if (settings.showTranslation && ayah.translation.isNotEmpty) ...[
                const Divider(),
                Text(ayah.translation, style: TextStyle(fontSize: settings.textFontSize)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
