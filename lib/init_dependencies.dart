import 'package:dio/dio.dart';
import 'package:link4launches/core/di/service_locator.dart';
import 'package:link4launches/core/localization/string_resources.dart';
import 'package:link4launches/core/network/http_client.dart';
import 'package:link4launches/core/storage/json_file_store.dart';
import 'package:link4launches/features/launches/data/datasources/launch_local_data_source.dart';
import 'package:link4launches/features/launches/data/datasources/launch_remote_data_source.dart';
import 'package:link4launches/features/launches/data/repositories/launch_repository_impl.dart';
import 'package:link4launches/features/launches/domain/repositories/launch_repository.dart';
import 'package:link4launches/features/launches/domain/usecases/get_launches.dart';
import 'package:link4launches/features/launches/presentation/bloc/launches_bloc.dart';
import 'package:link4launches/features/update/data/datasources/update_local_data_source.dart';
import 'package:link4launches/features/update/data/datasources/update_remote_data_source.dart';
import 'package:link4launches/features/update/data/repositories/update_repository_impl.dart';
import 'package:link4launches/features/update/domain/repositories/update_repository.dart';
import 'package:link4launches/features/update/domain/usecases/check_for_update.dart';
import 'package:link4launches/features/update/domain/usecases/clear_pending_update.dart';
import 'package:link4launches/features/update/domain/usecases/download_update.dart';
import 'package:link4launches/features/update/domain/usecases/install_update.dart';
import 'package:link4launches/features/update/presentation/bloc/update_bloc.dart';

export 'package:link4launches/core/di/service_locator.dart';

const String _launchesCacheFile = 'launchesCacheFile';
const String _rocketsCacheFile = 'rocketsCacheFile';

/// Initializes the app dependencies.
///
/// Blocs are registered as lazy singletons so their state is not reset when a
/// provider asks for them again.
Future<void> initDependencies() async {
  await _initCore();
  _initLaunches();
  await _initUpdate();
}

/// Registers cross-cutting dependencies shared by every feature.
Future<void> _initCore() async {
  serviceLocator
      .registerSingleton<StringResources>(await StringResources.load());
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
      () => LaunchRemoteDataSource(serviceLocator(), serviceLocator()),
    )
    ..registerLazySingleton<LaunchLocalDataSource>(
      () => LaunchLocalDataSource(
        serviceLocator<JsonFileStore>(instanceName: _launchesCacheFile),
        serviceLocator<JsonFileStore>(instanceName: _rocketsCacheFile),
      ),
    )
    ..registerLazySingleton<LaunchRepository>(
      () => LaunchRepositoryImpl(
        serviceLocator(),
        serviceLocator(),
        serviceLocator(),
      ),
    )
    ..registerLazySingleton<GetLaunches>(
      () => GetLaunches(serviceLocator()),
    )
    ..registerLazySingleton<LaunchesBloc>(
      () => LaunchesBloc(serviceLocator(), serviceLocator()),
    );
}

/// Registers the update feature and removes any APK left by a previous run.
Future<void> _initUpdate() async {
  serviceLocator
    ..registerLazySingleton<Dio>(
      () => Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(minutes: 5),
        ),
      ),
    )
    ..registerLazySingleton<UpdateRemoteDataSource>(
      () => UpdateRemoteDataSource(serviceLocator(), serviceLocator()),
    )
    ..registerLazySingleton<UpdateLocalDataSource>(
      () => UpdateLocalDataSource(serviceLocator()),
    )
    ..registerLazySingleton<UpdateRepository>(
      () => UpdateRepositoryImpl(serviceLocator(), serviceLocator()),
    )
    ..registerLazySingleton<CheckForUpdate>(
      () => CheckForUpdate(serviceLocator()),
    )
    ..registerLazySingleton<DownloadUpdate>(
      () => DownloadUpdate(serviceLocator()),
    )
    ..registerLazySingleton<InstallUpdate>(
      () => InstallUpdate(serviceLocator()),
    )
    ..registerLazySingleton<ClearPendingUpdate>(
      () => ClearPendingUpdate(serviceLocator()),
    )
    ..registerLazySingleton<UpdateBloc>(
      () => UpdateBloc(
        serviceLocator(),
        serviceLocator(),
        serviceLocator(),
        serviceLocator(),
        serviceLocator(),
      ),
    );

  await serviceLocator<ClearPendingUpdate>()();
}
