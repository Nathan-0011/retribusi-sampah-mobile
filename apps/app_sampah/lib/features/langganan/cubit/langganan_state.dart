import 'package:equatable/equatable.dart';

import '../data/langganan_model.dart';

abstract class LanggananState extends Equatable {
  const LanggananState();

  @override
  List<Object?> get props => [];
}

class LanggananInitial extends LanggananState {
  const LanggananInitial();
}

class LanggananLoading extends LanggananState {
  const LanggananLoading();
}

class LanggananLoaded extends LanggananState {
  const LanggananLoaded({
    required this.items,
    required this.total,
    required this.page,
    this.statusFilter,
    this.hasMore = false,
  });

  final List<LanggananModel> items;
  final int total;
  final int page;
  final LanggananStatus? statusFilter;
  final bool hasMore;

  @override
  List<Object?> get props => [items, total, page, statusFilter, hasMore];
}

class LanggananEmpty extends LanggananState {
  const LanggananEmpty();
}

class LanggananFailure extends LanggananState {
  const LanggananFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
