import 'package:material_ui/material_ui.dart';
import 'package:link4launches/core/localization/string_resources.dart';
import 'package:link4launches/core/presentation/widgets/app_dialog.dart';
import 'package:link4launches/features/update/presentation/bloc/update_bloc.dart';

class UpdateErrorDialog extends StatelessWidget {
  final UpdateState state;
  final VoidCallback onRetry;
  final VoidCallback onBrowser;
  final VoidCallback onCancel;

  const UpdateErrorDialog({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onBrowser,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: AppDialog(
          image: Image.asset(
            'assets/dialog/error.png',
            scale: 9,
            color: Colors.red,
          ),
          title: tr(_titleKey),
          child: Text(state.errorMessage ?? tr('update_unknown_error')),
          actions: [
            TextButton(
              onPressed: onCancel,
              child: Text(tr('update_cancel')),
            ),
            TextButton(
              onPressed: onBrowser,
              child: Text(tr('update_download_from_browser')),
            ),
            ElevatedButton(
              onPressed: onRetry,
              child: Text(tr('update_retry')),
            ),
          ],
        ),
      );

  String get _titleKey {
    switch (state.failureStage) {
      case UpdateFailureStage.install:
        return 'update_install_failed_title';
      case UpdateFailureStage.check:
        return 'update_check_failed_title';
      case UpdateFailureStage.download:
      case null:
        return 'update_download_failed_title';
    }
  }
}
