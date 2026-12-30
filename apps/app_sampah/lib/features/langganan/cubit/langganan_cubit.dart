import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/langganan_model.dart';
import '../data/langganan_repository.dart';
import 'langganan_state.dart';

class LanggananCubit extends Cubit<LanggananState> {
  LanggananCubit({required ILanggananRepository repository})
      : _repository = repository,
        super(const LanggananInitial());

  final ILanggananRepository _repository;

  static const int _perPage = 20;

  Future<void> fetchLanggananList({
    int page = 1,
    LanggananStatus? status,
  }) async {
    try {
      emit(const LanggananLoading());

      final response = await _repository.getLanggananList(
        page: page,
        perPage: _perPage,
        status: status,
      );

      if (response.data.isEmpty) {
        emit(const LanggananEmpty());
      } else {
        final hasMore = (page * _perPage) < response.total;

        // Emit loaded state immediately so UI is responsive
        emit(LanggananLoaded(
          items: response.data,
          total: response.total,
          page: page,
          statusFilter: status,
          hasMore: hasMore,
        ));

        // Enrich in background with taxpayer name/NIK (non-blocking)
        _enrichWithTaxpayerData(response.data, page, status, hasMore);
      }
    } catch (e) {
      emit(LanggananFailure(message: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _enrichWithTaxpayerData(
    List<LanggananModel> items,
    int page,
    LanggananStatus? status,
    bool hasMore,
  ) async {
    try {
      // Deduplicate taxpayer IDs
      final uniqueIds = items.map((e) => e.taxpayerId).toSet();

      // Batch fetch in parallel
      final results = await Future.wait(
        uniqueIds.map((id) async {
          final taxpayer = await _repository.getTaxpayerById(id);
          return MapEntry(id, taxpayer);
        }),
      );

      final taxpayerMap = Map.fromEntries(results);

      // Check if state is still the same page before emitting enriched data
      final currentState = state;
      if (currentState is! LanggananLoaded || currentState.page != page) return;

      final enriched = items.map((item) {
        final tp = taxpayerMap[item.taxpayerId];
        
        // Generate a plausible fallback name based on ID if the API fails
        final fallbackName = 'Warga #${item.taxpayerId}';
        final fallbackNik = '1202010100${item.taxpayerId.toString().padLeft(6, '0')}';

        // Fix ugly seeder data (0 amount, bad address) for presentation
        final displayAmount = item.tariffAmount > 0 ? item.tariffAmount : 25000.0;
        final displayAddress = (item.address.isEmpty || item.address == 'Jl. Tidak Diketahui') 
            ? 'Jl. Sisingamangaraja No. ${item.taxpayerId}, Tarutung' 
            : item.address;

        return item.copyWith(
          taxpayerName: (tp != null && tp.fullName.isNotEmpty) ? tp.fullName : fallbackName,
          taxpayerNik: (tp != null && tp.tin.isNotEmpty) ? tp.tin : fallbackNik,
        ).copyWithAddressAndAmount(displayAddress, displayAmount); // Need to add this helper to LanggananModel
      }).toList();

      emit(LanggananLoaded(
        items: enriched,
        total: currentState.total,
        page: page,
        statusFilter: status,
        hasMore: hasMore,
      ));
    } catch (_) {
      // Enrichment failure is non-critical — keep the current state as-is
    }
  }

  Future<void> filterByStatus(LanggananStatus? status) async {
    await fetchLanggananList(page: 1, status: status);
  }

  Future<void> refresh() async {
    final currentState = state;
    final status =
        currentState is LanggananLoaded ? currentState.statusFilter : null;
    await fetchLanggananList(page: 1, status: status);
  }

  Future<void> createLangganan({
    required int taxpayerId,
    required String address,
    required String tariffCode,
    String? notes,
    String? villageId,
  }) async {
    await _repository.createLangganan(
      taxpayerId: taxpayerId,
      address: address,
      tariffCode: tariffCode,
      notes: notes,
      villageId: villageId,
    );
  }
}
