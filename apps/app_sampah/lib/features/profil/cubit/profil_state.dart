/// PROFIL STATE

import 'package:equatable/equatable.dart';

abstract class ProfilState extends Equatable {
  const ProfilState();

  @override
  List<Object?> get props => [];
}

class ProfilInitial extends ProfilState {
  const ProfilInitial();
}

class ProfilLoading extends ProfilState {
  const ProfilLoading();
}

class ProfilLoaded extends ProfilState {
  const ProfilLoaded({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
  });

  final String name;
  final String email;
  final String phone;
  final String address;

  @override
  List<Object?> get props => [name, email, phone, address];
}

class ProfilFailure extends ProfilState {
  const ProfilFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
