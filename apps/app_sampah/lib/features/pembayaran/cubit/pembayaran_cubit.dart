/// PEMBAYARAN CUBIT

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/i_pembayaran_repository.dart';
import '../data/i_bukti_pembayaran_repository.dart';
import 'pembayaran_state.dart';

class PembayaranCubit extends Cubit<PembayaranState> {
  PembayaranCubit({
    required this.pembayaranRepository,
    required this.buktiRepository,
  }) : super(const PembayaranInitial());

  final IPembayaranRepository pembayaranRepository;
  final IBuktiPembayaranRepository buktiRepository;

  /// Process pembayaran untuk tagihan dengan validasi ke backend
  ///
  /// Parameters:
  /// - [tagihanId] - ID tagihan yang dibayar
  /// - [amount] - Jumlah yang dibayar
  /// - [paymentMethod] - Metode pembayaran (cash)
  /// - [notes] - Catatan tambahan (opsional)
  Future<void> processPembayaran({
    required String tagihanId,
    required double amount,
    required String paymentMethod,
    String? notes,
  }) async {
    emit(const PembayaranProcessing());

    try {
      // Call API backend untuk validasi pembayaran
      final result = await pembayaranRepository.validateCashPayment(
        tagihanId: tagihanId,
        amount: amount,
        paymentMethod: paymentMethod,
      );

      // Success! Emit dengan reference number dari backend
      emit(PembayaranSuccess(
        referenceNumber: result.referenceNumber,
        amount: result.amount,
      ));
    } catch (e) {
      emit(PembayaranFailure(
        message: e.toString(),
      ));
    }
  }

  /// Upload bukti pembayaran (foto/screenshot)
  Future<void> uploadBuktiPembayaran({
    required String tagihanId,
    required String filePath,
    required String fileName,
  }) async {
    emit(const BuktiUploading());

    try {
      final uploadId = await buktiRepository.uploadBukti(
        tagihanId: tagihanId,
        filePath: filePath,
        fileName: fileName,
      );

      emit(BuktiUploadSuccess(
        uploadId: uploadId,
        fileName: fileName,
      ));
    } catch (e) {
      emit(PembayaranFailure(
        message: e.toString(),
      ));
    }
  }

  /// Reset state ke initial
  void reset() {
    emit(const PembayaranInitial());
  }
}
