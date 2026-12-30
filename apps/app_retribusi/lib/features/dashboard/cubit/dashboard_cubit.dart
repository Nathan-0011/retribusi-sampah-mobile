import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../data/dashboard_repository.dart';
import '../models/tagihan_summary.dart';

part 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repo) : super(const DashboardInitial());

  final DashboardRepository _repo;

  Future<void> load() async {
    emit(const DashboardLoading());
    try {
      final result = await _repo.fetchMyBillsWithMeta();
      emit(DashboardLoaded(DashboardSummary(result.bills)));
    } on DioException catch (e) {
      emit(DashboardFailure(e.message ?? 'Gagal memuat tagihan'));
    } catch (e) {
      emit(DashboardFailure(e.toString()));
    }
  }
}
