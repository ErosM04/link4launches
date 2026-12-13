import 'package:flutter_test/flutter_test.dart';
import 'package:link4launches/features/update/domain/entities/app_version.dart';

void main() {
  test('parses common version formats', () {
    expect(AppVersion.parse('1.2.3'), const AppVersion(1, 2, 3));
    expect(AppVersion.parse('v1.2.3'), const AppVersion(1, 2, 3));
    expect(AppVersion.parse('1.2'), const AppVersion(1, 2, 0));
    expect(AppVersion.parse('1'), const AppVersion(1, 0, 0));
    expect(AppVersion.parse('1.2.3-beta'), const AppVersion(1, 2, 3));
  });

  test('compares major, then minor, then patch', () {
    expect(const AppVersion(2, 0, 0) > const AppVersion(1, 9, 9), isTrue);
    expect(const AppVersion(1, 2, 0) > const AppVersion(1, 1, 9), isTrue);
    expect(const AppVersion(1, 1, 2) > const AppVersion(1, 1, 1), isTrue);
    expect(const AppVersion(1, 1, 1) == const AppVersion(1, 1, 1), isTrue);
    expect(const AppVersion(1, 1, 1) < const AppVersion(1, 1, 2), isTrue);
  });

  test('supports all ordered comparisons', () {
    const older = AppVersion(1, 0, 0);
    const newer = AppVersion(1, 0, 1);
    expect(older < newer, isTrue);
    expect(newer > older, isTrue);
    expect(older <= older, isTrue);
    expect(older >= older, isTrue);
    expect(newer <= older, isFalse);
    expect(older >= newer, isFalse);
  });
}
