import 'package:equatable/equatable.dart';

import '../data/zona_tarif_model.dart';

abstract class ZonaTarifState extends Equatable {
  const ZonaTarifState();

  @override
  List<Object?> get props => [];
}

class ZonaTarifInitial extends ZonaTarifState {
  const ZonaTarifInitial();
}

class ZonaTarifLoading extends ZonaTarifState {
  const ZonaTarifLoading();
}

class ZonaTarifLoaded extends ZonaTarifState {
  const ZonaTarifLoaded({required this.zonaList});

  final List<ZonaTarif> zonaList;

  @override
  List<Object?> get props => [zonaList];
}

class ZonaTarifFailure extends ZonaTarifState {
  const ZonaTarifFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
