import 'package:material_ui/material_ui.dart';
import 'package:link4launches/core/localization/string_resources.dart';
import 'package:link4launches/features/launches/presentation/widgets/launch_status.dart';
import 'package:link4launches/core/presentation/widgets/interactive_image.dart';
import 'package:link4launches/features/launches/presentation/widgets/data_box.dart';
import 'package:url_launcher/url_launcher.dart' as launcher;

/// Box Widget that creates an usable version of [DataBox] for the launch data.
class LaunchDataBox extends DataBox {
  /// The object used to create the status [Widget].
  final LaunchState? status;

  /// the Google Maps link to the location of the pad. Where the launch will be performed.
  final String? padMapLink;

  const LaunchDataBox({
    super.key,
    required super.imageLink,
    required super.title,
    required this.status,
    required super.subTitle1,
    required super.subTitle2,
    required super.text,
    required this.padMapLink,
  });

  @override
  List<Widget> buildItemList() => [
        if (isSafe(imageLink)) InteractiveImage(imageLink: imageLink!),
        buildTextItem(title, fontWeight: FontWeight.bold),
        if (status != null && isSafe(status!.state))
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: status,
          ),
        if (isSafe(subTitle1)) buildTextItem(subTitle1!, fontSize: 23),
        if (isSafe(subTitle2)) buildTextItem(subTitle2!, fontSize: 23),
        if (isSafe(text)) buildTextItem(text!, fontSize: 16),
        if (isSafe(padMapLink)) _buildPadItem(padMapLink!),
      ];

  /// Creates a [TextButton] to launch Google Maps in the location of the pad.
  ///
  /// #### Parameters
  /// - ``String link`` : the google maps link to the pad location.
  Widget _buildPadItem(String link) => SizedBox(
        width: 100,
        child: TextButton(
            onPressed: () => launcher.launchUrl(Uri.parse(link)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.map_outlined),
                Padding(
                  padding: const EdgeInsets.fromLTRB(3.0, 0, 0, 0),
                  child: Text(
                    tr('pad_button'),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            )),
      );
}
