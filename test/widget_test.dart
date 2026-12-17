import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mypetcare/main.dart';
import 'package:mypetcare/screens/calendar_screen.dart';
import 'package:mypetcare/screens/main_shell.dart';
import 'package:mypetcare/screens/reminders_screen.dart';
import 'package:mypetcare/state/pet_store.dart';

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

  testWidgets('Pengingat baru langsung muncul setelah disimpan',
      (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final store = PetStore();
    await tester.pumpWidget(
      MyPetCareApp(
        home: ListenableBuilder(
          listenable: store,
          builder: (context, _) => RemindersScreen(store: store),
        ),
      ),
    );

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Pengingat Uji');
    await tester.enterText(find.byType(TextField).at(1), 'Catatan uji');
    await tester.tap(find.text('Simpan Pengingat'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Simpan Pengingat'), findsNothing);
    expect(find.text('Pengingat Uji'), findsOneWidget);
    expect(find.text('1/4 Selesai'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Agenda baru langsung muncul setelah disimpan',
      (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final store = PetStore();
    await tester.pumpWidget(
      MyPetCareApp(
        home: ListenableBuilder(
          listenable: store,
          builder: (context, _) => CalendarScreen(store: store),
        ),
      ),
    );

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Agenda Uji');
    await tester.tap(find.text('Simpan Agenda'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.drag(find.byType(ListView).first, const Offset(0, -650));
    await tester.pumpAndSettle();

    expect(find.text('Simpan Agenda'), findsNothing);
    expect(find.text('Agenda Uji'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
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
