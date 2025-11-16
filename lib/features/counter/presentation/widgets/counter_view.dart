import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../application/counter_notifier.dart';

class CounterView extends StatelessWidget {
  const CounterView({super.key, required this.notifier});

  final CounterNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ValueListenableBuilder<int>(
        valueListenable: notifier,
        builder: (context, counterValue, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.counterPrompt,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                '$counterValue',
                style: Theme.of(context).textTheme.displayMedium,
              ),
            ],
          );
        },
      ),
    );
  }
}
