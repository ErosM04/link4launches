import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link4launches/core/localization/string_resources.dart';
import 'package:link4launches/core/presentation/theme.dart';
import 'package:link4launches/features/launches/presentation/bloc/launches_bloc.dart';
import 'package:link4launches/features/launches/presentation/pages/home_page.dart';
import 'package:link4launches/features/update/presentation/bloc/update_bloc.dart';
import 'package:link4launches/init_dependencies.dart';

class Link4Launches extends StatelessWidget {
  const Link4Launches({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => serviceLocator<LaunchesBloc>()
              ..add(const LaunchesLoadRequested(limit: 50)),
          ),
          BlocProvider(create: (_) => serviceLocator<UpdateBloc>()),
        ],
        child: MaterialApp(
          title: tr('app_name'),
          theme: l4lLightTheme,
          darkTheme: l4lDarkTheme,
          home: const HomePage(),
          debugShowCheckedModeBanner: false,
        ),
      );
}
