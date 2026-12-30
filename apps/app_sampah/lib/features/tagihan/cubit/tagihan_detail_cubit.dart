import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../data/i_tagihan_repository.dart';
import '../data/tagihan_model.dart';

abstract class TagihanDetailState extends Equatable {
  const TagihanDetailState();

  @override
  List<Object?> get props => [];
}

class TagihanDetailInitial extends TagihanDetailState {
  const TagihanDetailInitial();
}

class TagihanDetailLoading extends TagihanDetailState {
  const TagihanDetailLoading();
}

class TagihanDetailLoaded extends TagihanDetailState {
  const TagihanDetailLoaded(this.tagihan, {this.taxpayerName, this.taxpayerNik});
  final Tagihan tagihan;
  final String? taxpayerName;
  final String? taxpayerNik;

  @override
  List<Object?> get props => [tagihan, taxpayerName, taxpayerNik];
}

class TagihanDetailFailure extends TagihanDetailState {
  const TagihanDetailFailure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class TagihanDetailCubit extends Cubit<TagihanDetailState> {
  TagihanDetailCubit({required ITagihanRepository repository})
      : _repository = repository,
        super(const TagihanDetailInitial());
  final ITagihanRepository _repository;

  Future<void> fetchTagihanDetail(int id) async {
    emit(const TagihanDetailLoading());
    try {
      final tagihan = await _repository.getTagihanDetail(id);
      String? taxpayerName;
      String? taxpayerNik;
      if (tagihan.taxpayerId != null) {
        final results = await Future.wait([
          _repository.getTaxpayerName(tagihan.taxpayerId!),
          _repository.getTaxpayerNik(tagihan.taxpayerId!),
        ]);
        taxpayerName = results[0];
        taxpayerNik = results[1];
      }
      // Fallback to model-level NIK if API didn't return one
      taxpayerNik ??= tagihan.taxpayerNik;
      emit(TagihanDetailLoaded(tagihan, taxpayerName: taxpayerName, taxpayerNik: taxpayerNik));
    } catch (e) {
      emit(TagihanDetailFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
