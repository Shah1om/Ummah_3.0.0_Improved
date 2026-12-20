import 'package:flutter/material.dart';

import '../data/datasets.dart';
import '../widgets/common.dart';

class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  String _category = 'Все';

  @override
  Widget build(BuildContext context) {
    final lessons = videoLessons
        .where((l) => _category == 'Все' || l.category == _category)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Обучение')),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              children: [
                for (final cat in videoCategories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: _category == cat,
                      onSelected: (_) => setState(() => _category = cat),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: lessons.length,
              itemBuilder: (context, i) {
                final lesson = lessons[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.play_circle_fill,
                        color: Colors.red, size: 36),
                    title: Text(lesson.title),
                    subtitle: Text(lesson.author ?? lesson.category),
                    onTap: () => openExternalUrl(context, lesson.url),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
