import 'package:flutter/material.dart';
import 'package:link4launches/features/launches/presentation/widgets/small_launch_status.dart';

/// [StatelessWidget] used to create the tile of a single launch in the home page.
class LaunchTile extends StatelessWidget {
  /// The function to execute when the tile is pressed.
  final Function onPressed;

  /// The title of the tile.
  final String title;

  /// The smaller text below the title used for the date.
  final String date;

  /// The [Widget] used to create the staus icon at the right.
  final SmallLaunchStatus status;

  const LaunchTile({
    super.key,
    required this.onPressed,
    required this.title,
    required this.date,
    required this.status,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => onPressed(),
        child: Card(
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(18))),
                margin: const EdgeInsets.fromLTRB(8.0, 7.0, 8.0, 7.0),
                child: Row(
                  children: [
                    Expanded(
                        child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 14, 0, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            textAlign: TextAlign.left,
                            style: const TextStyle(fontSize: 17),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            date,
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.tertiary,
                            ),
                          ),
                        ],
                      ),
                    )),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                      child: status,
                    )
                  ],
                )),
      );
}
