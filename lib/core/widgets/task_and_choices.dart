import 'package:flutter/material.dart';

import '../device/wide_layout.dart';

/// Satu tugas dan tombol pilihannya: di bawahnya di HP, di kanannya di
/// tampilan komputer.
class TaskAndChoices extends StatelessWidget {
  const TaskAndChoices({super.key, required this.about, required this.choices});

  final Widget about;
  final Widget choices;

  @override
  Widget build(BuildContext context) => wideLayout(context)
      ? Row(
          children: [
            Expanded(child: about),
            const SizedBox(width: 20),
            choices,
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [about, choices],
        );
}
