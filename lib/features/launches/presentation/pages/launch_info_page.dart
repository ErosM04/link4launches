import 'package:material_ui/material_ui.dart';
import 'package:link4launches/core/presentation/date_formatters.dart';
import 'package:link4launches/core/presentation/widgets/l4l_app_bar.dart';
import 'package:link4launches/features/launches/domain/entities/launch.dart';
import 'package:link4launches/features/launches/presentation/widgets/agency_data_box.dart';
import 'package:link4launches/features/launches/presentation/widgets/launch_data_box.dart';
import 'package:link4launches/features/launches/presentation/widgets/launch_status.dart';
import 'package:link4launches/features/launches/presentation/widgets/rocket_data_box.dart';

/// Detail page for a single launch: launch, agency and rocket containers.
class LaunchInfoPage extends StatelessWidget {
  final Launch launch;

  const LaunchInfoPage({super.key, required this.launch});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            const L4LAppBar(),
          ],
          body: ListView(
            padding: EdgeInsets.zero,
            children: _buildDataBoxList(context),
          ),
        ),
      );

  List<Widget> _buildDataBoxList(BuildContext context) {
    final rocket = launch.rocket;
    final locale = Localizations.localeOf(context).toString();

    return [
      LaunchDataBox(
        imageLink: launch.imageUrl,
        title: launch.name,
        status: LaunchState(state: launch.status),
        subTitle1: formatDate(launch.net, locale: locale),
        subTitle2: formatTime(launch.net, locale: locale),
        text: launch.missionDescription,
        padMapLink: launch.padMapUrl,
      ),
      AgencyDataBox(
        imageLink: rocket.manufacturer.logoUrl,
        title: rocket.manufacturer.name,
        subTitle1: rocket.manufacturer.type,
        countryCode: rocket.manufacturer.countryCode,
        subTitle2: rocket.manufacturer.administrator,
        text: rocket.manufacturer.description,
      ),
      RocketDataBox(
        imageLink: rocket.imageUrl == launch.imageUrl ? '' : rocket.imageUrl,
        title: rocket.name,
        subTitle1: rocket.name == rocket.fullName ? '' : rocket.fullName,
        height: rocket.height,
        maxStages: rocket.maxStages,
        liftoffThrust: rocket.liftoffThrust,
        liftoffMass: rocket.liftoffMass,
        massToLEO: rocket.leoCapacity,
        massToGTO: rocket.gtoCapacity,
        successfulLaunches: rocket.successfulLaunches,
        failedLaunches: rocket.failedLaunches,
        text: rocket.description,
      ),
    ];
  }
}
