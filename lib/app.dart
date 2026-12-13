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
        child: _StartupUpdateCheck(
          child: MaterialApp(
            title: tr('app_name'),
            theme: l4lLightTheme,
            darkTheme: l4lDarkTheme,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: _appSupportedLocales(),
            home: const HomePage(),
            debugShowCheckedModeBanner: false,
          ),
        ),
      );
}

/// Triggers the update check once per app process, after the first frame.
class _StartupUpdateCheck extends StatefulWidget {
  final Widget child;

  const _StartupUpdateCheck({required this.child});

  @override
  State<_StartupUpdateCheck> createState() => _StartupUpdateCheckState();
}

class _StartupUpdateCheckState extends State<_StartupUpdateCheck> {
  bool _requested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _requested) return;
      _requested = true;
      context.read<UpdateBloc>().add(const UpdateCheckRequested());
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Device locales supported by the bundled material localizations, with
/// English as a safe fallback.
List<Locale> _appSupportedLocales() {
  final candidates = <Locale>[
    ...WidgetsBinding.instance.platformDispatcher.locales,
    const Locale('en'),
  ];
  final supported = <Locale>[];
  for (final locale in candidates) {
    if (GlobalMaterialLocalizations.delegate.isSupported(locale) &&
        !supported.contains(locale)) {
      supported.add(locale);
    }
  }
  return supported.isEmpty ? const [Locale('en')] : supported;
}
