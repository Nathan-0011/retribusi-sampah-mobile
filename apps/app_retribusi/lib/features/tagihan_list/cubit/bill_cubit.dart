import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/bill_repository.dart';

part 'bill_state.dart';

class BillCubit extends Cubit<BillState> {
  final BillRepository _repository;

  BillCubit(this._repository) : super(const BillInitial());

  Future<void> fetchBills({String? kategori}) async {
    emit(const BillLoading());
    try {
      final bills = await _repository.getBills(kategori: kategori);
      emit(BillLoaded(bills));
    } catch (e) {
      emit(BillFailure(e.toString()));
    }
  }
}
