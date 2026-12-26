import 'package:flutter/material.dart';

import '../device/wide_layout.dart';

/// Satu tugas dan tombol pilihannya: di kanannya di tampilan komputer kalau
/// tempatnya cukup, selain itu di bawahnya.
class TaskAndChoices extends StatelessWidget {
  const TaskAndChoices({super.key, required this.about, required this.choices});

  final Widget about;
  final Widget choices;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final needed = MediaQuery.textScalerOf(context).scale(420);
      return wideLayout(context) && box.maxWidth >= needed
          ? Row(
              children: [
                Expanded(child: about),
                const SizedBox(width: 20),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * 0.7),
                  child: choices,
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [about, choices],
            );
    },
  );
}
