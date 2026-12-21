class OtpResponse {
  final String verificationId;
  final String message;

  OtpResponse({
    required this.verificationId,
    required this.message,
  });

  // Add fromJson factory constructor
  factory OtpResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return OtpResponse(
      verificationId: data['verificationId']?.toString() ?? '',
      message: json['message']?.toString() ??
          'Verification code sent successfully',
    );
  }
}
