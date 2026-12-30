import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../router/app_router.dart';
import '../models/perjanjian_model.dart';
import '../repositories/perjanjian_repository.dart';

/// Layar daftar perjanjian sewa aset milik masyarakat yang login.
/// Route: /sewa-aset/perjanjian
class PerjanjianListScreen extends StatefulWidget {
  const PerjanjianListScreen({super.key});

  @override
  State<PerjanjianListScreen> createState() => _PerjanjianListScreenState();
}

class _PerjanjianListScreenState extends State<PerjanjianListScreen> {
  final _repo = PerjanjianRepository();

  List<PerjanjianModel> _items = [];
  bool _isLoading = true;
  String? _error;
  String? _selectedStatus;

  static const _statusFilters = [
    (label: 'Semua', value: null),
    (label: 'Aktif', value: 'active'),
    (label: 'Menunggu Ratifikasi', value: 'pending_ratification'),
    (label: 'Dihentikan', value: 'terminated'),
    (label: 'Kedaluwarsa', value: 'expired'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await _repo.getMyAgreements(status: _selectedStatus);
      if (mounted) setState(() => _items = result.items);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: RefreshIndicator(
          onRefresh: _load,
          color: RetribusiColors.primary,
          child: CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(child: const SizedBox(height: 16)),
              if (_isLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(
                        color: RetribusiColors.primary),
                  ),
                )
              else if (_error != null)
                SliverFillRemaining(child: _ErrorView(error: _error!, onRetry: _load))
              else if (_items.isEmpty)
                SliverFillRemaining(child: _EmptyView(status: _selectedStatus))
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  sliver: SliverList.separated(
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _PerjanjianCard(item: _items[i]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 175,
      pinned: true,
      stretch: true,
      backgroundColor: RetribusiColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Container(
          decoration: const BoxDecoration(
            gradient: RetribusiColors.heroGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, kToolbarHeight + 8, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Perjanjian Sewa',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Daftar perjanjian aset daerah Anda',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  _FilterChips(
                    filters: _statusFilters,
                    selected: _selectedStatus,
                    onSelected: (val) {
                      setState(() => _selectedStatus = val);
                      _load();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      title: const Text(
        'Perjanjian Sewa',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filter chips
// ─────────────────────────────────────────────────────────────────────────────
class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.filters,
    required this.selected,
    required this.onSelected,
  });

  final List<({String label, String? value})> filters;
  final String? selected;
  final void Function(String?) onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final isSelected = f.value == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelected(f.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withAlpha(40),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withAlpha(80),
                  ),
                ),
                child: Text(
                  f.label,
                  style: TextStyle(
                    color: isSelected
                        ? RetribusiColors.primary
                        : Colors.white,
                    fontSize: 12,
                    fontWeight: isSelected
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card perjanjian
// ─────────────────────────────────────────────────────────────────────────────
class _PerjanjianCard extends StatelessWidget {
  const _PerjanjianCard({required this.item});
  final PerjanjianModel item;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: nomor perjanjian + status chip ──────────────────────
          Row(
            children: [
              Expanded(
                child: Text(
                  item.agreementNumber,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: RetribusiColors.textPrimary,
                  ),
                ),
              ),
              _StatusChip(status: item.status),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(color: Color(0xFFF3F4F6), height: 1),
          const SizedBox(height: 10),

          // ── Nama aset ───────────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.domain_rounded,
                  size: 14, color: RetribusiColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: RetribusiColors.textPrimary,
                      ),
                    ),
                    if (item.assetCode != null)
                      Text(
                        item.assetCode!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: RetribusiColors.textSecondary,
                        ),
                      ),
                    if (item.assetAddress != null)
                      Text(
                        item.assetAddress!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: RetribusiColors.textSecondary,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Info grid ───────────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _InfoItem(
                  label: 'Mulai',
                  value: item.startDateFormatted,
                  icon: Icons.calendar_today_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InfoItem(
                  label: 'Berakhir',
                  value: item.endDateFormatted,
                  icon: Icons.event_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _InfoItem(
                  label: 'Durasi',
                  value: item.durationLabel,
                  icon: Icons.timer_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InfoItem(
                  label: 'Biaya / Tahun',
                  value: item.annualFeeFormatted,
                  icon: Icons.monetization_on_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFF3F4F6), height: 1),
          const SizedBox(height: 8),
          Builder(
            builder: (ctx) => GestureDetector(
              onTap: () => Navigator.of(ctx).pushNamed(
                AppRouter.sewaAsetPerjanjianDetail,
                arguments: item,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Lihat Detail',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: RetribusiColors.primary,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_ios_rounded,
                      size: 11, color: RetribusiColors.primary),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 12, color: RetribusiColors.textSecondary),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: RetribusiColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: RetribusiColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status chip
// ─────────────────────────────────────────────────────────────────────────────
class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      'active' => (
          'Aktif',
          const Color(0xFFDCFCE7),
          const Color(0xFF16A34A)
        ),
      'pending_ratification' => (
          'Menunggu Ratifikasi',
          const Color(0xFFFFF7ED),
          const Color(0xFFEA580C)
        ),
      'terminated' => (
          'Dihentikan',
          const Color(0xFFFEF2F2),
          const Color(0xFFDC2626)
        ),
      'expired' => (
          'Kedaluwarsa',
          const Color(0xFFF3F4F6),
          const Color(0xFF6B7280)
        ),
      _ => (status, const Color(0xFFF3F4F6), const Color(0xFF6B7280)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty & Error views
// ─────────────────────────────────────────────────────────────────────────────
class _EmptyView extends StatelessWidget {
  const _EmptyView({this.status});
  final String? status;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.handshake_outlined,
              size: 64,
              color: RetribusiColors.textSecondary.withAlpha(80),
            ),
            const SizedBox(height: 16),
            Text(
              status != null
                  ? 'Tidak ada perjanjian dengan status ini.'
                  : 'Belum ada perjanjian sewa.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: RetribusiColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});
  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: RetribusiColors.jatuhTempo),
            const SizedBox(height: 12),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: RetribusiColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: RetribusiColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
