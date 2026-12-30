import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/surface_card.dart';
import '../models/permohonan_model.dart';
import '../repositories/permohonan_repository.dart';

/// Layar daftar permohonan sewa aset milik masyarakat yang login.
/// Route: /sewa-aset/permohonan
class PermohonanListScreen extends StatefulWidget {
  const PermohonanListScreen({super.key});

  @override
  State<PermohonanListScreen> createState() => _PermohonanListScreenState();
}

class _PermohonanListScreenState extends State<PermohonanListScreen> {
  final _repo = PermohonanRepository();

  List<PermohonanModel> _items = [];
  bool _isLoading = true;
  String? _error;
  String? _selectedStatus; // null = semua

  static const _statusFilters = [
    (label: 'Semua', value: null),
    (label: 'Draft', value: 'draft'),
    (label: 'Diajukan', value: 'submitted'),
    (label: 'Proses', value: 'approved_kasubbid'),
    (label: 'Disetujui', value: 'approved'),
    (label: 'Ditolak', value: 'rejected'),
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
      final result = await _repo.getMyApplications(status: _selectedStatus);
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
        body: NestedScrollView(
          headerSliverBuilder: (_, __) => [_buildAppBar()],
          body: RefreshIndicator(
            color: RetribusiColors.primary,
            onRefresh: _load,
            child: _buildBody(),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            final created = await Navigator.of(context)
                .pushNamed('/sewa-aset/permohonan/baru');
            if (created == true) _load();
          },
          backgroundColor: RetribusiColors.primary,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text(
            'Ajukan Baru',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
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
                    'Permohonan Sewa',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Pengajuan sewa aset daerah Anda',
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
        'Permohonan Sewa',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: RetribusiColors.primary),
      );
    }

    if (_error != null) {
      return _ErrorState(message: _error!, onRetry: _load);
    }

    if (_items.isEmpty) {
      return _EmptyState(
        onTap: () async {
          final created = await Navigator.of(context)
              .pushNamed('/sewa-aset/permohonan/baru');
          if (created == true) _load();
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 100),
      itemCount: _items.length,
      itemBuilder: (_, i) => _PermohonanCard(
        item: _items[i],
        onTap: () async {
          final changed = await Navigator.of(context).pushNamed(
            '/sewa-aset/permohonan/detail',
            arguments: _items[i],
          );
          if (changed == true) _load();
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filter Chips (horizontal scroll)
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
          final isActive = f.value == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelected(f.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isActive ? Colors.white : Colors.white.withAlpha(35),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive
                        ? Colors.white
                        : Colors.white.withAlpha(80),
                  ),
                ),
                child: Text(
                  f.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isActive
                        ? RetribusiColors.primary
                        : Colors.white,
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
// Permohonan Card
// ─────────────────────────────────────────────────────────────────────────────

class _PermohonanCard extends StatelessWidget {
  const _PermohonanCard({required this.item, required this.onTap});

  final PermohonanModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(item.status);

    return SurfaceCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status bar kiri
          Container(
            width: 4,
            height: 70,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          // Konten tengah
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.noSurat,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: RetribusiColors.textPrimary,
                        ),
                      ),
                    ),
                    _StatusBadge(status: item.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Aset #${item.assetId}  •  ${item.applicationTypeLabel}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: RetribusiColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded,
                        size: 12, color: RetribusiColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      item.durationLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: RetribusiColors.textSecondary,
                      ),
                    ),
                    if (item.purposeName != null) ...[
                      const SizedBox(width: 12),
                      const Icon(Icons.category_rounded,
                          size: 12, color: RetribusiColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        item.purposeName!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: RetribusiColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded,
              color: RetribusiColors.textSecondary),
        ],
      ),
    );
  }

  static Color _statusColor(String status) {
    switch (status) {
      case 'draft':
        return const Color(0xFF6B7280);
      case 'submitted':
        return const Color(0xFF2563EB);
      case 'approved_kasubbid':
      case 'approved_kabid':
        return const Color(0xFFF59E0B);
      case 'approved':
        return const Color(0xFF16A34A);
      case 'rejected':
        return RetribusiColors.primary;
      case 'cancelled':
        return const Color(0xFF9CA3AF);
      default:
        return const Color(0xFF6B7280);
    }
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      'draft' => (
          'Draft',
          const Color(0xFFF3F4F6),
          const Color(0xFF6B7280),
        ),
      'submitted' => (
          'Diajukan',
          const Color(0xFFEFF6FF),
          const Color(0xFF2563EB),
        ),
      'approved_kasubbid' => (
          'Proses',
          const Color(0xFFFFFBEB),
          const Color(0xFFF59E0B),
        ),
      'approved_kabid' => (
          'Proses',
          const Color(0xFFFFFBEB),
          const Color(0xFFF59E0B),
        ),
      'approved' => (
          'Disetujui',
          const Color(0xFFF0FDF4),
          const Color(0xFF16A34A),
        ),
      'rejected' => (
          'Ditolak',
          const Color(0xFFFFF1F2),
          RetribusiColors.primary,
        ),
      'cancelled' => (
          'Dibatalkan',
          const Color(0xFFF9FAFB),
          const Color(0xFF9CA3AF),
        ),
      _ => (status, const Color(0xFFF3F4F6), const Color(0xFF6B7280)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
// Empty & Error States
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: RetribusiColors.primary.withAlpha(15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.assignment_outlined,
                size: 48,
                color: RetribusiColors.primary.withAlpha(180),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Belum ada permohonan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: RetribusiColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ajukan permohonan sewa aset daerah\nuntuk mulai proses pengajuan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: RetribusiColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: RetribusiColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ajukan Sekarang',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded,
                size: 40, color: RetribusiColors.textSecondary),
            const SizedBox(height: 16),
            const Text(
              'Gagal memuat data',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: RetribusiColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 12, color: RetribusiColors.textSecondary),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded,
                  color: RetribusiColors.primary),
              label: const Text('Coba Lagi',
                  style: TextStyle(color: RetribusiColors.primary)),
            ),
          ],
        ),
      ),
    );
  }
}
