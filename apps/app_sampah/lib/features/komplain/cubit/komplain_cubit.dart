/// KOMPLAIN CUBIT - Business logic untuk komplain

import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/i_komplain_repository.dart';
import '../data/komplain_model.dart';
import 'komplain_state.dart';

class KomplainCubit extends Cubit<KomplainState> {
  KomplainCubit({required IKomplainRepository repository})
      : _repository = repository,
        super(const KomplainListInitial());

  final IKomplainRepository _repository;
  Komplain? _lastLoadedKomplain;

  // ─── LIST OPERATIONS ────────────────────────────────────────────────────

  Future<void> fetchKomplainList({
    int page = 1,
    int pageSize = 10,
    KomplainStatus? status,
    String? search,
  }) async {
    try {
      emit(const KomplainListLoading());

      final response = await _repository.getKomplainList(
        page: page,
        pageSize: pageSize,
        status: status,
        search: search,
      );

      if (response.data.isEmpty) {
        emit(const KomplainListEmpty());
      } else {
        emit(KomplainListLoaded(
          komplainList: response.data,
          total: response.total,
          currentPage: page,
          currentStatus: status,
          searchQuery: search ?? '',
        ));
      }
    } catch (e) {
      emit(KomplainListFailure(message: e.toString()));
    }
  }

  Future<void> searchKomplain(String query) async {
    final currentState = state;
    if (currentState is KomplainListLoaded) {
      await fetchKomplainList(
        page: 1,
        pageSize: 10,
        status: currentState.currentStatus,
        search: query.isEmpty ? null : query,
      );
    } else {
      await fetchKomplainList(search: query.isEmpty ? null : query);
    }
  }

  Future<void> filterByStatus(KomplainStatus? status) async {
    await fetchKomplainList(page: 1, pageSize: 10, status: status);
  }

  Future<void> loadNextPage() async {
    final currentState = state;
    if (currentState is KomplainListLoaded) {
      final nextPage = currentState.currentPage + 1;
      if ((nextPage - 1) * 10 < currentState.total) {
        await fetchKomplainList(
          page: nextPage,
          pageSize: 10,
          status: currentState.currentStatus,
          search: currentState.searchQuery.isEmpty
              ? null
              : currentState.searchQuery,
        );
      }
    }
  }

  // ─── DETAIL OPERATIONS ──────────────────────────────────────────────────

  Future<void> fetchKomplainDetail(String komplainId) async {
    try {
      emit(const KomplainDetailLoading());

      final komplain = await _repository.getKomplainDetail(komplainId);
      _lastLoadedKomplain = komplain;

      // PENTING: Selalu mulai dari step 1 (Detail) agar pengguna bisa
      // melihat detail komplainnya terlebih dahulu, terlepas dari statusnya.
      final int step = 1;

      emit(KomplainDetailLoaded(komplain: komplain, currentStep: step));
    } catch (e) {
      emit(KomplainDetailFailure(message: e.toString()));
    }
  }

  void updateStep(int step) {
    final currentState = state;
    if (currentState is KomplainDetailLoaded) {
      _lastLoadedKomplain = currentState.komplain;
      emit(KomplainDetailLoaded(
        komplain: currentState.komplain,
        currentStep: step,
      ));
    } else if (_lastLoadedKomplain != null) {
      emit(KomplainDetailLoaded(
        komplain: _lastLoadedKomplain!,
        currentStep: step,
      ));
    }
  }

  // ─── TINDAKAN OPERATIONS ────────────────────────────────────────────────

  Future<void> submitTindakan({
    required String komplainId,
    required String komentar,
    required String penjelasanTindakan,
    required String catatan,
  }) async {
    try {
      emit(const KomplainTindakanSubmitting());

      final request = TindakanRequest(
        komplainId: komplainId,
        komentar: komentar,
        penjelasanTindakan: penjelasanTindakan,
        catatan: catatan,
      );

      await _repository.submitTindakan(request);

      emit(const KomplainTindakanSuccess(
        message: 'Tindakan berhasil disimpan, lanjut ke upload bukti',
      ));
    } catch (e) {
      emit(KomplainTindakanFailure(message: e.toString()));
    }
  }

  // ─── RESOLVE OPERATIONS ─────────────────────────────────────────────────

  /// Submit penyelesaian komplain: kirim catatan + opsional foto bukti
  /// Transisi: IN_PROGRESS → PENDING_VERIFICATION
  Future<void> submitResolve({
    required String komplainId,
    required String notes,
    File? proofImage,
  }) async {
    try {
      emit(const KomplainUploadBuktiLoading(uploadProgress: 0));

      await _repository.submitResolve(
        komplainId: komplainId,
        notes: notes,
        proofImage: proofImage,
      );

      emit(const KomplainUploadBuktiSuccess(
        message: 'Komplain berhasil diselesaikan dan menunggu verifikasi admin.',
      ));
    } catch (e) {
      emit(KomplainUploadBuktiFailure(message: e.toString()));
    }
  }

  // ─── UPLOAD BUKTI OPERATIONS ────────────────────────────────────────────

  Future<void> uploadFotoBukti({
    required String komplainId,
    required List<File> files,
  }) async {
    try {
      emit(const KomplainUploadBuktiLoading(uploadProgress: 0));

      await _repository.uploadFotoBukti(
        komplainId: komplainId,
        files: files,
      );

      // Simulate progress
      for (var i = 0; i <= 10; i++) {
        await Future.delayed(const Duration(milliseconds: 50));
        emit(KomplainUploadBuktiLoading(uploadProgress: i / 10));
      }

      emit(const KomplainUploadBuktiSuccess(
        message: 'Foto bukti berhasil diunggah',
      ));
    } catch (e) {
      emit(KomplainUploadBuktiFailure(message: e.toString()));
    }
  }

  // ─── COMPLETION OPERATIONS ──────────────────────────────────────────────

  Future<void> completeKomplain(String komplainId) async {
    try {
      await _repository.markAsSelesai(komplainId);

      emit(const KomplainCompletionSuccess(
        message: 'Komplain berhasil diselesaikan!',
      ));

      // Refresh list
      await fetchKomplainList();
    } catch (e) {
      emit(KomplainDetailFailure(message: e.toString()));
    }
  }
}
