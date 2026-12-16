import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mypetcare/main.dart';
import 'package:mypetcare/screens/main_shell.dart';

void main() {
  testWidgets('MyPetCare menampilkan beranda dan navigasi pengingat',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyPetCareApp(home: MainShell()));

    // Pastikan halaman beranda tampil
    expect(find.text('Mochi Hari Ini'), findsOneWidget);
    expect(find.text('Kesehatan & Berat Badan'), findsOneWidget);

    // Uji pindah ke tab Pengingat
    await tester.tap(find.text('Pengingat'));
    await tester.pumpAndSettle();

    expect(find.text('Pengingat Perawatan'), findsOneWidget);
  });

  testWidgets('Ikon profil di beranda membuka halaman profil dan logout',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyPetCareApp(
      home: MainShell(
        parentName: 'Budi',
        parentEmail: 'budi@mypetcare.id',
      ),
    ));

    expect(find.text('Halo, Budi!'), findsOneWidget);
    expect(find.byIcon(Icons.wb_sunny_rounded), findsOneWidget);

    // Ketuk ikon profil di header beranda
    await tester.tap(find.byIcon(Icons.person_rounded));
    await tester.pumpAndSettle();

    // Pastikan halaman profil menampilkan nama, email, jumlah hewan, dan tombol logout
    expect(find.text('Profil Saya'), findsOneWidget);
    expect(find.text('Budi'), findsNWidgets(2));
    expect(find.text('budi@mypetcare.id'), findsNWidgets(2));
    expect(find.text('Jumlah Hewan'), findsOneWidget);
    expect(find.text('2 Hewan (Mochi, Neko)'), findsOneWidget);
    expect(find.text('Tentang MyPetCare'), findsNothing);
    expect(find.text('Keluar (Logout)'), findsOneWidget);

    // Uji dialog konfirmasi logout
    await tester.tap(find.text('Keluar (Logout)'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari Akun?'), findsOneWidget);

    await tester.tap(find.text('Ya, Logout'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang!'), findsOneWidget);
    expect(find.byIcon(Icons.waving_hand_rounded), findsOneWidget);
  });
}
