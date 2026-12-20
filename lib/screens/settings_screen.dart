import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/config.dart';
import '../data/app_settings.dart';
import '../data/models.dart';
import '../services/app_services.dart';
import '../state/prayer_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final services = context.read<AppServices>();
    final prayerController = context.read<PrayerController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _Section(
            title: 'Расчёт времени намаза',
          ),
          DropdownButton<CalcMethod>(
            isExpanded: true,
            value: s.method,
            items: [
              for (final m in CalcMethod.values)
                DropdownMenuItem(
                  value: m,
                  child: Text(m.label),
                ),
            ],
            onChanged: (m) async {
              if (m == null) return;

              await s.setMethod(m);
              prayerController.load();
            },
          ),
          const SizedBox(height: 12),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(
                value: 0,
                label: Text('Шафиитский, маликитский, ханбалитский'),
              ),
              ButtonSegment(
                value: 1,
                label: Text('Ханафитский'),
              ),
            ],
            selected: {s.school},
            onSelectionChanged: (selection) async {
              if (selection.isEmpty) return;

              await s.setSchool(selection.first);
              prayerController.load();
            },
          ),
          const SizedBox(height: 16),
          const _Section(
            title: 'Поправки времени (минуты)',
          ),
          for (final p in Prayer.values.where(
            (p) => p.isObligatory && p != Prayer.sunrise,
          ))
            _TuneSlider(
              label: p.titleRu,
              initial: s.tune(p),
              onSaved: (v) async {
                await s.setTune(p, v);
                prayerController.load();
              },
            ),
          const SizedBox(height: 16),
          const _Section(
            title: 'Местоположение',
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Определять местоположение по GPS'),
            subtitle: const Text(
              'Точное время намазов и поиск мечетей рядом. '
              'Для работы необходим доступ к геолокации.',
            ),
            value: s.useGps,
            onChanged: (v) async {
              await s.setUseGps(v);
              prayerController.load();
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Город (если GPS выключен)',
            ),
            trailing: DropdownButton<String>(
              value: cityPresets.any((c) => c.id == s.cityId)
                  ? s.cityId
                  : defaultCityId,
              items: [
                for (final c in cityPresets)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(c.name),
                  ),
              ],
              onChanged: s.useGps
                  ? null
                  : (id) async {
                      if (id == null) return;

                      await s.setCityId(id);
                      prayerController.load();
                    },
            ),
          ),
          const SizedBox(height: 16),
          const _Section(
            title: 'Уведомления',
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Уведомления о намазах'),
            subtitle: const Text(
              'Напоминания за 7 дней вперёд и при наступлении '
              'времени каждого намаза.',
            ),
            value: s.notificationsOn,
            onChanged: (v) async {
              if (v) {
                final messenger = ScaffoldMessenger.of(context);

                final ok = await services.notifications.requestPermission();

                if (!context.mounted) return;

                if (!ok) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Разрешите уведомления в настройках телефона.',
                      ),
                    ),
                  );
                  return;
                }
              }

              await s.setNotificationsOn(v);

              prayerController.load();
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Проверьте выбранный метод расчёта и поправки '
            'времени вместе с вашей местной мечетью '
            'или духовным управлением.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}

class _TuneSlider extends StatefulWidget {
  const _TuneSlider({
    required this.label,
    required this.initial,
    required this.onSaved,
  });

  final String label;
  final int initial;
  final ValueChanged<int> onSaved;

  @override
  State<_TuneSlider> createState() => _TuneSliderState();
}

class _TuneSliderState extends State<_TuneSlider> {
  late double _value = widget.initial.toDouble();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(widget.label),
        ),
        Expanded(
          child: Slider(
            min: -15,
            max: 15,
            divisions: 30,
            label: '${_value.round()} мин',
            value: _value,
            onChanged: (v) {
              setState(() {
                _value = v;
              });
            },
            onChangeEnd: (v) {
              widget.onSaved(v.round());
            },
          ),
        ),
        SizedBox(
          width: 56,
          child: Text(
            '${_value.round()} мин',
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
