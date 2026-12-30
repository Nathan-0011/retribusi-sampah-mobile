/// AUTH STATE - State classes untuk Auth Cubit
/// 
/// Memdefine semua possible states yang bisa terjadi pada auth flow:
/// - Initial (belum ada action)
/// - Loading (sedang authentikasi)
/// - Success (login berhasil)
/// - Failure (login gagal)
/// - LoggedOut (user keluar)

import 'package:equatable/equatable.dart';

/// Abstract class untuk semua auth states
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state - saat app pertama kali launch
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Loading state - sedang proses authentication
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Success state - authentication berhasil
/// 
/// [userId] - ID user yang login
/// [token] - Auth token untuk API calls
/// [userName] - Nama user untuk display
class AuthSuccess extends AuthState {
  const AuthSuccess({
    required this.userId,
    required this.token,
    required this.userName,
  });

  final String userId;
  final String token;
  final String userName;

  @override
  List<Object?> get props => [userId, token, userName];
}

/// Failure state - authentication gagal
/// 
/// [message] - Error message untuk display ke user
class AuthFailure extends AuthState {
  const AuthFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

/// LoggedOut state - user sudah keluar
class AuthLoggedOut extends AuthState {
  const AuthLoggedOut();
}

/// Unauthenticated state - user belum login atau token expired
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}
