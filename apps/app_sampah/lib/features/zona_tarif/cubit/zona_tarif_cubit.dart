import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/i_zona_tarif_repository.dart';
import 'zona_tarif_state.dart';

class ZonaTarifCubit extends Cubit<ZonaTarifState> {
  ZonaTarifCubit({required IZonaTarifRepository repository})
      : _repository = repository,
        super(const ZonaTarifInitial());

  final IZonaTarifRepository _repository;

  Future<void> load() async {
    emit(const ZonaTarifLoading());
    try {
      final list = await _repository.getZonaTarif();
      emit(ZonaTarifLoaded(zonaList: list));
    } catch (e) {
      emit(ZonaTarifFailure(message: e.toString()));
    }
  }
}
