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
}
