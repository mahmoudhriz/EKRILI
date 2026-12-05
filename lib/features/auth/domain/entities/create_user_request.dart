class CreateUserRequest {
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;

  /// Numéro de CIN (8 chiffres). Envoyé au serveur, jamais affiché aux autres.
  final String cin;
  final String password;
  final DateTime dateOfBirth;
  final String gender;

  CreateUserRequest({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    required this.cin,
    required this.password,
    required this.dateOfBirth,
    required this.gender,
  });

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phoneNumber': phoneNumber,
        'cin': cin,
        'passwordHash': password,
        'dateOfBirth': dateOfBirth.toIso8601String(),
        'gender': gender,
        'location': 'Tunisie',
      };
}
