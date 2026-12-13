import '../repositories/update_repository.dart';

class InstallUpdate {
  final UpdateRepository _repository;

  const InstallUpdate(this._repository);

  Future<void> call(String path) => _repository.installUpdate(path);
}
