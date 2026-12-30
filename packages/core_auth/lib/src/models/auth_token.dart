import 'package:jwt_decoder/jwt_decoder.dart';

class AuthToken {
  const AuthToken({
    required this.accessToken,
    required this.refreshToken,
    this.displayName = '',
  });

  final String accessToken;
  final String refreshToken;
  final String displayName;

  bool get isExpired => JwtDecoder.isExpired(accessToken);

  DateTime get expiresAt => JwtDecoder.getExpirationDate(accessToken);

  Map<String, dynamic> get _claims {
    try {
      return JwtDecoder.decode(accessToken);
    } catch (e) {
      return const <String, dynamic>{};
    }
  }

  /// Decode JWT dan ambil roles dari payload.
  List<String> get roles {
    final rawRoles = _claims['roles'];
    if (rawRoles is List) {
      return rawRoles
          .map((role) {
            if (role is String) return role;
            if (role is Map<String, dynamic>) {
              return role['role_code'] as String? ??
                  role['code'] as String? ??
                  '';
            }
            return '';
          })
          .where((role) => role.isNotEmpty)
          .toList(growable: false);
    }

    if (rawRoles is String && rawRoles.isNotEmpty) {
      return [rawRoles];
    }

    return const [];
  }

  bool get isApprovalActor {
    const approvalRoles = {
      'KASUBBID',
      'KASUBBID_APPROVAL',
      'KABID',
      'KABID_APPROVAL',
      'APPROVER',
      'APPROVAL',
      'RENTAL_OPERATOR',
    };

    return roles.any((role) => approvalRoles.contains(role.toUpperCase()));
  }

  /// Check if user has KABID approval role (separate from KASUBBID)
  bool get isKabidActor {
    const kabidRoles = {
      'KABID',
      'KABID_APPROVAL',
    };

    return roles.any((role) => kabidRoles.contains(role.toUpperCase()));
  }

  /// Check if user has KASUBBID approval role (separate from KABID)
  bool get isKasubbidActor {
    const kasubbidRoles = {
      'KASUBBID',
      'KASUBBID_APPROVAL',
    };

    return roles.any((role) => kasubbidRoles.contains(role.toUpperCase()));
  }

  /// Check if user has KABAN approval role
  bool get isKabanActor {
    const kabanRoles = {
      'KABAN',
      'KABAN_APPROVAL',
      'SEWA_ASET_KABAN',
    };

    return roles.any((role) => kabanRoles.contains(role.toUpperCase()));
  }

  /// Pasar yang ditugaskan ke petugas lapangan (claim `market_ids` dari auth-service).
  List<int> get marketIds {
    final raw = _claims['market_ids'];
    if (raw is! List) return const [];
    return raw
        .map((e) => int.tryParse(e.toString()))
        .whereType<int>()
        .where((id) => id > 0)
        .toList(growable: false);
  }

  bool get isPasarFieldOfficer {
    const fieldRoles = {'PETUGAS_PASAR', 'KOLEKTOR_PASAR'};
    return this.roles
        .any((r) => fieldRoles.contains(r.toUpperCase()));
  }

  /// The tenant ID extracted from the JWT 'tid' claim.
  String get tenantId {
    final t = _claims['tid'];
    if (t is String && t.isNotEmpty) return t;
    return '';
  }

  factory AuthToken.fromJson(Map<String, dynamic> json) {
    return AuthToken(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'display_name': displayName,
      };

  AuthToken copyWith({String? displayName}) {
    return AuthToken(
      accessToken: accessToken,
      refreshToken: refreshToken,
      displayName: displayName ?? this.displayName,
    );
  }
}
