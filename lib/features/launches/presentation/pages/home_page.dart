import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:link4launches/core/localization/string_resources.dart';
import 'package:link4launches/core/presentation/date_formatters.dart';
import 'package:link4launches/core/presentation/widgets/custom_snackbar.dart';
import 'package:link4launches/core/presentation/widgets/l4l_app_bar.dart';
import 'package:link4launches/features/launches/domain/entities/launch.dart';
import 'package:link4launches/features/launches/presentation/bloc/launches_bloc.dart';
import 'package:link4launches/features/launches/presentation/pages/launch_info_page.dart';
import 'package:link4launches/features/launches/presentation/widgets/launch_tile.dart';
import 'package:link4launches/features/launches/presentation/widgets/small_launch_status.dart';
import 'package:link4launches/features/news/presentation/pages/space_news_page.dart';
import 'package:link4launches/features/update/domain/entities/update_info.dart';
import 'package:link4launches/features/update/presentation/bloc/update_bloc.dart';
import 'package:link4launches/features/update/presentation/widgets/download_progress_dialog.dart';
import 'package:link4launches/features/update/presentation/widgets/update_available_dialog.dart';
import 'package:link4launches/features/update/presentation/widgets/update_error_dialog.dart';
import 'package:link4launches/features/update/update_constants.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:url_launcher/url_launcher.dart';

/// Home page: list of upcoming launches, refresh, TBD filter and news link.
class HomePage extends StatefulWidget {
  /// Amount of launches requested to the API.
  final int launchAmount;

  const HomePage({super.key, this.launchAmount = 50});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _updateDialogOpen = false;

  @override
  void initState() {
    super.initState();

    // Orientation lock in portrait (vertical) mode.
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Runs after initState and after the first frame, when Navigator and
    // ScaffoldMessenger are ready.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<UpdateBloc>().add(const UpdateCheckRequested());
    });
  }

  void _goToLaunchInfo(Launch launch) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => LaunchInfoPage(launch: launch),
        ),
      );

  void _goToNews() => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const SpaceNewsPage(appBar: L4LAppBar()),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LaunchesBloc>();

    return BlocListener<UpdateBloc, UpdateState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.failureStage != current.failureStage,
      listener: _handleUpdateState,
      child: BlocConsumer<LaunchesBloc, LaunchesState>(
        listenWhen: (previous, current) => current.messages.isNotEmpty,
        listener: (context, state) {
          for (final message in state.messages) {
            ScaffoldMessenger.of(context).showSnackBar(
              CustomSnackBar(message: message).build(),
            );
          }
        },
        builder: (context, state) => Scaffold(
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              L4LAppBar(actions: [
                IconButton(
                  onPressed: () => bloc.add(const LaunchesTbdToggled()),
                  icon: Text(
                    tr('tbd_filter'),
                    style: TextStyle(
                      color: state.showTbd ? Colors.white : Colors.grey,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _goToNews,
                  icon: const FaIcon(FontAwesomeIcons.newspaper),
                ),
              ]),
            ],
            body: _buildBody(state),
          ),
        ),
      ),
    );
  }

  void _handleUpdateState(BuildContext context, UpdateState state) {
    if (state.status == UpdateStatus.available) {
      if (!_updateDialogOpen && state.info != null) {
        _showUpdateAvailable(state.info!);
      }
    } else if (state.status == UpdateStatus.downloading ||
        state.status == UpdateStatus.installing) {
      if (!_updateDialogOpen) _showProgressDialog();
    } else if (state.status == UpdateStatus.failure) {
      if (state.failureStage == UpdateFailureStage.check) {
        _closeUpdateDialog();
        ScaffoldMessenger.of(context).showSnackBar(
          CustomSnackBar(
            message: state.errorMessage ?? tr('update_check_failed'),
          ).build(),
        );
      } else {
        _closeUpdateDialog();
        _showUpdateError(state);
      }
    } else if (state.status == UpdateStatus.idle) {
      _closeUpdateDialog();
    }
  }

  void _showUpdateAvailable(UpdateInfo info) {
    _updateDialogOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => UpdateAvailableDialog(
        info: info,
        onLater: () {
          Navigator.of(dialogContext).pop();
          _updateDialogOpen = false;
          context.read<UpdateBloc>().add(const UpdateDeferred());
        },
        onDownload: () {
          Navigator.of(dialogContext).pop();
          _updateDialogOpen = false;
          context.read<UpdateBloc>().add(const UpdateDownloadRequested());
        },
      ),
    );
  }

  void _showProgressDialog() {
    _updateDialogOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider.value(
        value: context.read<UpdateBloc>(),
        child: const DownloadProgressDialog(),
      ),
    );
  }

  void _showUpdateError(UpdateState state) {
    _updateDialogOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => UpdateErrorDialog(
        state: state,
        onCancel: () {
          Navigator.of(dialogContext).pop();
          _updateDialogOpen = false;
          context.read<UpdateBloc>().add(const UpdateCancelRequested());
        },
        onBrowser: () {
          Navigator.of(dialogContext).pop();
          _updateDialogOpen = false;
          launchUrl(Uri.parse(UpdateConstants.apkDownloadUrl));
          context.read<UpdateBloc>().add(const UpdateCancelRequested());
        },
        onRetry: () {
          Navigator.of(dialogContext).pop();
          _updateDialogOpen = false;
          context.read<UpdateBloc>().add(const UpdateRetryRequested());
        },
      ),
    );
  }

  void _closeUpdateDialog() {
    if (!_updateDialogOpen || !mounted) return;
    _updateDialogOpen = false;
    Navigator.of(context, rootNavigator: true).pop();
  }

  Widget _buildBody(LaunchesState state) {
    if (state.isEmpty) {
      if (state.status == LaunchesStatus.failure) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr('unavailable_launches')),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context
                    .read<LaunchesBloc>()
                    .add(LaunchesLoadRequested(limit: widget.launchAmount)),
                child: Text(tr('retry')),
              ),
            ],
          ),
        );
      }
      return Center(
        child: LoadingAnimationWidget.dotsTriangle(
          color: Colors.white,
          size: 50,
        ),
      );
    }

    final launches = state.visibleLaunches;
    return RefreshIndicator(
      onRefresh: () async => context
          .read<LaunchesBloc>()
          .add(LaunchesRefreshRequested(limit: widget.launchAmount)),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: launches.length,
        itemBuilder: (context, index) {
          final launch = launches[index];
          return LaunchTile(
            onPressed: () => _goToLaunchInfo(launch),
            title: launch.name,
            date: formatDate(launch.net),
            status: SmallLaunchStatus(state: launch.status),
          );
        },
      ),
    );
  }
}
