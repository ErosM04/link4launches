import 'package:flutter_test/flutter_test.dart';
import 'package:link4launches/features/launches/presentation/bloc/launches_bloc.dart';
import 'package:link4launches/init_dependencies.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await serviceLocator.reset();
    await initDependencies();
  });

  tearDown(() => serviceLocator.reset());

  test('resolves the launches bloc as a singleton', () {
    expect(
      serviceLocator<LaunchesBloc>(),
      same(serviceLocator<LaunchesBloc>()),
    );
  });
}
