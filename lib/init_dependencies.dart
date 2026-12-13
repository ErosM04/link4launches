import 'package:get_it/get_it.dart';
import 'package:link4launches/core/network/http_client.dart';
import 'package:link4launches/core/storage/json_file_store.dart';
import 'package:link4launches/features/launches/data/datasources/launch_local_data_source.dart';
import 'package:link4launches/features/launches/data/datasources/launch_remote_data_source.dart';
import 'package:link4launches/features/launches/data/repositories/launch_repository_impl.dart';
import 'package:link4launches/features/launches/domain/repositories/launch_repository.dart';
import 'package:link4launches/features/launches/domain/usecases/get_launches.dart';
import 'package:link4launches/features/launches/presentation/bloc/launches_bloc.dart';

/// ``[GetIt]`` object used to locate a specific service (dependency).
///
/// To use call ``serviceLocator<ServiceName>()`` by specifying the *ServiceName*.
final serviceLocator = GetIt.instance;

const String _launchesCacheFile = 'launchesCacheFile';
const String _rocketsCacheFile = 'rocketsCacheFile';

/// Initializes the app dependencies.
///
/// Blocs are registered as lazy singletons so their state is not reset when a
/// provider asks for them again.
Future<void> initDependencies() async {
  _initCore();
  _initLaunches();
}

/// Registers cross-cutting dependencies shared by every feature.
void _initCore() {
  serviceLocator
    ..registerLazySingleton<HttpClient>(() => HttpClient())
    ..registerLazySingleton<JsonFileStore>(
      () => const JsonFileStore('ll2data.json'),
      instanceName: _launchesCacheFile,
    )
    ..registerLazySingleton<JsonFileStore>(
      () => const JsonFileStore('ll2rockets.json'),
      instanceName: _rocketsCacheFile,
    );
}

/// Registers the launches feature dependency graph:
/// - [LaunchesBloc]
///   - [GetLaunches]
///     - [LaunchRepositoryImpl]
///       - [LaunchRemoteDataSource]
///       - [LaunchLocalDataSource]
void _initLaunches() {
  serviceLocator
    ..registerLazySingleton<LaunchRemoteDataSource>(
      () => LaunchRemoteDataSource(serviceLocator()),
    )
    ..registerLazySingleton<LaunchLocalDataSource>(
      () => LaunchLocalDataSource(
        serviceLocator<JsonFileStore>(instanceName: _launchesCacheFile),
        serviceLocator<JsonFileStore>(instanceName: _rocketsCacheFile),
      ),
    )
    ..registerLazySingleton<LaunchRepository>(
      () => LaunchRepositoryImpl(serviceLocator(), serviceLocator()),
    )
    ..registerLazySingleton<GetLaunches>(
      () => GetLaunches(serviceLocator()),
    )
    ..registerLazySingleton<LaunchesBloc>(
      () => LaunchesBloc(serviceLocator()),
    );
}
