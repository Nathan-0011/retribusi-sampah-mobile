import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/payment_repository.dart';

part 'payment_state.dart';

class PaymentCubit extends Cubit<PaymentState> {
  final PaymentRepository _repository;

  PaymentCubit(this._repository) : super(const PaymentInitial());

  Future<void> submitPayment({
    required String billId,
    required double amount,
    required String paymentMethod,
  }) async {
    emit(const PaymentLoading());
    try {
      final result = await _repository.submitPayment(
        billId: billId,
        amount: amount,
        paymentMethod: paymentMethod,
      );
      emit(PaymentSuccess(result));
    } catch (e) {
      emit(PaymentFailure(e.toString()));
    }
  }

  Future<void> fetchPaymentMethods() async {
    try {
      final methods = await _repository.getPaymentMethods();
      emit(PaymentMethodsLoaded(methods));
    } catch (e) {
      emit(PaymentFailure(e.toString()));
    }
  }
}
