import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/core/progress_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.rai515515.pzzle/preferences');
  final values = <String, String>{};

  setUp(() {
    values.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'getString':
              return values[call.arguments['key'] as String];
            case 'setString':
              values[call.arguments['key'] as String] =
                  call.arguments['value'] as String;
              return null;
            case 'remove':
              values.remove(call.arguments['key'] as String);
              return null;
            default:
              throw MissingPluginException();
          }
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('best score persists and reset clears solved levels', () async {
    final store = ProgressStore();
    await store.record('tide', 1, 8);
    await store.record('tide', 1, 5);
    await store.record('tide', 1, 7);
    expect(await store.solved('tide'), {1: 5});
    await store.reset();
    expect(await store.solved('tide'), isEmpty);
  });

  test('settings persist independently from progress', () async {
    final store = ProgressStore();
    await store.setSetting('sound', false);
    expect(await store.setting('sound'), isFalse);
    await store.reset();
    expect(await store.setting('sound'), isFalse);
  });
}
