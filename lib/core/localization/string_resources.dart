import 'package:flutter/services.dart';
import 'package:xml/xml.dart';

import '../di/service_locator.dart';

/// Text resources loaded from `assets/strings/strings.xml`.
class StringResources {
  static const String assetPath = 'assets/strings/strings.xml';

  final Map<String, String> _values;

  const StringResources(this._values);

  String get(String key) => _values[key] ?? key;

  /// Replaces `{placeholder}` tokens in the string identified by [key].
  String format(String key, Map<String, Object> args) {
    var value = get(key);
    for (final entry in args.entries) {
      value = value.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return value;
  }

  static Future<StringResources> load({AssetBundle? bundle}) async {
    final source = await (bundle ?? rootBundle).loadString(assetPath);
    final document = XmlDocument.parse(source);
    final values = <String, String>{
      for (final element in document.findAllElements('string'))
        if (element.getAttribute('name') != null)
          element.getAttribute('name')!: element.innerText.trim(),
    };
    return StringResources(values);
  }
}

/// Shorthand for the registered text resources.
StringResources get strings => serviceLocator<StringResources>();

String tr(String key) => strings.get(key);

String trf(String key, Map<String, Object> args) => strings.format(key, args);
