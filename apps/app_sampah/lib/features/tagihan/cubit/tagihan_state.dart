/// TAGIHAN STATE - State classes untuk Tagihan Cubit

import 'package:equatable/equatable.dart';

import '../data/tagihan_model.dart';

abstract class TagihanState extends Equatable {
  const TagihanState();

  @override
  List<Object?> get props => [];
}

class TagihanInitial extends TagihanState {
  const TagihanInitial();
}

class TagihanLoading extends TagihanState {
  const TagihanLoading();
}

class TagihanLoaded extends TagihanState {
  const TagihanLoaded({
    required this.tagihanList,
    required this.total,
    required this.currentPage,
  });

  final List<Tagihan> tagihanList;
  final int total;
  final int currentPage;

  @override
  List<Object?> get props => [tagihanList, total, currentPage];
}

class TagihanFailure extends TagihanState {
  const TagihanFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

class TagihanEmpty extends TagihanState {
  const TagihanEmpty();
}
