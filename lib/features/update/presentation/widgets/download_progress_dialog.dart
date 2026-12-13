import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:link4launches/core/localization/string_resources.dart';
import 'package:link4launches/features/update/presentation/bloc/update_bloc.dart';

class DownloadProgressDialog extends StatelessWidget {
  const DownloadProgressDialog({super.key});

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Dialog(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: BlocBuilder<UpdateBloc, UpdateState>(
              builder: (context, state) {
                final installing = state.status == UpdateStatus.installing;
                final progress = state.progress.clamp(0, 1).toDouble();
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      value:
                          installing ? null : (progress > 0 ? progress : null),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      installing
                          ? tr('update_installing')
                          : tr('update_downloading_title'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (!installing) ...[
                      const SizedBox(height: 10),
                      Text(
                        trf('update_downloading_message', {
                          'version': state.info?.version ?? '',
                        }),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        trf('update_progress_percent', {
                          'percent': (progress * 100).round(),
                        }),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      );
}
