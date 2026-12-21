import 'package:dartz/dartz.dart';
import 'package:ekrili/core/error/api_exceptions.dart';
import 'package:ekrili/features/auth/data/models/login_reponse.dart';
import 'package:ekrili/features/auth/data/models/otp_response.dart';
import 'package:ekrili/features/auth/domain/entities/create_user_request.dart';
import 'package:ekrili/features/auth/domain/entities/login_request.dart';
import 'package:ekrili/features/auth/domain/entities/verify_otp_response.dart';
import 'package:ekrili/features/auth/domain/usecases/save_user_usecase.dart';
import 'package:ekrili/features/home/data/model/user_model.dart';

abstract class AuthRepository {
  Future<Either<AuthException, String>> registerUser(
      CreateUserRequest createUserRequest);
  Future<Either<AuthException, OtpResponse>> sendOtp(String phoneNumber);
  Future<Either<AuthException, VerifyOtpResponse>> verifyOtp(
      String phoneNumber, String verificationId, String otp);
  Future<Either<AuthException, void>> saveUser(SaveUserParams params);
  Future<Either<String, LoginResponse>> login(LoginRequest request);
  Future<Either<String, UserModel>> getUserProfile(String token);
  Future<Either<String, OtpResponse>> loginWithPhone(String phoneNumber);
  Future<Either<String, LoginResponse>> verifyLoginOtp({
    required String phoneNumber,
    required String verificationId,
    required String otp,
  });
}
