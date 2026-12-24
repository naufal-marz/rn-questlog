import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/core/l10n/app_localizations.dart';
import 'package:rn_questlog/core/navigation/page_transitions.dart';
import 'package:rn_questlog/core/theme/app_theme.dart';
import 'package:rn_questlog/core/widgets/pull_to_sync.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/core/widgets/relic_checkbox.dart';
import 'package:rn_questlog/core/widgets/relic_header.dart';
import 'package:rn_questlog/core/widgets/relic_panel.dart';
import 'package:rn_questlog/core/widgets/relic_progress_line.dart';
import 'package:rn_questlog/core/widgets/relic_sheet.dart';

void main() {
  Widget app(
    Widget child, {
    Brightness brightness = Brightness.light,
    double textScale = 1,
    bool noAnimation = false,
  }) => MaterialApp(
    theme: buildAppTheme(brightness),
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: noAnimation,
      ),
      child: child!,
    ),
    home: Scaffold(body: child),
  );

  for (final brightness in Brightness.values) {
    testWidgets('komponen tidak meluap di HP kecil dengan huruf besar '
        '(${brightness.name})', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          brightness: brightness,
          textScale: 2,
          ListView(
            children: [
              RelicHeader(
                title: 'Rencanakan Hari Ini',
                subtitle: 'Rabu, 23 September',
                leading: RelicRoundButton(
                  icon: Icons.checklist,
                  tooltip: 'Kiri',
                  onPressed: () {},
                ),
                trailing: RelicRoundButton(
                  icon: Icons.search,
                  tooltip: 'Kanan',
                  onPressed: () {},
                ),
              ),
              const RelicPanel(
                child: Column(
                  children: [
                    RelicSectionTitle('Belum dijadwalkan', info: '12 dari 34'),
                    RelicProgressLine(value: 0.4),
                  ],
                ),
              ),
              RelicButton(
                label: 'Ambil dari Papan Quest',
                icon: Icons.add,
                onPressed: () {},
              ),
              RelicChip(label: 'Tanpa tenggat', selected: true, onTap: () {}),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('kotak centang bisa ditekan dan dibacakan', (tester) async {
    final semantics = tester.ensureSemantics();
    var value = false;
    await tester.pumpWidget(
      app(
        Center(
          child: StatefulBuilder(
            builder: (_, setState) => RelicCheckbox(
              value: value,
              label: 'Belajar',
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(RelicCheckbox)), const Size.square(48));
    await tester.tap(find.byType(RelicCheckbox));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    expect(
      tester.getSemantics(find.byType(RelicCheckbox)),
      isSemantics(label: 'Belajar', isChecked: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('tombol pilihan punya area sentuh 48 dp', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      app(
        Center(
          child: RelicChip(
            label: 'Besok',
            selected: false,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byType(RelicChip));
    expect(box.height, greaterThanOrEqualTo(48));
    await tester.tapAt(box.topCenter + const Offset(0, 2));
    await tester.tapAt(box.center);
    expect(taps, 2);
  });

  testWidgets('lembar bawah terbuka, dan tertutup saat ketuk bagian redup', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showRelicSheet<void>(
              context,
              builder: (_) => const Text('Isi lembar'),
            ),
            child: const Text('Buka'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.text('Isi lembar'), findsOneWidget);
    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();
    expect(find.text('Isi lembar'), findsNothing);
  });

  group('tarik untuk menyinkronkan', () {
    late Completer<void> server;
    late int syncs;

    Future<void> open(
      WidgetTester tester, {
      bool offline = false,
      bool noAnimation = false,
      int rows = 3,
    }) async {
      server = Completer();
      syncs = 0;
      await tester.pumpWidget(
        app(
          noAnimation: noAnimation,
          PullToSync(
            offline: offline,
            onSync: () {
              syncs++;
              return server.future;
            },
            headerBuilder: (pull, syncing) =>
                RelicHeader(title: 'Hari Ini', pull: pull, syncing: syncing),
            bodyBuilder: (physics) => ListView.builder(
              physics: physics,
              padding: const EdgeInsets.only(top: 100),
              itemCount: rows,
              itemBuilder: (_, i) => SizedBox(height: 50, child: Text('$i')),
            ),
          ),
        ),
      );
    }

    double headerHeight(WidgetTester tester) =>
        tester.getSize(find.byType(RelicHeader)).height;
    double rowTop(WidgetTester tester) => tester.getTopLeft(find.text('0')).dy;

    testWidgets('isi dan header turun bersama, lalu kembali', (tester) async {
      await open(tester);
      final row = rowTop(tester);
      final header = headerHeight(tester);

      final finger = await tester.startGesture(const Offset(200, 300));
      await finger.moveBy(const Offset(0, 30)); // melewati batas geser
      await finger.moveBy(const Offset(0, 100));
      await tester.pump();
      final down = rowTop(tester) - row;
      expect(down, greaterThan(RelicHeader.syncExtent));
      expect(headerHeight(tester) - header, moreOrLessEquals(down));
      expect(syncs, 0);

      await finger.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(syncs, 1);
      expect(rowTop(tester) - row, RelicHeader.syncExtent);
      expect(find.text('Menyinkronkan...'), findsOneWidget);

      server.complete();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(rowTop(tester), row);
      expect(headerHeight(tester), header);
      expect(find.text('Menyinkronkan...'), findsNothing);
    });

    testWidgets('tarikan pendek tidak menyinkronkan', (tester) async {
      await open(tester);
      final row = rowTop(tester);
      await tester.drag(find.text('1'), const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(syncs, 0);
      expect(rowTop(tester), row);
    });

    testWidgets('jari kembali ke atas membatalkan tanpa menggulir', (
      tester,
    ) async {
      await open(tester, rows: 40);
      final row = rowTop(tester);
      final finger = await tester.startGesture(const Offset(200, 300));
      await finger.moveBy(const Offset(0, 30));
      await finger.moveBy(const Offset(0, 100));
      await finger.moveBy(const Offset(0, -60));
      await tester.pump();
      expect(rowTop(tester), greaterThan(row));
      await finger.moveBy(const Offset(0, -60));
      await tester.pump(const Duration(seconds: 1));
      await finger.up();
      await tester.pumpAndSettle();
      expect(syncs, 0);
    });

    testWidgets('saat offline layar langsung kembali', (tester) async {
      await open(tester, offline: true);
      final row = rowTop(tester);
      await tester.drag(find.text('1'), const Offset(0, 200));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(syncs, 1);
      expect(rowTop(tester), row); // server belum menjawab
      server.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('tanpa animasi, penanda langsung di tempatnya', (tester) async {
      await open(tester, noAnimation: true);
      final row = rowTop(tester);
      await tester.drag(find.text('1'), const Offset(0, 200));
      await tester.pump();
      expect(rowTop(tester) - row, RelicHeader.syncExtent);
      server.complete();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(rowTop(tester), row);
    });
  });

  group('pindah tab', () {
    Widget tabs(int index, {bool noAnimation = false}) => app(
      noAnimation: noAnimation,
      SlidingTabs(
        index: index,
        children: const [
          MovingPart(child: Text('Satu')),
          MovingPart(child: Text('Dua')),
          MovingPart(child: Text('Tiga')),
        ],
      ),
    );
    double opacity(WidgetTester tester, String text) => tester
        .widget<Opacity>(
          find
              .ancestor(of: find.text(text), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    double left(WidgetTester tester, String text) =>
        tester.getTopLeft(find.text(text)).dx;

    testWidgets('ke kanan: isi baru dari kanan, isi lama ke kiri', (
      tester,
    ) async {
      await tester.pumpWidget(tabs(0));
      await tester.pumpWidget(tabs(1));
      expect(opacity(tester, 'Dua'), 0);
      expect(left(tester, 'Dua'), 36);
      await tester.pump(const Duration(milliseconds: 150));
      expect(opacity(tester, 'Dua'), moreOrLessEquals(0.5, epsilon: 0.05));
      expect(left(tester, 'Dua'), moreOrLessEquals(18, epsilon: 2));
      expect(left(tester, 'Satu'), moreOrLessEquals(-18, epsilon: 2));
      await tester.pumpAndSettle();
      expect(opacity(tester, 'Dua'), 1);
      expect(left(tester, 'Dua'), 0);
      expect(find.text('Satu'), findsNothing);
    });

    testWidgets('ke kiri: arahnya dibalik', (tester) async {
      await tester.pumpWidget(tabs(2));
      await tester.pumpWidget(tabs(0));
      expect(left(tester, 'Satu'), -36);
      await tester.pump(const Duration(milliseconds: 150));
      expect(left(tester, 'Tiga'), greaterThan(0));
      await tester.pumpAndSettle();
      expect(left(tester, 'Satu'), 0);
    });

    testWidgets('diketuk cepat berturut-turut tidak melompat', (tester) async {
      await tester.pumpWidget(tabs(0));
      await tester.pumpWidget(tabs(1));
      await tester.pump(const Duration(milliseconds: 100));

      // Pindah lagi sebelum selesai.
      var x = left(tester, 'Dua');
      var o = opacity(tester, 'Dua');
      await tester.pumpWidget(tabs(2));
      expect(left(tester, 'Dua'), moreOrLessEquals(x));
      expect(opacity(tester, 'Dua'), moreOrLessEquals(o));
      expect(opacity(tester, 'Tiga'), 0);
      await tester.pump(const Duration(milliseconds: 100));

      // Kembali ke tab yang masih terlihat.
      x = left(tester, 'Dua');
      o = opacity(tester, 'Tiga');
      await tester.pumpWidget(tabs(1));
      expect(left(tester, 'Dua'), moreOrLessEquals(x));
      expect(opacity(tester, 'Tiga'), moreOrLessEquals(o));
      await tester.pumpAndSettle();
      expect(left(tester, 'Dua'), 0);
      expect(opacity(tester, 'Dua'), 1);
      expect(find.text('Satu'), findsNothing);
      expect(find.text('Tiga'), findsNothing);
    });

    testWidgets('langsung berganti kalau animasi dimatikan', (tester) async {
      await tester.pumpWidget(tabs(0, noAnimation: true));
      await tester.pumpWidget(tabs(1, noAnimation: true));
      await tester.pump();
      expect(opacity(tester, 'Dua'), 1);
      expect(left(tester, 'Dua'), 0);
      expect(find.text('Satu'), findsNothing);
    });
  });
}
