import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:link4launches/core/presentation/date_formatters.dart';
import 'package:link4launches/core/presentation/widgets/custom_snackbar.dart';
import 'package:link4launches/core/presentation/widgets/l4l_app_bar.dart';
import 'package:link4launches/features/launches/domain/entities/launch.dart';
import 'package:link4launches/features/launches/presentation/bloc/launches_bloc.dart';
import 'package:link4launches/features/launches/presentation/pages/launch_info_page.dart';
import 'package:link4launches/features/launches/presentation/widgets/launch_tile.dart';
import 'package:link4launches/features/launches/presentation/widgets/small_launch_status.dart';
import 'package:link4launches/features/update/logic/updater.dart';
import 'package:link4launches/features/news/presentation/pages/space_news_page.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

/// Home page: list of upcoming launches, refresh, TBD filter and news link.
class HomePage extends StatefulWidget {
  /// Amount of launches requested to the API.
  final int launchAmount;

  const HomePage({super.key, this.launchAmount = 50});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();

    // Orientation lock in portrait (vertical) mode.
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // The delay avoids pushing a dialog while the first frame is building.
    Future.delayed(
      const Duration(seconds: 2),
      () => Updater(context).updateToNewVersion(),
    );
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

    return BlocConsumer<LaunchesBloc, LaunchesState>(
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
                  'TBD',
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
    );
  }

  Widget _buildBody(LaunchesState state) {
    if (state.isEmpty) {
      if (state.status == LaunchesStatus.failure) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Unable to load launches'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context
                    .read<LaunchesBloc>()
                    .add(LaunchesLoadRequested(limit: widget.launchAmount)),
                child: const Text('Retry'),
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
