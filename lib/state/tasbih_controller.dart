import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../services/app_services.dart';

/// Тасбих. Счёт сохраняется. Когда достигнута цель — переход к следующему зикру (без «лишнего» нажатия).
class TasbihController extends ChangeNotifier {
  TasbihController(this._services)
      : _zikrIndex = _services.settings.tasbihZikrIndex,
        _count = _services.settings.tasbihCount,
        _target = _services.settings.tasbihTarget;

  final AppServices _services;

  static const zikrs = <({String arabic, String ru})>[
    (arabic: 'سُبْحَانَ اللّٰه', ru: 'Субханаллах'),
    (arabic: 'اَلْحَمْدُ لِلّٰه', ru: 'Альхамдулиллях'),
    (arabic: 'اَللّٰهُ أَكْبَر', ru: 'Аллаху акбар'),
    (arabic: 'لَا إِلٰهَ إِلَّا اللّٰه', ru: 'Ля иляха илляллах'),
    (arabic: 'أَسْتَغْفِرُ اللّٰه', ru: 'Астагфируллах'),
  ];

  static const targets = [33, 99, 100];

  int _zikrIndex;
  int _count;
  int _target;
  int completedRounds = 0;

  int get zikrIndex => _zikrIndex;
  int get count => _count;
  int get target => _target;
  ({String arabic, String ru}) get zikr => zikrs[_zikrIndex];

  void tap() {
    _count++;
    if (_count >= _target) {
      HapticFeedback.heavyImpact();
      _count = 0;
      _zikrIndex = (_zikrIndex + 1) % zikrs.length;
      completedRounds++;
    } else {
      HapticFeedback.selectionClick();
    }
    _persist();
  }

  void reset() {
    _count = 0;
    _persist();
  }

  void selectZikr(int index) {
    _zikrIndex = index;
    _count = 0;
    _persist();
  }

  void setTarget(int value) {
    _target = value;
    _count = 0;
    _persist();
  }

  void _persist() {
    _services.settings
        .saveTasbih(zikrIndex: _zikrIndex, count: _count, target: _target);
    notifyListeners();
  }
}
