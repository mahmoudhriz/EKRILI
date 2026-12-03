import 'package:dartz/dartz.dart';
import 'package:ekrili/features/rides/data/service/location_service.dart';
import 'package:ekrili/features/rides/domain/repository/ride_repository.dart';
import 'package:ekrili/features/rides/domain/entities/end_ride_request.dart';
import 'package:ekrili/utils/logger.dart';
import 'package:injectable/injectable.dart';
import 'package:ekrili/core/usecases/usecase.dart';

class EndRideParams {
  final String rideId;
  final String scooterId;

  EndRideParams({required this.rideId, required this.scooterId});
}

@injectable
class EndRideUseCase implements Usecase<void, EndRideParams> {
  final RideRepository _repository;
  final LocationService _locationService;

  EndRideUseCase(this._repository, this._locationService);

  @override
  Future<Either<String, void>> call({EndRideParams? params}) async {
    try {
      final position = await _locationService.getCurrentLocation();
      final endLocation = '${position.latitude},${position.longitude}';

      AppLogger.log('Ending ride at location: $endLocation');

      final request = EndRideRequest(
        scooterId: params!.scooterId,
        endLocation: endLocation,
      );

      return await _repository.endRide(params.rideId, request);
    } catch (e) {
      AppLogger.error('Failed to end ride', error: e);
      return Left('Failed to end ride: $e');
    }
  }
}
