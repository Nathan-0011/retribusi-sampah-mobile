class LoginRequest {
  const LoginRequest({
    required this.username,
    required this.password,
    this.appCode = 'WEB',
    this.preferredTenantId,
    this.preferredUserType,
  });

  final String username;
  final String password;
  final String appCode;
  final String? preferredTenantId;
  final String? preferredUserType;

  Map<String, dynamic> toJson() => {
        'username': username,
        'password': password,
      };
}
