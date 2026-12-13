part of 'update_bloc.dart';

sealed class UpdateEvent {
  const UpdateEvent();
}

class UpdateCheckRequested extends UpdateEvent {
  const UpdateCheckRequested();
}

class UpdateDownloadRequested extends UpdateEvent {
  const UpdateDownloadRequested();
}

class UpdateRetryRequested extends UpdateEvent {
  const UpdateRetryRequested();
}

class UpdateCancelRequested extends UpdateEvent {
  const UpdateCancelRequested();
}

class UpdateDeferred extends UpdateEvent {
  const UpdateDeferred();
}
