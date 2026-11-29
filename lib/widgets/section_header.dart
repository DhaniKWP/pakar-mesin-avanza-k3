import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  final String judul;
  final Widget? trailing;

  const SectionHeader({super.key, required this.judul, this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(judul, style: theme.textTheme.labelLarge)),
          ?trailing,
        ],
      ),
    );
  }
}
