import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:signup_validation/main.dart';
import 'package:signup_validation/validation.dart';

// Supply a real font for optional PNGs. Flutter's default test font draws boxes.
Future<void> loadCaptureFonts() async {
  final regular = Platform.environment['DEMO_FONT'];
  if (regular == null) return;
  final family = FontLoader('Roboto');
  for (final path in [regular, Platform.environment['DEMO_BOLD']]) {
    if (path != null) {
      family.addFont(File(path).readAsBytes().then((b) => ByteData.sublistView(b)));
    }
  }
  await family.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
  if (Platform.environment['DEMO_FONT'] == null) return;
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final output = File('build/screenshots/$name.png');
    await output.parent.create(recursive: true);
    await output.writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadCaptureFonts);

  test('required fields reject blank input', () {
    expect(validateName('  '), isNotNull);
    expect(validateEmail(''), isNotNull);
    expect(validatePassword('        '), isNotNull);
    expect(validateConfirmation('', ''), isNotNull);
  });

  test('length limits and exact password match', () {
    expect(validateName(' Al '), isNotNull);
    expect(validateName('Ali'), isNull);
    expect(validatePassword('1234567'), isNotNull);
    expect(validatePassword('12345678'), isNull);
    expect(validateConfirmation('Sample12 ', 'Sample12'), isNotNull);
    expect(validateConfirmation('Sample12', 'Sample12'), isNull);
  });

  test('email syntax and normalized duplicate lookup', () {
    for (final item in ['bad', 'a@@b.io', 'a@b', 'a..b@work.io',
      'a@.co', 'a@-site.com', 'a b@example.com']) {
      expect(validateEmail(item), isNotNull, reason: item);
    }
    expect(validateEmail('ali+demo@work.example.org'), isNull);
    expect(validateEmail(' TEST@Gmail.com '), 'User already exists');
    expect(isEmailAlreadyRegistered('new@example.org'), isFalse);
  });

  testWidgets('empty submission shows errors on a small screen', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SignUpApp());
    final join = find.text('Agree & Join');
    await tester.ensureVisible(join);
    await tester.pumpAndSettle();
    await tester.tap(join);
    await tester.pumpAndSettle();
    for (final message in ['Enter your full name', 'Enter your email address',
      'Enter a password', 'Confirm your password']) {
      expect(find.text(message), findsOneWidget);
    }
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('reject invalid data and duplicate, accept new email, then reset',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 860);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: const SignUpApp()));
    await tester.pumpAndSettle();
    await capture(tester, key, 'form');

    final fields = find.byType(TextFormField);
    Future<void> fill(List<String> values) async {
      for (var i = 0; i < values.length; i++) {
        await tester.enterText(fields.at(i), values[i]);
      }
      await tester.pumpAndSettle();
      final button = find.text('Agree & Join');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await fill(['Al', 'ali@', 'short', 'other']);
    for (final message in ['Use at least 3 characters', 'Enter a valid email address',
      'Use at least 8 characters', 'Passwords do not match']) {
      expect(find.text(message), findsOneWidget);
    }
    expect(find.byType(AlertDialog), findsNothing);
    await capture(tester, key, 'errors');

    await fill(['Ali Khan', 'test@gmail.com', 'Practice42', 'Practice42']);
    expect(find.text('User already exists'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await capture(tester, key, 'duplicate');

    await tester.enterText(fields.at(1), 'ali.khan@example.org');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agree & Join'));
    await tester.pumpAndSettle();
    expect(find.text('User already exists'), findsNothing);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Your account has been created successfully.'), findsOneWidget);
    await capture(tester, key, 'success');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    for (final input in tester.widgetList<EditableText>(find.byType(EditableText))) {
      expect(input.controller.text, isEmpty);
    }
  });
}
