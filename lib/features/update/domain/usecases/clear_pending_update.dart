import '../repositories/update_repository.dart';

class ClearPendingUpdate {
  final UpdateRepository _repository;

  const ClearPendingUpdate(this._repository);

  Future<void> call() => _repository.clearPendingUpdate();
}
