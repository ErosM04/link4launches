import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link4launches/core/error/app_exception.dart';
import 'package:link4launches/features/update/domain/entities/update_info.dart';
import 'package:link4launches/features/update/domain/usecases/check_for_update.dart';
import 'package:link4launches/features/update/domain/usecases/clear_pending_update.dart';
import 'package:link4launches/features/update/domain/usecases/download_update.dart';
import 'package:link4launches/features/update/domain/usecases/install_update.dart';
import 'package:link4launches/features/update/domain/repositories/update_repository.dart';
import 'package:link4launches/features/update/presentation/bloc/update_bloc.dart';
import 'package:link4launches/features/update/update_constants.dart';

import '../../../helpers/test_strings.dart';

const _info = UpdateInfo(
  version: '2.0.0',
  changes: 'notes',
  isDraft: false,
  isPrerelease: false,
  apkUrl: UpdateConstants.apkDownloadUrl,
  releasePageUrl: UpdateConstants.releasePageUrl,
);

class _FakeUpdateRepository implements UpdateRepository {
  final String releaseVersion;
  final bool isDraft;
  final bool failDownload;
  final bool failInstall;

  bool cleared = false;
  int installCalls = 0;
  int releaseCalls = 0;

  _FakeUpdateRepository({
    this.releaseVersion = '2.0.0',
    this.isDraft = false,
    this.failDownload = false,
    this.failInstall = false,
  });

  @override
  Future<UpdateInfo> getLatestRelease() async {
    releaseCalls++;
    return UpdateInfo(
      version: releaseVersion,
      changes: 'notes',
      isDraft: isDraft,
      isPrerelease: false,
      apkUrl: UpdateConstants.apkDownloadUrl,
      releasePageUrl: UpdateConstants.releasePageUrl,
    );
  }

  @override
  Future<String> downloadUpdate(
    UpdateInfo info, {
    required void Function(double progress) onProgress,
  }) async {
    if (failDownload) throw const AppException('boom');
    onProgress(0.5);
    return '/tmp/update.apk';
  }

  @override
  Future<void> installUpdate(String path) async {
    installCalls++;
    if (failInstall) throw const AppException('nope');
  }

  @override
  Future<void> clearPendingUpdate() async {
    cleared = true;
  }
}

UpdateBloc _buildBloc(_FakeUpdateRepository repository) => UpdateBloc(
      CheckForUpdate(repository),
      DownloadUpdate(repository),
      InstallUpdate(repository),
      ClearPendingUpdate(repository),
      testStrings,
    );

void main() {
  blocTest<UpdateBloc, UpdateState>(
    'emits available when a newer release exists',
    build: () => _buildBloc(_FakeUpdateRepository()),
    act: (bloc) => bloc.add(const UpdateCheckRequested()),
    expect: () => [
      const UpdateState(status: UpdateStatus.checking),
      const UpdateState(status: UpdateStatus.available, info: _info),
    ],
  );

  blocTest<UpdateBloc, UpdateState>(
    'stays idle when the release version matches',
    build: () => _buildBloc(
      _FakeUpdateRepository(
        releaseVersion: UpdateConstants.currentVersion,
      ),
    ),
    act: (bloc) => bloc.add(const UpdateCheckRequested()),
    expect: () => [
      const UpdateState(status: UpdateStatus.checking),
      const UpdateState(),
    ],
  );

  blocTest<UpdateBloc, UpdateState>(
    'stays idle when the latest release is a draft',
    build: () => _buildBloc(_FakeUpdateRepository(isDraft: true)),
    act: (bloc) => bloc.add(const UpdateCheckRequested()),
    expect: () => [
      const UpdateState(status: UpdateStatus.checking),
      const UpdateState(),
    ],
  );

  blocTest<UpdateBloc, UpdateState>(
    'stays idle when the remote version is older',
    build: () => _buildBloc(_FakeUpdateRepository(releaseVersion: '1.0.0')),
    act: (bloc) => bloc.add(const UpdateCheckRequested()),
    expect: () => [
      const UpdateState(status: UpdateStatus.checking),
      const UpdateState(),
    ],
  );

  test('checks only once per app process', () async {
    final repository = _FakeUpdateRepository();
    final bloc = _buildBloc(repository);

    bloc
      ..add(const UpdateCheckRequested())
      ..add(const UpdateCheckRequested());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(repository.releaseCalls, 1);
    await bloc.close();
  });

  blocTest<UpdateBloc, UpdateState>(
    'downloads with progress, installs and returns to idle',
    build: () => _buildBloc(_FakeUpdateRepository()),
    seed: () => const UpdateState(
      status: UpdateStatus.available,
      info: _info,
    ),
    act: (bloc) => bloc.add(const UpdateDownloadRequested()),
    expect: () => [
      const UpdateState(status: UpdateStatus.downloading, info: _info),
      const UpdateState(
        status: UpdateStatus.downloading,
        info: _info,
        progress: 0.5,
      ),
      const UpdateState(
        status: UpdateStatus.installing,
        info: _info,
        progress: 1,
        downloadedPath: '/tmp/update.apk',
      ),
      const UpdateState(),
    ],
  );

  blocTest<UpdateBloc, UpdateState>(
    'emits a download failure',
    build: () => _buildBloc(_FakeUpdateRepository(failDownload: true)),
    seed: () => const UpdateState(
      status: UpdateStatus.available,
      info: _info,
    ),
    act: (bloc) => bloc.add(const UpdateDownloadRequested()),
    expect: () => [
      const UpdateState(status: UpdateStatus.downloading, info: _info),
      const UpdateState(
        status: UpdateStatus.failure,
        info: _info,
        errorMessage: 'boom',
        failureStage: UpdateFailureStage.download,
      ),
    ],
  );

  blocTest<UpdateBloc, UpdateState>(
    'emits an install failure with the downloaded path',
    build: () => _buildBloc(_FakeUpdateRepository(failInstall: true)),
    seed: () => const UpdateState(
      status: UpdateStatus.available,
      info: _info,
    ),
    act: (bloc) => bloc.add(const UpdateDownloadRequested()),
    expect: () => [
      const UpdateState(status: UpdateStatus.downloading, info: _info),
      const UpdateState(
        status: UpdateStatus.downloading,
        info: _info,
        progress: 0.5,
      ),
      const UpdateState(
        status: UpdateStatus.installing,
        info: _info,
        progress: 1,
        downloadedPath: '/tmp/update.apk',
      ),
      const UpdateState(
        status: UpdateStatus.failure,
        info: _info,
        errorMessage: 'The update could not be installed: nope',
        failureStage: UpdateFailureStage.install,
        downloadedPath: '/tmp/update.apk',
      ),
    ],
  );

  blocTest<UpdateBloc, UpdateState>(
    'retries an installation without downloading again',
    build: () => _buildBloc(_FakeUpdateRepository()),
    seed: () => const UpdateState(
      status: UpdateStatus.failure,
      info: _info,
      errorMessage: 'failed',
      failureStage: UpdateFailureStage.install,
      downloadedPath: '/tmp/update.apk',
    ),
    act: (bloc) => bloc.add(const UpdateRetryRequested()),
    expect: () => [
      const UpdateState(
        status: UpdateStatus.installing,
        info: _info,
        progress: 1,
        downloadedPath: '/tmp/update.apk',
      ),
      const UpdateState(),
    ],
  );

  test('cancel clears the pending update file', () async {
    final repository = _FakeUpdateRepository();
    final bloc = _buildBloc(repository);

    bloc.add(const UpdateCancelRequested());
    await Future<void>.delayed(Duration.zero);

    expect(repository.cleared, isTrue);
    expect(bloc.state, const UpdateState());
    await bloc.close();
  });
}
