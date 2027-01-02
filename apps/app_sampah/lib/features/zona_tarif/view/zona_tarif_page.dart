import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../cubit/zona_tarif_cubit.dart';
import '../cubit/zona_tarif_state.dart';
import '../data/zona_tarif_model.dart';
import '../widgets/zona_tarif_card.dart';

class ZonaTarifPage extends StatefulWidget {
  const ZonaTarifPage({super.key});

  @override
  State<ZonaTarifPage> createState() => _ZonaTarifPageState();
}

class _ZonaTarifPageState extends State<ZonaTarifPage> {
  final TextEditingController _searchController = TextEditingController();
  String _category = 'Semua';
  String _query = '';

  static const _categories = ['Semua', 'Rumah Tangga', 'Usaha', 'Institusi'];

  @override
  void initState() {
    super.initState();
    context.read<ZonaTarifCubit>().load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppShell(
        currentIndex: 0,
        child: Scaffold(
          backgroundColor: AppColors.grabSurface,
          appBar: AppBar(
            backgroundColor: AppColors.grabGreen,
            foregroundColor: Colors.white,
            title: const Text('Zona Tarif Sampah'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => context.go(AppRoutes.home),
            ),
          ),
          body: BlocBuilder<ZonaTarifCubit, ZonaTarifState>(
            builder: (context, state) {
              if (state is ZonaTarifLoading || state is ZonaTarifInitial) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.grabGreen),
                );
              }
              if (state is ZonaTarifFailure) {
                return _MessageView(
                  message: state.message,
                  onRetry: context.read<ZonaTarifCubit>().load,
                );
              }
              if (state is! ZonaTarifLoaded) return const SizedBox.shrink();

              final items = _filteredItems(state.zonaList);
              return RefreshIndicator(
                color: AppColors.grabGreen,
                onRefresh: context.read<ZonaTarifCubit>().load,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) =>
                              setState(() => _query = value.trim()),
                          decoration: InputDecoration(
                            hintText: 'Cari nama atau kode zona...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 48,
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          children: _categories.map((category) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(category),
                                selected: _category == category,
                                onSelected: (_) =>
                                    setState(() => _category = category),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    if (items.isEmpty)
                      const SliverFillRemaining(
                        child:
                            Center(child: Text('Zona tarif tidak ditemukan')),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.all(16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final zona = items[index];
                              return ZonaTarifCard(
                                zona: zona,
                                onTap: () => _showDetails(context, zona),
                              );
                            },
                            childCount: items.length,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      );

  List<ZonaTarif> _filteredItems(List<ZonaTarif> zones) {
    return zones.where((zone) {
      final code = zone.code.toUpperCase();
      final matchesCategory = switch (_category) {
        'Rumah Tangga' => code.startsWith('RT'),
        'Usaha' => code.startsWith('U'),
        'Institusi' => code.startsWith('I') || code.startsWith('K'),
        _ => true,
      };
      final query = _query.toLowerCase();
      final matchesQuery = zone.namaZona.toLowerCase().contains(query) ||
          zone.code.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _showDetails(BuildContext context, ZonaTarif zona) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                zona.namaZona,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text('Kode: ${zona.code}'),
              const SizedBox(height: 8),
              Text('Tarif per bulan: ${formatter.format(zona.tarifPerBulan)}'),
              if (zona.keterangan.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(zona.keterangan),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  color: Colors.redAccent, size: 48),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
}
