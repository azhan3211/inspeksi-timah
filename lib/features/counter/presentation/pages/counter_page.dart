import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../application/counter_notifier.dart';
import '../widgets/counter_view.dart';

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  late final CounterNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = CounterNotifier();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.counterPageTitle)),
      body: CounterView(notifier: _notifier),
      floatingActionButton: FloatingActionButton(
        onPressed: _notifier.increment,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
