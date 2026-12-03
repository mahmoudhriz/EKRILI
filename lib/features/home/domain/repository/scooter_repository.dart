import 'package:dartz/dartz.dart';
import 'package:ekrili/features/home/domain/entity/scooter/scooter.dart';

abstract class ScooterRepository {
  Future<Either<String, List<Scooter>>> getScooters();
}
