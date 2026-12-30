import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/i_tagihan_repository.dart';
import '../data/tagihan_model.dart';
import 'tagihan_state.dart';

class TagihanCubit extends Cubit<TagihanState> {
  TagihanCubit({required ITagihanRepository repository})
      : _repository = repository,
        super(const TagihanInitial());
  final ITagihanRepository _repository;

  /// Fetch list tagihan dengan optional filter & pagination
  Future<void> fetchTagihanList({
    int page = 1,
    int pageSize = 25,
    TagihanStatus? status,
  }) async {
    emit(const TagihanLoading());

    try {
      String? statusQuery;
      if (status == TagihanStatus.paid) statusQuery = 'PAID';
      if (status == TagihanStatus.unpaid) statusQuery = 'UNPAID';
      if (status == TagihanStatus.voided) statusQuery = 'VOID';

      final response = await _repository.getTagihanList(
        page: page,
        perPage: pageSize,
        status: statusQuery,
      );

      if (response.data.isEmpty) {
        emit(const TagihanEmpty());
      } else {
        emit(TagihanLoaded(
          tagihanList: response.data,
          total: response.total,
          currentPage: response.page,
        ));
      }
    } catch (e) {
      emit(TagihanFailure(message: e.toString().replaceAll('Exception: ', '')));
    }
  }

  /// Refresh list tagihan dari halaman pertama
  Future<void> refreshTagihan() async {
    await fetchTagihanList(page: 1);
  }

  /// Load halaman berikutnya (pagination)
  Future<void> loadMore({int page = 2}) async {
    await fetchTagihanList(page: page);
  }

  /// Load tagihan yang sudah LUNAS (untuk halaman Monitoring Pembayaran)
  Future<void> loadPaidTagihan() async {
    emit(const TagihanLoading());
    try {
      final response = await _repository.getTagihanList(
        page: 1,
        perPage: 100,
        status: 'PAID',
      );
      emit(TagihanLoaded(
        tagihanList: response.data,
        total: response.total,
        currentPage: 1,
      ));
    } catch (e) {
      emit(TagihanFailure(message: e.toString().replaceAll('Exception: ', '')));
    }
  }
}
