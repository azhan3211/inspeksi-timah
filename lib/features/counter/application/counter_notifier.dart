import 'package:flutter/foundation.dart';

class CounterNotifier extends ValueNotifier<int> {
  CounterNotifier() : super(0);

  void increment() {
    value++;
    notifyListeners();
  }
}
