import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:novalyo360v2/main.dart';
import 'package:novalyo360v2/services/auth_service.dart';

void main() {
  testWidgets('Login screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthService(isLoading: false),
        child: const MyApp(),
      ),
    );

    // Verify that the login screen text is present.
    expect(find.text('Novalyo360'), findsOneWidget);
    expect(find.text('Client Portal'), findsOneWidget);
    
    // Verify that the login button is present.
    expect(find.text('Login'), findsOneWidget);
  });
}
