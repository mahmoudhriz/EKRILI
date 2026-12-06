import 'package:ekrili/core/configs/services/storage/storage_service.dart';
import 'package:ekrili/core/demo/donnees_demo.dart';
import 'package:ekrili/features/auth/data/repository/auth_repository_impl.dart';
import 'package:ekrili/features/auth/data/sources/auth_service.dart';
import 'package:ekrili/features/auth/domain/entities/create_user_request.dart';
import 'package:ekrili/features/home/data/service/scooter_service.dart';
import 'package:ekrili/features/home/domain/entity/scooter/scooter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// En mode démo, aucun appel réseau ne doit partir : ce faux client échoue
/// si on l'appelle.
final _pasDeReseau = MockClient(
  (_) async => http.Response('Le mode démo ne doit pas appeler le serveur', 500),
);

void main() {
  setUpAll(() => dotenv.testLoad(fileInput: 'DEMO_MODE=true'));

  test('mode démo : le code SMS est envoyé sans serveur', () async {
    final service = AuthApiService(_pasDeReseau);
    final resultat = await service.sendOtp('+21698123456');
    expect(resultat.isRight(), isTrue);
  });

  test('mode démo : un mauvais code est refusé', () async {
    final repository = AuthRepositoryImpl(
      AuthApiService(_pasDeReseau),
      StorageService(),
    );
    final resultat = await repository.verifyLoginOtp(
      phoneNumber: '+21698123456',
      verificationId: 'demo-+21698123456',
      otp: '000000',
    );
    expect(resultat.isLeft(), isTrue);
  });

  test('mode démo : le bon code donne un jeton de connexion', () async {
    final repository = AuthRepositoryImpl(
      AuthApiService(_pasDeReseau),
      StorageService(),
    );
    final resultat = await repository.verifyLoginOtp(
      phoneNumber: '+21698123456',
      verificationId: 'demo-+21698123456',
      otp: DonneesDemo.codeSms,
    );
    expect(resultat.isRight(), isTrue);
  });

  test('mode démo : le profil se lit comme celui du serveur', () async {
    final repository = AuthRepositoryImpl(
      AuthApiService(_pasDeReseau),
      StorageService(),
    );
    final resultat = await repository.getUserProfile('demo-token|+21698123456');
    final profil = resultat.getOrElse(() => throw StateError('profil absent'));
    expect(profil.firstName, 'Salma');
    expect(profil.phoneNumber, '+21698123456');
  });

  test('mode démo : quatre véhicules disponibles autour de Tunis', () async {
    final service = ScooterService(_pasDeReseau, StorageService());
    final vehicules =
        (await service.getScooters()).map(Scooter.fromJson).toList();
    expect(vehicules, hasLength(4));
    expect(vehicules.every((v) => v.status == 'available'), isTrue);
    expect(vehicules.every((v) => v.latitude > 36 && v.latitude < 37), isTrue);
  });

  test('mode démo : une CIN déjà inscrite est refusée avant le SMS', () async {
    final service = AuthApiService(_pasDeReseau);
    CreateUserRequest demande(String cin) => CreateUserRequest(
      firstName: 'Test',
      lastName: 'Ekrili',
      email: 'test@ekrili.tn',
      phoneNumber: '+21650000000',
      cin: cin,
      password: '',
      dateOfBirth: DateTime.utc(2003, 5, 14),
      gender: 'Female',
    );
    expect((await service.registerUser(demande('12345678'))).isLeft(), isTrue);
    expect((await service.registerUser(demande('87654321'))).isRight(), isTrue);
    expect((await service.registerUser(demande('87654321'))).isLeft(), isTrue);
  });
}
