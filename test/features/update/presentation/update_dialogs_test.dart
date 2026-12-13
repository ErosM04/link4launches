import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link4launches/core/localization/string_resources.dart';
import 'package:link4launches/features/update/domain/entities/update_info.dart';
import 'package:link4launches/features/update/presentation/bloc/update_bloc.dart';
import 'package:link4launches/features/update/presentation/widgets/update_available_dialog.dart';
import 'package:link4launches/features/update/presentation/widgets/update_error_dialog.dart';
import 'package:link4launches/features/update/update_constants.dart';
import 'package:link4launches/init_dependencies.dart';

const _info = UpdateInfo(
  version: '2.0.0',
  changes: 'A new feature',
  isDraft: false,
  isPrerelease: true,
  apkUrl: UpdateConstants.apkDownloadUrl,
  releasePageUrl: UpdateConstants.releasePageUrl,
);

void main() {
  setUpAll(() async {
    serviceLocator
        .registerSingleton<StringResources>(await StringResources.load());
  });

  tearDownAll(() => serviceLocator.reset());

  testWidgets('update dialog shows version and actions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: UpdateAvailableDialog(
            info: _info,
            onDownload: () {},
            onLater: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Download version 2.0.0?'), findsOneWidget);
    expect(
      find.text(
          'Pay attention as this is a prerelease version and may be unstable!'),
      findsOneWidget,
    );
    expect(find.text('Later'), findsOneWidget);
    expect(find.text('Download'), findsOneWidget);
  });

  testWidgets('error dialog shows retry, browser and cancel', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: UpdateErrorDialog(
            state: const UpdateState(
              status: UpdateStatus.failure,
              errorMessage: 'Network error',
              failureStage: UpdateFailureStage.download,
            ),
            onRetry: () {},
            onBrowser: () {},
            onCancel: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Network error'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Download from browser'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });
}
