import 'zona_tarif_model.dart';

/// Interface untuk Zona Tarif Repository
/// Diimplementasikan oleh ZonaTarifRepository dan MockZonaTarifRepository
abstract class IZonaTarifRepository {
  Future<List<ZonaTarif>> getZonaTarif();
}
