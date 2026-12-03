import 'package:ekrili/core/di/service_locator/service_locator.dart';
import 'package:ekrili/features/home/data/model/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ekrili/core/configs/services/storage/storage_service.dart';

final userProvider = Provider<UserModel?>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return storageService.getUser();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return getIt<StorageService>();
});
