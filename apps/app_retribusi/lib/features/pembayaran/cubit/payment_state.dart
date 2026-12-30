part of 'payment_cubit.dart';

abstract class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object> get props => [];
}

class PaymentInitial extends PaymentState {
  const PaymentInitial();
}

class PaymentLoading extends PaymentState {
  const PaymentLoading();
}

class PaymentMethodsLoaded extends PaymentState {
  final List<Map<String, dynamic>> methods;

  const PaymentMethodsLoaded(this.methods);

  @override
  List<Object> get props => [methods];
}

class PaymentSuccess extends PaymentState {
  final Map<String, dynamic> result;

  const PaymentSuccess(this.result);

  @override
  List<Object> get props => [result];
}

class PaymentFailure extends PaymentState {
  final String message;

  const PaymentFailure(this.message);

  @override
  List<Object> get props => [message];
}
