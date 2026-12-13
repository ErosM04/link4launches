import 'package:flutter_test/flutter_test.dart';
import 'package:link4launches/core/localization/string_resources.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads strings from the XML asset', () async {
    final resources = await StringResources.load();

    expect(resources.get('app_name'), 'Link4Launches');
    expect(resources.get('missing_key'), 'missing_key');
  });

  test('replaces placeholders', () async {
    final resources = await StringResources.load();

    expect(
      resources.format('update_message', {'version': '2.0.0'}),
      'Download version 2.0.0?',
    );
  });
}
