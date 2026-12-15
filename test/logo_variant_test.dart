import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/shared/widgets/astromett_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AstromettLogo selects theme-appropriate supplied asset', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: Center(child: AstromettLogo(size: 36))),
      ),
    );
    await tester.pump();

    var image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName, AstromettLogo.lightAssetPath);
    expect(image.fit, BoxFit.contain);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: const Scaffold(body: Center(child: AstromettLogo(size: 36))),
      ),
    );
    await tester.pumpAndSettle();

    image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName, AstromettLogo.darkAssetPath);
    expect(image.fit, BoxFit.contain);
  });
}
