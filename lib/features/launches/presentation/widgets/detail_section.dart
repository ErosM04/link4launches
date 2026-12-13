import 'package:material_ui/material_ui.dart';
import 'package:link4launches/core/localization/string_resources.dart';
import 'package:link4launches/core/presentation/widgets/custom_snackbar.dart';

/// Creates a small section containg details about a rocket condifuration.
/// Uses 2 by 2 cofiguration like this:
/// ```
/// ----------------------------------------
/// detail1 : value          detail2 : value
/// detail3 : value          detail4 : value
/// detail5 : value          detail6 : value
/// ...
/// ----------------------------------------
/// ```
class DetailSection extends StatelessWidget {
  /// The list of detail's values.
  final List<int> valuesList;

  const DetailSection({super.key, required this.valuesList});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const Divider(thickness: 2),
          Column(children: _buildColumnChildren(context)),
          const Divider(thickness: 2),
        ],
      );

  /// Creates the column with all the children
  ///
  /// #### Parameters
  /// - ``BuildContext [context]`` : the app context for ``[_buildRow]``.
  List<Widget> _buildColumnChildren(BuildContext context) {
    List<Widget> list = [];

    for (int i = 0; i < valuesList.length; i += 2) {
      list.add(_buildRow(i, context));
    }

    return list;
  }

  /// Creates the row containg one detail at the start and one at the end.
  ///
  /// #### Parameters
  /// - ``int [index]`` : the position in the list of the first detail.
  /// - ``BuildContext [context]`` : the app context for ``[_buildDetail]``.
  Widget _buildRow(int index, BuildContext context) => Row(children: [
        _buildDetail(index, TextAlign.left, context),
        _buildDetail(index + 1, TextAlign.right, context)
      ]);

  /// Creates the single detail text with the name (using ``[_getName]``), the value (using ``[valuesList]`` and ``[index]``)
  /// and the unit (using ``[_getUnit]``). Every detail is a clickable text that displayed a [CustomSnackBar] containg the
  /// description of that value (using ``[_getDescription]``).
  ///
  /// #### Parameters
  /// - ``int [index]`` : the position in the of the detail.
  /// - ``TextAlign [alignment]`` : the alignment of the text
  /// - ``BuildContext [context]`` : the app context to invoke the ``[CustomSnackBar]``.
  Widget _buildDetail(int index, TextAlign alignment, BuildContext context) {
    String title = _getName(index);
    String value = _formatNumber(valuesList[index]);
    String unit = _getUnit(index);

    return Expanded(
        child: Padding(
      padding: const EdgeInsets.all(4.0),
      child: GestureDetector(
        onTap: (() => ScaffoldMessenger.of(context).showSnackBar(
            CustomSnackBar(message: _getDescription(index), durationInSec: 4)
                .build())),
        child: Text(
          trf('detail_format', {'title': title, 'value': value, 'unit': unit}),
          textAlign: alignment,
          style: const TextStyle(fontSize: 13.5),
        ),
      ),
    ));
  }

  /// Takes a position in ``[valuesList]`` and returns the corresponding name of the detail.
  String _getName(int pos) {
    switch (pos) {
      case 0:
        return tr('detail_height');
      case 1:
        return tr('detail_max_stages');
      case 2:
        return tr('detail_liftoff_thrust');
      case 3:
        return tr('detail_liftoff_mass');
      case 4:
        return tr('detail_mass_leo');
      case 5:
        return tr('detail_mass_gto');
      case 6:
        return tr('detail_successful_launches');
      case 7:
        return tr('detail_failed_launches');
      default:
        return tr('detail_undefined');
    }
  }

  /// Takes a number and if it's equal to ``-1`` returns a ``'---'`` otherwise returns the number as a [String].
  String _formatNumber(int value) =>
      (value == -1) ? tr('detail_not_available') : value.toString();

  /// Returns the unit for the detail at [pos].
  String _getUnit(int pos) {
    switch (pos) {
      case 0:
        return tr('unit_meter');
      case 2:
        return tr('unit_kilonewton');
      case 3:
        return tr('unit_tonne');
      case 4:
      case 5:
        return tr('unit_kilogram');
      default:
        return '';
    }
  }

  /// Returns the description for the detail at [pos].
  String _getDescription(int pos) {
    switch (pos) {
      case 0:
        return tr('detail_height_description');
      case 1:
        return tr('detail_max_stages_description');
      case 2:
        return tr('detail_liftoff_thrust_description');
      case 3:
        return tr('detail_liftoff_mass_description');
      case 4:
        return tr('detail_mass_leo_description');
      case 5:
        return tr('detail_mass_gto_description');
      case 6:
        return tr('detail_successful_launches_description');
      case 7:
        return tr('detail_failed_launches_description');
      default:
        return tr('detail_undefined_description');
    }
  }
}
