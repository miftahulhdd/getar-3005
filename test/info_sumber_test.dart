import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getar_3005/widgets/info_sumber.dart';

void main() {
  testWidgets('InfoSumber menampilkan hak cipta dan sumber BMKG', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: InfoSumber())),
    );

    expect(find.text('Copyright © 2026 miftahulhdd'), findsOneWidget);
    expect(
      find.text(
        'Sumber Data: BMKG (Badan Meteorologi, Klimatologi, dan Geofisika)',
      ),
      findsOneWidget,
    );
  });
}
