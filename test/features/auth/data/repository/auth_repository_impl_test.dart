import 'dart:convert';

import 'package:ekrili/core/configs/services/storage/storage_service.dart';
import 'package:ekrili/features/auth/data/repository/auth_repository_impl.dart';
import 'package:ekrili/features/auth/data/sources/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=http://localhost/api');
  });

  test(
    'loginWithPhone rejects a successful response without verification id',
    () async {
      final repository = AuthRepositoryImpl(
        AuthApiService(
          MockClient(
            (_) async => http.Response(
              jsonEncode({'status': 'success', 'data': {}}),
              200,
            ),
          ),
        ),
        StorageService(),
      );

      final result = await repository.loginWithPhone('+21612345678');

      expect(result.isLeft(), isTrue);
    },
  );

  test(
    'verifyLoginOtp rejects a successful response with a missing token',
    () async {
      final repository = AuthRepositoryImpl(
        AuthApiService(
          MockClient(
            (_) async => http.Response(
              jsonEncode({
                'status': 'success',
                'data': {'token': '  '},
              }),
              200,
            ),
          ),
        ),
        StorageService(),
      );

      final result = await repository.verifyLoginOtp(
        phoneNumber: '+21612345678',
        verificationId: 'verification-id',
        otp: '123456',
      );

      expect(result.isLeft(), isTrue);
    },
  );
}
