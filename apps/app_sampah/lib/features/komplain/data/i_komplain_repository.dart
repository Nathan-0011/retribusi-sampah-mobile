/// KOMPLAIN REPOSITORY INTERFACE
///
/// Contract untuk repository pattern komplain operations

import 'dart:io';

import 'komplain_model.dart';

abstract class IKomplainRepository {
  /// Get list of komplain dengan pagination & filter
  Future<KomplainListResponse> getKomplainList({
    required int page,
    required int pageSize,
    KomplainStatus? status,
    String? search,
  });

  /// Get detail komplain by ID
  Future<Komplain> getKomplainDetail(String komplainId);

  /// Submit tindakan/action untuk komplain
  Future<void> submitTindakan(TindakanRequest request);

  /// Upload foto bukti for komplain
  Future<void> uploadFotoBukti({
    required String komplainId,
    required List<File> files,
  });

  /// Mark komplain as selesai
  Future<void> markAsSelesai(String komplainId);

  /// Submit resolve: IN_PROGRESS → PENDING_VERIFICATION
  /// Mengirim catatan + opsional foto bukti sekaligus via endpoint /resolve
  Future<void> submitResolve({
    required String komplainId,
    required String notes,
    File? proofImage,
  });
}
