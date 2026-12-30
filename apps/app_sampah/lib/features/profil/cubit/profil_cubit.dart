/// PROFIL CUBIT

import 'package:flutter_bloc/flutter_bloc.dart';

import 'profil_state.dart';

class ProfilCubit extends Cubit<ProfilState> {
  ProfilCubit() : super(const ProfilInitial());

  /// Load user profile data
  Future<void> loadProfil() async {
    emit(const ProfilLoading());

    try {
      // Mock delay
      await Future.delayed(const Duration(seconds: 1));

      // TODO: Fetch user profile dari API/auth repository
      emit(const ProfilLoaded(
        name: 'Petugas Sampah Terpadu',
        email: 'petugas@taput.go.id',
        phone: '+62812345678',
        address: 'Jl. Pendidikan No. 1, Taput',
      ));
    } catch (e) {
      emit(ProfilFailure(message: 'Gagal memuat profil: ${e.toString()}'));
    }
  }

  /// Update user profile
  Future<void> updateProfil({
    required String name,
    required String phone,
    required String address,
  }) async {
    emit(const ProfilLoading());

    try {
      // TODO: Call update API
      await Future.delayed(const Duration(seconds: 1));

      emit(ProfilLoaded(
        name: name,
        email: 'petugas@taput.go.id',
        phone: phone,
        address: address,
      ));
    } catch (e) {
      emit(ProfilFailure(message: 'Gagal update profil: ${e.toString()}'));
    }
  }
}
