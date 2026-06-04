import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:frontend/core/app/stytch_app.dart';

void main() {
  testWidgets('renders STYTCH wordmark on boot', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: StytchApp()));
    await tester.pump();

    expect(find.text('STYTCH'), findsWidgets);
  });
}
