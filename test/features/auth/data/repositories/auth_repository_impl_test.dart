import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fullstack_app/core/errors/app_exceptions.dart';
import 'package:fullstack_app/core/storage/token_storage.dart';
import 'package:fullstack_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:fullstack_app/features/auth/data/models/auth_user_model.dart';
import 'package:fullstack_app/features/auth/data/repositories/auth_repository_impl.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  late MockAuthRemoteDataSource remote;
  late MockTokenStorage tokenStorage;
  late AuthRepositoryImpl repository;

  setUp(() {
    remote = MockAuthRemoteDataSource();
    tokenStorage = MockTokenStorage();
    repository = AuthRepositoryImpl(remote, tokenStorage);
  });

  group('login', () {
    const successModel = AuthUserModel(
      id: 1,
      username: 'emilys',
      email: 'emily@x.dummyjson.com',
      firstName: 'Emily',
      lastName: 'Johnson',
      image: '',
      accessToken: 'access123',
      refreshToken: 'refresh123',
    );

    test('sauvegarde les tokens et retourne l\'utilisateur en cas de succès', () async {
      when(() => remote.login('emilys', 'emilyspass'))
          .thenAnswer((_) async => successModel);
      when(() => tokenStorage.saveTokens(
            accessToken: 'access123',
            refreshToken: 'refresh123',
          )).thenAnswer((_) async {});

      final user = await repository.login('emilys', 'emilyspass');

      expect(user.username, 'emilys');
      expect(user.email, 'emily@x.dummyjson.com');
      verify(() => tokenStorage.saveTokens(
            accessToken: 'access123',
            refreshToken: 'refresh123',
          )).called(1);
    });

    test('propage une ServerException et ne sauvegarde aucun token si les identifiants sont invalides',
        () async {
      when(() => remote.login('wrong', 'wrong')).thenThrow(
        const ServerException('Identifiants invalides', statusCode: 400),
      );

      expect(
        () => repository.login('wrong', 'wrong'),
        throwsA(isA<ServerException>()),
      );
      verifyNever(() => tokenStorage.saveTokens(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
          ));
    });
  });

  group('tryAutoLogin', () {
    test('retourne null sans appeler l\'API si aucun token n\'est stocké localement', () async {
      when(() => tokenStorage.getAccessToken()).thenAnswer((_) async => null);

      final user = await repository.tryAutoLogin();

      expect(user, isNull);
      verifyNever(() => remote.getMe());
    });
  });
}
