import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kSecondaryMouseButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:moodiary_diary/src/presentation/widget/diary_tile_frame.dart';
import 'package:moodiary_i18n/moodiary_i18n.dart';
import 'package:mui/mui.dart';
import 'package:mui/testing.dart';

void main() {
  testWidgets('Windows diary card offers actions on right-click', (
    tester,
  ) async {
    var opened = 0;
    var selecting = 0;
    await tester.pumpWidget(
      TranslationProvider(
        child: MuiTestApp(
          home: Center(
            child: DiaryTileFrame(
              onTap: () => opened++,
              onLongPress: () => selecting++,
              child: const Text('Diary entry'),
            ),
          ),
        ),
      ),
    );
    final card = find.text('Diary entry');
    Future<void> openMenu() async {
      final mouse = await tester.startGesture(
        tester.getCenter(card),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await mouse.up();
      await tester.pumpAndSettle();
    }

    await openMenu();
    expect((opened, selecting), (0, 0));
    expect(find.text(l10n.export.selectDiaries), findsOneWidget);
    await tester.tap(find.text(l10n.diary.graphOpenDiary));
    await tester.pumpAndSettle();
    expect((opened, selecting), (1, 0));

    await openMenu();
    await tester.tap(find.text(l10n.export.selectDiaries));
    await tester.pumpAndSettle();
    expect((opened, selecting), (1, 1));
  }, variant: const TargetPlatformVariant({TargetPlatform.windows}));

  testWidgets('diary card exposes selection only while selecting', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      Future<void> mount(bool selecting, bool selected) => tester.pumpWidget(
        MuiTestApp(
          home: MScaffold(
            body: DiaryTileFrame(
              selecting: selecting,
              selected: selected,
              onTap: () {},
              child: const Text('Diary entry'),
            ),
          ),
        ),
      );
      final card = find
          .descendant(
            of: find.byType(DiaryTileFrame),
            matching: find.byType(Semantics),
          )
          .first;
      for (final selected in [false, true]) {
        await mount(true, selected);
        expect(
          tester.getSemantics(card),
          matchesSemantics(
            label: 'Diary entry',
            hasSelectedState: true,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasFocusAction: true,
            isSelected: selected,
            hasTapAction: true,
          ),
        );
      }
      await mount(false, false);
      expect(
        tester.getSemantics(card),
        matchesSemantics(
          label: 'Diary entry',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
          hasTapAction: true,
        ),
      );
    } finally {
      semantics.dispose();
    }
  });
}
