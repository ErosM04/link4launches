import 'package:flutter/material.dart';
import 'package:link4launches/app.dart';
import 'package:link4launches/init_dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const Link4Launches());
}
