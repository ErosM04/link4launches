import 'package:flutter/material.dart';
import 'package:link4launches/app.dart';
import 'package:link4launches/core/network/http_client.dart';
import 'package:link4launches/core/storage/json_file_store.dart';
import 'package:link4launches/features/launches/data/datasources/launch_local_data_source.dart';
import 'package:link4launches/features/launches/data/datasources/launch_remote_data_source.dart';
import 'package:link4launches/features/launches/data/repositories/launch_repository_impl.dart';

void main() {
  final repository = LaunchRepositoryImpl(
    LaunchRemoteDataSource(HttpClient()),
    const LaunchLocalDataSource(
      JsonFileStore('ll2data.json'),
      JsonFileStore('ll2rockets.json'),
    ),
  );

  runApp(Link4Launches(launchRepository: repository));
}
