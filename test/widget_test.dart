import 'package:flutter_test/flutter_test.dart';
import 'package:jentikcare_local/main.dart';
import 'package:jentikcare_local/services/local_storage_service.dart';

void main() {
  setUp(() async {
    await LocalStorageService.initForTest();
  });

  testWidgets('App menampilkan halaman login', (WidgetTester tester) async {
    await tester.pumpWidget(const JentikApp(gelapAwal: false));
    await tester.pumpAndSettle();

    expect(find.text('JentikCare Local'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Daftar akun'), findsNothing);
  });
}
