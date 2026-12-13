import 'package:material_ui/material_ui.dart';
import 'package:link4launches/core/localization/string_resources.dart';
import 'package:link4launches/core/presentation/widgets/app_dialog.dart';
import 'package:link4launches/features/update/domain/entities/update_info.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateAvailableDialog extends StatelessWidget {
  final UpdateInfo info;
  final VoidCallback onDownload;
  final VoidCallback onLater;

  const UpdateAvailableDialog({
    super.key,
    required this.info,
    required this.onDownload,
    required this.onLater,
  });

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: AppDialog(
          image: Image.asset(
            info.isPrerelease
                ? 'assets/dialog/alert.png'
                : 'assets/dialog/upgrade.png',
            scale: 9,
            color: info.isPrerelease
                ? Colors.yellow
                : const Color.fromARGB(255, 1, 202, 98),
          ),
          title: tr(
              info.isPrerelease ? 'update_prerelease_title' : 'update_title'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                trf('update_message', {'version': info.version}),
                style: const TextStyle(fontSize: 16.5),
              ),
              if (info.isPrerelease) ...[
                const SizedBox(height: 10),
                Text(
                  tr('update_prerelease_warning'),
                  style: const TextStyle(color: Colors.yellow),
                ),
              ],
              if (info.changes.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Divider(thickness: 2),
                const SizedBox(height: 6),
                Text(
                  tr('update_changes_title'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: SingleChildScrollView(
                    child: Text(
                      info.changes.trim(),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => launchUrl(Uri.parse(info.releasePageUrl)),
                  child: Text(
                    '${tr('update_more_info')} ${tr('update_release_link')}',
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: onLater,
              child: Text(tr('update_later')),
            ),
            ElevatedButton(
              onPressed: onDownload,
              child: Text(tr('update_download')),
            ),
          ],
        ),
      );
}
