part of 'bill_cubit.dart';

abstract class BillState extends Equatable {
  const BillState();

  @override
  List<Object> get props => [];
}

class BillInitial extends BillState {
  const BillInitial();
}

class BillLoading extends BillState {
  const BillLoading();
}

class BillLoaded extends BillState {
  final List<Map<String, dynamic>> bills;

  const BillLoaded(this.bills);

  @override
  List<Object> get props => [bills];
}

class BillFailure extends BillState {
  final String message;

  const BillFailure(this.message);

  @override
  List<Object> get props => [message];
}
