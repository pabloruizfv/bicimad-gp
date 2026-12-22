import 'package:bicimad_social/app/theme.dart';
import 'package:bicimad_social/shared/widgets/menu_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('mantiene titulo y muestra logo no interactivo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(appBar: MenuAppBar(title: Text('Mis viajes'))),
      ),
    );

    expect(find.text('Mis viajes'), findsOneWidget);
    final title = tester.element(find.text('Mis viajes'));
    expect(DefaultTextStyle.of(title).style.color, Colors.white);
    final header = tester.widget<Material>(
      find
          .descendant(of: find.byType(AppBar), matching: find.byType(Material))
          .first,
    );
    expect(header.color, bicimadSocialBlue);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byKey(const ValueKey('menu_app_bar_logo')), findsOneWidget);
  });
}
