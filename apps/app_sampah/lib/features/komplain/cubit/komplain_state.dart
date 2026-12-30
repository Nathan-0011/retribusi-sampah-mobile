/// KOMPLAIN STATE - State classes untuk Komplain Cubit

import 'package:equatable/equatable.dart';

import '../data/komplain_model.dart';

abstract class KomplainState extends Equatable {
  const KomplainState();

  @override
  List<Object?> get props => [];
}

// ─── LIST STATES ──────────────────────────────────────────────────────────

class KomplainListInitial extends KomplainState {
  const KomplainListInitial();
}

class KomplainListLoading extends KomplainState {
  const KomplainListLoading();
}

class KomplainListLoaded extends KomplainState {
  const KomplainListLoaded({
    required this.komplainList,
    required this.total,
    required this.currentPage,
    required this.currentStatus,
    required this.searchQuery,
  });

  final List<Komplain> komplainList;
  final int total;
  final int currentPage;
  final KomplainStatus? currentStatus;
  final String searchQuery;

  @override
  List<Object?> get props =>
      [komplainList, total, currentPage, currentStatus, searchQuery];
}

class KomplainListFailure extends KomplainState {
  const KomplainListFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

class KomplainListEmpty extends KomplainState {
  const KomplainListEmpty();
}

// ─── DETAIL STATES ───────────────────────────────────────────────────────

class KomplainDetailLoading extends KomplainState {
  const KomplainDetailLoading();
}

class KomplainDetailLoaded extends KomplainState {
  const KomplainDetailLoaded({
    required this.komplain,
    required this.currentStep,
  });

  final Komplain komplain;
  final int currentStep; // 1: Detail, 2: Tindakan, 3: Bukti

  @override
  List<Object?> get props => [komplain, currentStep];
}

class KomplainDetailFailure extends KomplainState {
  const KomplainDetailFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

// ─── TINDAKAN STATES ──────────────────────────────────────────────────────

class KomplainTindakanSubmitting extends KomplainState {
  const KomplainTindakanSubmitting();
}

class KomplainTindakanSuccess extends KomplainState {
  const KomplainTindakanSuccess({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

class KomplainTindakanFailure extends KomplainState {
  const KomplainTindakanFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

// ─── UPLOAD BUKTI STATES ──────────────────────────────────────────────────

class KomplainUploadBuktiInitial extends KomplainState {
  const KomplainUploadBuktiInitial();
}

class KomplainUploadBuktiLoading extends KomplainState {
  const KomplainUploadBuktiLoading({this.uploadProgress = 0});

  final double uploadProgress; // 0.0 - 1.0

  @override
  List<Object?> get props => [uploadProgress];
}

class KomplainUploadBuktiSuccess extends KomplainState {
  const KomplainUploadBuktiSuccess({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

class KomplainUploadBuktiFailure extends KomplainState {
  const KomplainUploadBuktiFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

// ─── COMPLETION STATE ────────────────────────────────────────────────────

class KomplainCompletionSuccess extends KomplainState {
  const KomplainCompletionSuccess({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
