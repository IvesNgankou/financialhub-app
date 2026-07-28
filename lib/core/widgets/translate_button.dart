import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/locale_provider.dart';
import '../localization/app_strings.dart';

class TranslateButton extends ConsumerWidget {
  const TranslateButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return IconButton(
      tooltip: AppStrings.of(ref, 'change_language'),
      onPressed: () => ref.read(localeProvider.notifier).toggle(),
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.translate_rounded, size: 20),
          const SizedBox(width: 2),
          Text(locale.languageCode.toUpperCase(),
              style:
                  const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
