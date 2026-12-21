import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:ekrili/core/configs/services/api/base_api.dart';
import 'package:ekrili/core/configs/services/api/base_api_config.dart';
import 'package:ekrili/core/configs/enviroment/environment_config.dart';
import 'package:ekrili/core/demo/donnees_demo.dart';
import 'package:ekrili/core/firebase/demarrage_firebase.dart';
import 'package:ekrili/features/marketplace/data/marketplace_store.dart';
import 'package:ekrili/core/firebase/comptes_firestore.dart';
import 'package:ekrili/core/error/api_exceptions.dart';
import 'package:ekrili/features/auth/data/models/login_reponse.dart';
import 'package:ekrili/features/auth/domain/entities/create_user_request.dart';
import 'package:ekrili/features/auth/domain/entities/login_request.dart';
import 'package:ekrili/utils/logger.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

@injectable
@Named('authApiService')
class AuthApiService {
  final http.Client _client;

  @factoryMethod
  AuthApiService(@Named('httpClient') this._client);

  Future<Either<ApiException, Map<String, dynamic>>> sendOtp(
      String phoneNumber) async {
    if (EnvConfig.demoMode) return Right(DonneesDemo.codeEnvoye(phoneNumber));
    try {
      final response = await _client.post(
        Uri.parse(AuthApiEndpoints.sendOtpUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phoneNumber': phoneNumber}),
      );

      // Log response for debugging
      AppLogger.log('OTP Response Status: ${response.statusCode}');
      AppLogger.log('OTP Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return Right(responseData);
      }

      return Left(ApiException.fromResponse(response));
    } catch (e) {
      AppLogger.error('Error sending OTP: $e');
      return Left(ApiException.fromError(e));
    }
  }

  Future<Either<ApiException, Map<String, dynamic>>> verifyOtp({
    required String phoneNumber,
    required String verificationId, // Added parameter
    required String otp,
  }) async {
    if (EnvConfig.demoMode) {
      if (otp.trim() != DonneesDemo.codeSms) {
        return Left(ApiException(
            'Code incorrect. En mode démo, le code est ${DonneesDemo.codeSms}.'));
      }
      return Right(DonneesDemo.codeVerifie(phoneNumber));
    }
    try {
      final response = await _client.post(
        Uri.parse(AuthApiEndpoints.verifyOtpUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization':
              'Bearer $verificationId', // Use verification ID as bearer token
        },
        body: jsonEncode({
          'phoneNumber': phoneNumber,
          'code': otp, // Note: API expects 'code' not 'otp'
        }),
      );

      // Log response for debugging
      AppLogger.log('Verify OTP Response Status: ${response.statusCode}');
      AppLogger.log('Verify OTP Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return Right(responseData);
      }

      return Left(ApiException.fromResponse(response));
    } catch (e) {
      AppLogger.error('Error verifying OTP:', error: e);
      return Left(ApiException.fromError(e));
    }
  }

  /// Firebase est prévu mais pas (encore) connecté : on réessaie avant de
  /// créer ou de chercher un compte. Avant, si la connexion du démarrage
  /// avait échoué (premier lancement, réseau lent), le compte était créé
  /// en mémoire sur le téléphone seulement, sans rien dire : pas de
  /// document `utilisateurs` ni `cins`, et la CIN n'était pas vérifiée.
  static Future<bool> _comptesEnLigne() async {
    if (ComptesFirestore.actif) return true;
    if (!firebasePrevu) return false;
    await demarrerFirebase().timeout(
      const Duration(seconds: 25),
      onTimeout: () => false,
    );
    return ComptesFirestore.actif;
  }

  static ApiException get _horsLigne => ApiException(
        'Pas de connexion au serveur : impossible de vérifier votre compte. '
        'Vérifiez Internet puis réessayez.',
      );

  Future<Either<ApiException, Map<String, dynamic>>> registerUser(
      CreateUserRequest createUserRequest) async {
    if (EnvConfig.demoMode) {
      // Compte réel dans Firestore quand Firebase est connecté.
      final enLigne = await _comptesEnLigne();
      if (!enLigne && firebasePrevu) return Left(_horsLigne);
      if (enLigne) {
        try {
          if (await ComptesFirestore.cinDejaInscrite(createUserRequest.cin)) {
            return Left(ApiException(
              'Un compte existe déjà avec cette CIN. '
              'Connectez-vous avec votre numéro de téléphone.',
            ));
          }
          if (await ComptesFirestore.telephoneInscrit(
              createUserRequest.phoneNumber)) {
            return Left(ApiException(
              'Ce numéro a déjà un compte. Connectez-vous.',
            ));
          }
          await ComptesFirestore.creerCompte(createUserRequest);
          return Right(DonneesDemo.compteCree());
        } catch (e) {
          AppLogger.error('Création du compte Firebase impossible', error: e);
          return Left(ApiException(
            'Impossible de créer le compte. Vérifiez Internet et réessayez.',
          ));
        }
      }
      // chercherUtilisateur(CIN) avant l'envoi du SMS (séquence 1 corrigée).
      if (DonneesDemo.cinDejaInscrite(createUserRequest.cin)) {
        return Left(ApiException(
          'Un compte existe déjà avec cette CIN. '
          'Connectez-vous avec votre numéro de téléphone.',
        ));
      }
      DonneesDemo.inscrireCin(createUserRequest.cin);
      return Right(DonneesDemo.compteCree());
    }
    try {
      final payload = createUserRequest.toJson();
      AppLogger.log('Request payload: ${jsonEncode(payload)}');
      final response = await _client.post(
        Uri.parse(AuthApiEndpoints.signupUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(createUserRequest.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        AppLogger.log('Status code: ${response.statusCode}');
        AppLogger.log('Response body: ${response.body}');
        return Right(jsonDecode(response.body));
      }
      AppLogger.log("From auth service: ${response.statusCode}");
      AppLogger.error(ApiException.fromResponse(response).message);
      return Left(ApiException.fromResponse(response));
    } catch (e) {
      return Left(ApiException.fromError(e));
    }
  }

  Future<LoginResponse> login(LoginRequest request) async {
    try {
      final response = await _client.post(
        Uri.parse('${BaseApi.baseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(jsonDecode(response.body));

        AppLogger.log('Login Response Status: ${response.statusCode}');
        AppLogger.log('Login Response body: ${response.body}');
        return loginResponse;
      }

      AppLogger.log('Failed to login: ${response.statusCode}');
      AppLogger.log('Failed to login: ${response.body}');

      throw ApiException.fromResponse(response);
    } catch (e) {
      throw ApiException('Failed to login: $e');
    }
  }

  Future<Map<String, dynamic>> getUserProfile(String token) async {
    if (EnvConfig.demoMode) {
      final modele = DonneesDemo.profil(token);
      if (await _comptesEnLigne()) {
        final telephone = '${(modele['data'] as Map)['phoneNumber']}';
        try {
          final profil = await ComptesFirestore.profilApi(telephone, modele);
          if (profil != null) {
            final uidCompte = '${(profil['data'] as Map)['id']}';
            final memeAppareil =
                await ComptesFirestore.associerAppareil(uidCompte);
            if (!memeAppareil) {
              MarketplaceStore.instance.ajouterInfo(
                'Compte créé sur un autre appareil',
                'Vos annonces et réservations faites sur l’autre téléphone '
                    'n’y sont pas affichées. Les nouvelles le seront ici.',
              );
            }
            return profil;
          }
        } catch (e) {
          AppLogger.error('Profil Firebase illisible', error: e);
        }
      }
      return modele;
    }
    try {
      final response = await _client.get(
        Uri.parse('${BaseApi.baseUrl}/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // Log response status and body
      AppLogger.log('Profile Response Status: ${response.statusCode}');
      AppLogger.log('Profile Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      AppLogger.error(
        'Failed to get profile',
        error: 'Status: ${response.statusCode}, Body: ${response.body}',
      );
      throw ApiException.fromResponse(response);
    } catch (e) {
      AppLogger.error('Error getting profile', error: e);
      throw ApiException('Failed to get user profile: $e');
    }
  }

  Future<Either<ApiException, Map<String, dynamic>>> loginWithPhone(
      String phoneNumber) async {
    if (EnvConfig.demoMode) {
      // Connexion : le numéro doit correspondre à un compte existant.
      final enLigne = await _comptesEnLigne();
      if (!enLigne && firebasePrevu) return Left(_horsLigne);
      if (enLigne) {
        try {
          if (!await ComptesFirestore.telephoneInscrit(phoneNumber)) {
            return Left(ApiException(
              'Aucun compte avec ce numéro. Inscrivez-vous d’abord.',
            ));
          }
        } catch (e) {
          AppLogger.error('Recherche du compte impossible', error: e);
          return Left(_horsLigne);
        }
      }
      return Right(DonneesDemo.codeEnvoye(phoneNumber));
    }
    try {
      AppLogger.log('Initiating login with phone number: $phoneNumber');

      final response = await _client.post(
        Uri.parse('${BaseApi.baseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phoneNumber': phoneNumber}),
      );

      AppLogger.log('Login Response Status: ${response.statusCode}');
      AppLogger.log('Login Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Right(jsonDecode(response.body));
      }

      return Left(ApiException.fromResponse(response));
    } catch (e) {
      AppLogger.error('Error in login with phone:', error: e);
      return Left(ApiException('Failed to login: $e'));
    }
  }
}
