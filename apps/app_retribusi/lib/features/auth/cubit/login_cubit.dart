import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/auth_repository.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AppAuthRepository _repository;

  LoginCubit(this._repository) : super(const LoginInitial());

  Future<void> login(String username, String password) async {
    emit(const LoginLoading());
    try {
      await _repository.login(username, password);
      emit(const LoginSuccess());
    } catch (e) {
      emit(LoginFailure(e.toString()));
    }
  }
}
