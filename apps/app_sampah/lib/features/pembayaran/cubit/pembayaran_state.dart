/// PEMBAYARAN STATE

import 'package:equatable/equatable.dart';

abstract class PembayaranState extends Equatable {
  const PembayaranState();

  @override
  List<Object?> get props => [];
}

class PembayaranInitial extends PembayaranState {
  const PembayaranInitial();
}

class PembayaranLoading extends PembayaranState {
  const PembayaranLoading();
}

class PembayaranProcessing extends PembayaranState {
  const PembayaranProcessing();
}

class BuktiUploading extends PembayaranState {
  const BuktiUploading();
}

class BuktiUploadSuccess extends PembayaranState {
  const BuktiUploadSuccess({
    required this.uploadId,
    required this.fileName,
  });

  final String uploadId;
  final String fileName;

  @override
  List<Object?> get props => [uploadId, fileName];
}

class PembayaranSuccess extends PembayaranState {
  const PembayaranSuccess({
    required this.referenceNumber,
    required this.amount,
  });

  final String referenceNumber;
  final double amount;

  @override
  List<Object?> get props => [referenceNumber, amount];
}

class PembayaranFailure extends PembayaranState {
  const PembayaranFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
