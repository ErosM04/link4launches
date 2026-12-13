import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link4launches/core/presentation/theme.dart';
import 'package:link4launches/features/launches/domain/repositories/launch_repository.dart';
import 'package:link4launches/features/launches/domain/usecases/get_launches.dart';
import 'package:link4launches/features/launches/presentation/bloc/launches_bloc.dart';
import 'package:link4launches/features/launches/presentation/pages/home_page.dart';

/// Composition root for the app.
class Link4Launches extends StatelessWidget {
  final LaunchRepository launchRepository;

  const Link4Launches({super.key, required this.launchRepository});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => LaunchesBloc(GetLaunches(launchRepository))
          ..add(const LaunchesLoadRequested(limit: 50)),
        child: MaterialApp(
          title: 'Link4Launches',
          theme: l4lLightTheme,
          darkTheme: l4lDarkTheme,
          home: const HomePage(),
          debugShowCheckedModeBanner: false,
        ),
      );
}
