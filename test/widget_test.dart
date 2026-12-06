import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jentikcare_local/main.dart';
import 'package:jentikcare_local/services/api_client.dart';

void main() {
  setUp(() {
    ApiClient.client = MockClient((request) async {
      if (request.url.path == '/api/pengaturan') {
        return http.Response(
          jsonEncode({
            'id': 1,
            'namaPetugas': '',
            'wilayahTugas': '',
            'temaGelap': 0,
            'teleponPetugas': '',
            'fotoPetugas': null,
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response(
        '[]',
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
  });

  testWidgets('App menampilkan halaman login', (WidgetTester tester) async {
    await tester.pumpWidget(const JentikApp(gelapAwal: false));
    await tester.pumpAndSettle();

    expect(find.text('JentikCare Local'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
