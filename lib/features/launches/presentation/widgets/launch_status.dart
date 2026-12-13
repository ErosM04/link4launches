import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:link4launches/core/localization/string_resources.dart';
import 'package:link4launches/core/presentation/widgets/custom_snackbar.dart';

/// Creates a customizable [Widget] that represent the launch state showed in the launch page ('TBD', 'GO', 'TBC', ...).
class LaunchState extends StatelessWidget {
  /// The text that identifies the status (like 'GO').
  final String state;

  const LaunchState({super.key, required this.state});

  @override
  Widget build(BuildContext context) => buildStatusWidget(context);

  /// Overridable method that uses ``[widgetBuilder]`` to create a custom icon of the state.
  /// In this case a standard version of the state is created.
  ///
  /// #### Parameters
  /// - ``BuildContext [context]`` : the app context for [widgetBuilder] to call the [CustomSnackBar].
  ///
  /// #### Returns:
  /// - ``Widget`` : the status widget created by [widgetBuilder].
  Widget buildStatusWidget(BuildContext context) => widgetBuilder(
        context,
        state.toUpperCase(),
        getStatusTextWidth(state) + log(pow(getStatusTextWidth(state), 7)),
      );

  /// Creates a customizable [Widget] that represent the launch state.
  ///
  /// #### Parameters
  /// - ``BuildContext [context]`` : the context used to invoke the [CustomSnackBar];
  /// - ``String [state]`` : the text describing the state;
  /// - ``double [width]`` : the width of the state [Widget];
  /// - ``double [height]`` : the height of the state [Widget];
  /// - ``double [fontSize] `` : the font size of the text contained in the [Widget].
  Widget widgetBuilder(BuildContext context, String state, double width,
          {double height = 40, double fontSize = 25}) =>
      GestureDetector(
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            CustomSnackBar(message: _getStatusDescription(state)).build()),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              fit: StackFit.loose,
              alignment: AlignmentDirectional.center,
              children: [
                Container(
                    width: width,
                    height: height,
                    decoration: BoxDecoration(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(25.0)),
                        color: _getStatusColor(state))),
                Text(
                  state,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  /// Uses ``[text]`` to create a ``[Text]`` with a fontsize based on ``[fontSize]``, then calculate the width in pixels
  /// and returns that value.
  ///
  /// This is then used to set the width of the status widget.
  ///
  /// #### Parameters
  /// - ``String [text]`` : the status name. E.g. 'TBD', 'GO', 'SUCCESS'.
  /// - ``double [fontSize]`` : the font size of the [Text] widget to calculate.
  ///
  /// #### Returns
  /// ``double`` : the width of the [Text] containg ``[text]``.
  double getStatusTextWidth(String text, {double fontSize = 25}) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold)),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: 0, maxWidth: double.infinity);

    return textPainter.width;
  }

  /// Depending on the state text returns its description.
  ///
  /// #### Parameters
  /// - ``String [state]`` : the text of the status.
  ///
  /// #### Returns
  /// - ``String`` : the description of the state.
  String _getStatusDescription(String state) {
    if (state == 'GO') {
      return tr('status_go_description');
    } else if (state == 'TBC') {
      return tr('status_tbc_description');
    } else if (state == 'TBD') {
      return tr('status_tbd_description');
    } else if (state == 'SUCC' || state == 'SUCCESS') {
      return tr('status_success_description');
    } else if (state == 'FAIL' || state == 'FAILED' || state == 'FAILURE') {
      return tr('status_failure_description');
    } else if (state == 'PTFL' || state == 'PARTIAL FAILURE') {
      return tr('status_partial_failure_description');
    } else if (state == 'FLIG' || state == 'IN FLIGHT') {
      return tr('status_in_flight_description');
    } else if (state == 'HOLD' || state == 'ON HOLD') {
      return tr('status_on_hold_description');
    } else {
      return tr('status_undefined');
    }
  }

  /// Depending on the state text returns its color.
  ///
  /// #### Parameters
  /// - ``String [state]`` : the text of the status.
  ///
  /// #### Returns
  /// - ``String`` : the specific color of the state. If there are no matches blue is returned.
  Color? _getStatusColor(String state) {
    if (state == 'GO') {
      return Colors.green[900];
    } else if (state == 'TBC') {
      return Colors.orange[900];
    } else if (state == 'TBD' ||
        state == 'FAIL' ||
        state == 'FAILED' ||
        state == 'FAILURE' ||
        state == 'PTFL' ||
        state == 'PARTIAL FAILURE') {
      return Colors.red[800];
    } else if (state == 'SUCC' || state == 'SUCCESS') {
      return Colors.green[600];
    } else if (state == 'FLIG' || state == 'IN FLIGHT') {
      return Colors.deepPurple[600];
    } else if (state == 'HOLD' || state == 'ON HOLD') {
      return Colors.purpleAccent[400];
    } else {
      return Colors.blue;
    }
  }
}
