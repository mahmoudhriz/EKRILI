import 'package:dartz/dartz.dart';
import 'package:ekrili/core/configs/services/storage/storage_service.dart';
import 'package:ekrili/core/error/api_exceptions.dart';
import 'package:ekrili/features/auth/data/models/login_reponse.dart';
import 'package:ekrili/features/auth/data/models/otp_response.dart';
import 'package:ekrili/features/auth/data/sources/auth_service.dart';
import 'package:ekrili/features/auth/domain/entities/create_user_request.dart';
import 'package:ekrili/features/auth/domain/entities/login_request.dart';
import 'package:ekrili/features/auth/domain/entities/verify_otp_response.dart';
import 'package:ekrili/features/auth/domain/repository/auth_repository.dart';
import 'package:ekrili/features/auth/domain/usecases/save_user_usecase.dart';
import 'package:ekrili/features/home/data/model/user_model.dart';
import 'package:ekrili/utils/logger.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthApiService _authApiService;
  final StorageService _storageService;

  AuthRepositoryImpl(
    @Named('authApiService') this._authApiService,
    this._storageService,
  );

  @override
  Future<Either<AuthException, OtpResponse>> sendOtp(String phoneNumber) async {
    try {
      final result = await _authApiService.sendOtp(phoneNumber);

      return await result.fold(
        (apiException) => Left(AuthException(apiException.message)),
        (json) {
          return _parseOtpResponse(json, 'Error parsing OTP response');
        },
      );
    } catch (e) {
      AppLogger.error('Repository error sending OTP: $e');
      return Left(AuthException('Unexpected error'));
    }
  }

  @override
  Future<Either<AuthException, VerifyOtpResponse>> verifyOtp(
    String phoneNumber,
    String verificationId, // Add this parameter
    String otp,
  ) async {
    try {
      final result = await _authApiService.verifyOtp(
        phoneNumber: phoneNumber,
        verificationId: verificationId, // Pass it here
        otp: otp,
      );

      return await result.fold(
        (apiException) => Left(AuthException(apiException.message)),
        (json) {
          try {
            if (json['error'] != null) {
              return Left(
                AuthException(_responseError(json, 'OTP verification failed')),
              );
            }

            final verifyOtpResponse = VerifyOtpResponse.fromJson(json);
            return Right(verifyOtpResponse);
          } catch (e) {
            AppLogger.error('Error parsing verify OTP response: $e');
            return Left(AuthException('Invalid response format'));
          }
        },
      );
    } catch (e) {
      AppLogger.error('Repository error verifying OTP: $e');
      return Left(AuthException('Unexpected error'));
    }
  }

  @override
  Future<Either<AuthException, String>> registerUser(
    CreateUserRequest createUserRequest,
  ) async {
    try {
      final result = await _authApiService.registerUser(createUserRequest);
      return await result.fold(
        (apiException) {
          AppLogger.log(
            "From auth repository implementation: ${apiException.message}",
          );
          AppLogger.error(apiException.message);
          return Left(AuthException(apiException.message));
        },
        (json) {
          if (json['error'] != null) {
            return Left(
              AuthException(_responseError(json, 'Registration failed')),
            );
          }
          final message = json['message'];
          if (message is String && message.trim().isNotEmpty) {
            return Right(message);
          }
          AppLogger.error('Invalid registration response');
          return Left(AuthException('Invalid response'));
        },
      );
    } catch (e) {
      AppLogger.error('Unexpected error: $e');
      return Left(AuthException('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<AuthException, void>> saveUser(SaveUserParams params) async {
    try {
      final user = UserModel(
        id: params.id,
        token: params.token,
        phoneNumber: params.phoneNumber,
        firstName: params.firstName,
        lastName: params.lastName,
        dateOfBirth: params.dateOfBirth,
        gender: params.gender,
        isVerified: params.isVerified,
        email: params.email,
        walletBalance: params.walletBalance,
        createdAt: DateTime.now(),
      );

      await _storageService.saveUser(user);
      AppLogger.log('User data saved successfully');
      return const Right(null);
    } catch (e) {
      AppLogger.error('Error saving user data: $e');
      return Left(AuthException('Failed to save user data'));
    }
  }

  @override
  Future<Either<String, LoginResponse>> login(LoginRequest request) async {
    try {
      final result = await _authApiService.login(request);
      if (result.token.trim().isEmpty) {
        return const Left('Invalid login response: missing token');
      }
      return Right(result);
    } on ApiException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left('Unexpected error during login: $e');
    }
  }

  @override
  Future<Either<String, UserModel>> getUserProfile(String token) async {
    try {
      final result = await _authApiService.getUserProfile(token);
      final data = result['data'];
      if (data is! Map<String, dynamic>) {
        return const Left('Invalid user profile response');
      }
      final userData = data;
      final userDataWithToken = {...userData, 'token': token};
      AppLogger.log('User profile retrieved successfully');
      return Right(UserModel.fromJson(userDataWithToken));
    } on ApiException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left('Failed to get user profile: $e');
    }
  }

  @override
  Future<Either<String, OtpResponse>> loginWithPhone(String phoneNumber) async {
    try {
      final result = await _authApiService.loginWithPhone(phoneNumber);

      return await result.fold((apiException) => Left(apiException.message), (
        json,
      ) {
        final otpResult = _parseOtpResponse(
          json,
          'Error parsing login OTP response',
        );
        return otpResult.fold(
          (error) => Left(error.message),
          (response) => Right(response),
        );
      });
    } catch (e) {
      return Left('Failed to send OTP: $e');
    }
  }

  @override
  Future<Either<String, LoginResponse>> verifyLoginOtp({
    required String phoneNumber,
    required String verificationId,
    required String otp,
  }) async {
    try {
      final result = await _authApiService.verifyOtp(
        phoneNumber: phoneNumber,
        verificationId: verificationId,
        otp: otp,
      );

      return await result.fold((error) => Left(error.message), (data) {
        try {
          if (data['error'] != null) {
            return Left(_responseError(data, 'OTP verification failed'));
          }
          final responseData = data['data'];
          if (data['status'] == 'success' &&
              responseData is Map<String, dynamic>) {
            final token = responseData['token'];
            if (token is! String || token.trim().isEmpty) {
              return const Left('Invalid response: missing token');
            }
            final refreshToken = responseData['refreshToken'];
            if (refreshToken != null && refreshToken is! String) {
              return const Left('Invalid response: invalid refresh token');
            }
            final isNewUser = responseData['isNewUser'] ?? false;
            if (isNewUser is! bool) {
              return const Left('Invalid response: invalid user status');
            }

            return Right(
              LoginResponse(
                token: token,
                refreshToken: refreshToken is String ? refreshToken : null,
                isNewUser: isNewUser,
              ),
            );
          }
          return Left(_responseError(data, 'Invalid response format'));
        } catch (e) {
          AppLogger.error('Error parsing OTP verification response: $e');
          return Left('Invalid response format');
        }
      });
    } catch (e) {
      AppLogger.error('Repository error in OTP verification: $e');
      return Left('Unexpected error during verification');
    }
  }

  Either<AuthException, OtpResponse> _parseOtpResponse(
    Map<String, dynamic> json,
    String logContext,
  ) {
    if (json['error'] != null) {
      return Left(AuthException(_responseError(json, 'OTP request failed')));
    }

    try {
      final response = OtpResponse.fromJson(json);
      if (response.verificationId.trim().isEmpty) {
        return Left(
          AuthException(_responseError(json, 'Invalid OTP response format')),
        );
      }
      return Right(response);
    } catch (e) {
      AppLogger.error('$logContext: $e');
      return Left(AuthException('Invalid response format'));
    }
  }

  String _responseError(Map<String, dynamic> json, String fallback) {
    final error = json['error'];
    if (error is String && error.trim().isNotEmpty) return error;

    final message = json['message'];
    if (message is String && message.trim().isNotEmpty) return message;

    return fallback;
  }
}
