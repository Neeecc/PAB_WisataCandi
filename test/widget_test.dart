import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi/main.dart';
import 'package:wisata_candi/services/crypto_service.dart';

void main() {
  testWidgets('Menampilkan halaman utama wisata candi', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    expect(find.text('Wisata Candi'), findsOneWidget);
    expect(find.text('Candi Borobudur'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Favorite'), findsOneWidget);
  });

  testWidgets('Pendaftaran disimpan dan akun dapat digunakan untuk sign in', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belum punya akun? Sign Up'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Nama Tes');
    await tester.enterText(find.byType(TextField).at(1), 'akun_tes');
    expect(
      tester.widget<TextField>(find.byType(TextField).at(2)).obscureText,
      isTrue,
    );
    await tester.tap(find.byTooltip('Tampilkan kata sandi'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(2)).obscureText,
      isFalse,
    );
    await tester.tap(find.byTooltip('Sembunyikan kata sandi'));
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(2), 'pendek7');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Kata sandi minimal 8 karakter.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(2), 'pelangit');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    final crypto = await CryptoService.create();
    expect(
      await crypto.decryptText(preferences.getString('fullname')),
      'Nama Tes',
    );
    expect(
      await crypto.decryptText(preferences.getString('username')),
      'akun_tes',
    );
    expect(
      await crypto.decryptText(preferences.getString('password')),
      'pelangit',
    );
    expect(preferences.getString('fullname'), isNot('Nama Tes'));
    expect(preferences.getString('username'), isNot('akun_tes'));
    expect(preferences.getString('password'), isNot('SandiTes1!'));
    expect(find.widgetWithText(ElevatedButton, 'Sign In'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'akun_tes');
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isTrue,
    );
    await tester.tap(find.byTooltip('Tampilkan kata sandi'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isFalse,
    );
    await tester.tap(find.byTooltip('Sembunyikan kata sandi'));
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(1), 'pelangit');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(preferences.getBool('isSignedIn'), isTrue);
    expect(find.text('Sign Out'), findsOneWidget);

    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    expect(preferences.getBool('isSignedIn'), isFalse);
    expect(preferences.getString('fullname'), '');
    expect(preferences.getString('username'), '');
    expect(preferences.getString('password'), '');
  });

  testWidgets('Favorit meminta sign in lalu menyimpan pilihan pengguna masuk', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.drag(find.byType(GridView), const Offset(0, -200));
    await tester.pumpAndSettle();
    final favoriteButton = find.byIcon(Icons.favorite_border).first;
    await tester.ensureVisible(favoriteButton);
    await tester.tap(favoriteButton);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ElevatedButton, 'Sign In'), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('favorite_Candi Borobudur'), isNull);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await preferences.setBool('isSignedIn', true);
    await tester.ensureVisible(favoriteButton);
    await tester.tap(favoriteButton);
    await tester.pumpAndSettle();

    expect(preferences.getBool('favorite_Candi Borobudur'), isTrue);
  });
}
