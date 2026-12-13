import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// Shared dialog shell with an animated header image, a title, content and a
/// row of action buttons.
class AppDialog extends StatelessWidget {
  final Image image;
  final String title;
  final Widget child;
  final List<Widget> actions;

  const AppDialog({
    super.key,
    required this.image,
    required this.title,
    required this.child,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 81, 92, 110),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  image
                      .animate()
                      .rotate(
                        delay: const Duration(milliseconds: 200),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.linearToEaseOut,
                      )
                      .rotate(
                        delay: const Duration(milliseconds: 800),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.linearToEaseOut,
                        begin: 1,
                        end: 0,
                      ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
              child: Column(
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  child,
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: actions,
              ),
            ),
          ],
        ),
      );
}
