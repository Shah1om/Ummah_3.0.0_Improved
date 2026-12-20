import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/tasbih_controller.dart';

class TasbihScreen extends StatelessWidget {
  const TasbihScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TasbihController>();
    final scheme = Theme.of(context).colorScheme;
    final n = TasbihController.zikrs.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Тасбих'),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'Цель',
            icon: const Icon(Icons.flag),
            onSelected: c.setTarget,
            itemBuilder: (_) => [
              for (final t in TasbihController.targets)
                PopupMenuItem(value: t, child: Text('$t раз')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Предыдущий зикр',
                icon: const Icon(Icons.arrow_back_ios),
                onPressed: () => c.selectZikr((c.zikrIndex - 1 + n) % n),
              ),
              Column(
                children: [
                  Text(c.zikr.arabic, style: const TextStyle(fontSize: 24)),
                  Text(c.zikr.ru,
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              IconButton(
                tooltip: 'Следующий зикр',
                icon: const Icon(Icons.arrow_forward_ios),
                onPressed: () => c.selectZikr((c.zikrIndex + 1) % n),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: c.tap,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primary,
                    boxShadow: [
                      BoxShadow(
                          color: scheme.primary.withValues(alpha: 0.3),
                          blurRadius: 20,
                          spreadRadius: 4)
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${c.count}',
                        style: TextStyle(
                            fontSize: 80,
                            fontWeight: FontWeight.bold,
                            color: scheme.onPrimary),
                      ),
                      Text('из ${c.target}',
                          style:
                              TextStyle(fontSize: 18, color: scheme.onPrimary)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Text('Завершено циклов за сессию: ${c.completedRounds}'),
          Padding(
            padding: const EdgeInsets.all(24),
            child: FilledButton.tonal(
                onPressed: c.reset, child: const Text('Сбросить счёт')),
          ),
        ],
      ),
    );
  }
}
