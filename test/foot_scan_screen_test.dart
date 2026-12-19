import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naap/constants/app_strings.dart';
import 'package:naap/screens/foot_scan_screen.dart';

const _picker = MethodChannel('plugins.flutter.io/image_picker');

void main() {
  void mockPicker(Future<Object?> Function(MethodCall) handler) {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_picker, handler);
    addTearDown(() => messenger.setMockMethodCallHandler(_picker, null));
  }

  testWidgets('refusing the camera shows a message with a link to Settings', (tester) async {
    mockPicker((_) async => throw PlatformException(code: 'camera_access_denied'));
    await tester.pumpWidget(const MaterialApp(home: FootScanScreen()));
    await tester.ensureVisible(find.text(AppStrings.takePhoto));
    await tester.tap(find.text(AppStrings.takePhoto));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.cameraOffTitle), findsOneWidget);
    expect(find.text(AppStrings.openSettings), findsOneWidget);
  });

  testWidgets('saying a corner is missing asks for a retake', (tester) async {
    final photo = File('android/app/src/main/res/mipmap-xhdpi/ic_launcher.png').absolute.path;
    mockPicker((_) async => photo);
    await tester.pumpWidget(const MaterialApp(home: FootScanScreen()));
    await tester.ensureVisible(find.text(AppStrings.takePhoto));
    // Reading and decoding the photo is real work, so it needs real time.
    await tester.runAsync(() async {
      await tester.tap(find.text(AppStrings.takePhoto));
      for (var i = 0; i < 50 && find.text(AppStrings.cornersNotVisible).evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await tester.pump();
      }
    });

    await tester.tap(find.text(AppStrings.cornersNotVisible));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.paperNotInPhoto), findsOneWidget);
    expect(find.text(AppStrings.footHowTitle), findsOneWidget);
  });
}
