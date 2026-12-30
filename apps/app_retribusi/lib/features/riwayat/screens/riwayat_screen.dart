import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../dashboard/models/tagihan_summary.dart';
import '../../tagihan_list/data/bill_repository.dart';

/// Layar riwayat pembayaran — timeline transaksi
class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RetribusiColors.surface,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            pinned: true,
            expandedHeight: 140,
            automaticallyImplyLeading: false,
            backgroundColor: RetribusiColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: ClipPath(
                clipper: _RiwayatWaveClipper(),
                child: Container(
                  decoration:
                      const BoxDecoration(gradient: RetribusiColors.heroGradient),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, kToolbarHeight + 8, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Riwayat',
                            style:
                                Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Histori tagihan & pembayaran',
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            title: const Text(
              'Riwayat',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              tabs: const [
                Tab(text: 'Pembayaran'),
                Tab(text: 'Tagihan'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _PembayaranList(),
            _TagihanRiwayatList(),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Riwayat Pembayaran
// ─────────────────────────────────────────────────────────────────────────────
class _PembayaranList extends StatefulWidget {
  @override
  State<_PembayaranList> createState() => _PembayaranListState();
}

class _PembayaranListState extends State<_PembayaranList> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final dio = ApiClient.instance(tokenStorage: TokenStorage());
      final resp = await dio.get('/payments/api/v1/payments',
          queryParameters: {'page': 1, 'per_page': 50});
      final raw = resp.data;
      final List<dynamic> list;
      if (raw is Map<String, dynamic>) {
        final data = raw['data'];
        list = data is List ? data : [];
      } else if (raw is List) {
        list = raw;
      } else {
        list = [];
      }
      if (mounted) {
        setState(() {
          _items = list.whereType<Map<String, dynamic>>().toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = e.toString(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null || _items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_long_outlined,
                  size: 48, color: RetribusiColors.textSecondary),
              const SizedBox(height: 12),
              const Text('Belum ada riwayat pembayaran',
                  style: TextStyle(color: RetribusiColors.textSecondary)),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: _items.length,
      itemBuilder: (context, i) => _PembayaranCard(data: _items[i]),
    );
  }
}

class _PembayaranCard extends StatelessWidget {
  const _PembayaranCard({required this.data});
  final Map<String, dynamic> data;

  String _fmt(dynamic amount) {
    final n = (amount as num?)?.toInt() ?? 0;
    final s = n.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
    return 'Rp $s';
  }

  String _fmtDate(dynamic raw) {
    if (raw == null) return '-';
    final dt = DateTime.tryParse(raw.toString())?.toLocal();
    if (dt == null) return raw.toString();
    const bulan = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${dt.day} ${bulan[dt.month]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final id = data['id']?.toString() ??
        data['reference_number']?.toString() ?? '-';
    final title = data['description']?.toString() ??
        data['title']?.toString() ??
        data['bill_number']?.toString() ?? 'Pembayaran';
    final nominal = _fmt(data['amount'] ?? data['total_amount']);
    final tanggal = _fmtDate(data['paid_at'] ?? data['created_at']);
    final metode = data['payment_method']?.toString() ??
        data['method']?.toString() ?? '-';
    final statusRaw = (data['status']?.toString() ?? '').toUpperCase();
    final berhasil = statusRaw == 'SUCCESS' || statusRaw == 'PAID' ||
        statusRaw == 'COMPLETED' || statusRaw == 'BERHASIL';
    final statusLabel = berhasil ? 'BERHASIL' : statusRaw.isEmpty ? 'BERHASIL' : statusRaw;
    final color = berhasil ? RetribusiColors.lunas : RetribusiColors.belumLunas;

    return SurfaceCard(
      onTap: () {},
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              berhasil
                  ? Icons.check_circle_outline_rounded
                  : Icons.error_outline_rounded,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '$tanggal • $metode',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  'No. $id',
                  style: const TextStyle(
                    fontSize: 11,
                    color: RetribusiColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                nominal,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
              ),
              const SizedBox(height: 6),
              StatusChip(
                label: statusLabel,
                color: color,
                icon: berhasil ? Icons.check : Icons.close,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Riwayat Tagihan (semua — termasuk yang sudah lunas)
// ─────────────────────────────────────────────────────────────────────────────
class _TagihanRiwayatList extends StatefulWidget {
  @override
  State<_TagihanRiwayatList> createState() => _TagihanRiwayatListState();
}

class _TagihanRiwayatListState extends State<_TagihanRiwayatList> {
  Map<String, List<TagihanItem>> _byMonth = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final raw = await BillRepository().getBills();
      final items = raw.map(TagihanItem.fromJson).toList()
        ..sort((a, b) => b.dueDate.compareTo(a.dueDate));
      final grouped = <String, List<TagihanItem>>{};
      const bulan = [
        '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      for (final item in items) {
        final key = '${bulan[item.dueDate.month]} ${item.dueDate.year}';
        grouped.putIfAbsent(key, () => []).add(item);
      }
      if (mounted) setState(() { _byMonth = grouped; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_byMonth.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_outlined,
                  size: 48, color: RetribusiColors.textSecondary),
              const SizedBox(height: 12),
              const Text('Belum ada riwayat tagihan',
                  style: TextStyle(color: RetribusiColors.textSecondary)),
            ],
          ),
        ),
      );
    }
    final months = _byMonth.keys.toList();
    return ListView.builder(
      padding: const EdgeInsets.only(top: 12, bottom: 24),
      itemCount: months.length,
      itemBuilder: (context, i) =>
          _MonthSection(month: months[i], items: _byMonth[months[i]]!),
    );
  }
}

class _MonthSection extends StatelessWidget {
  const _MonthSection({required this.month, required this.items});
  final String month;
  final List<TagihanItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: RetribusiColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                month,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
        ...items.map((item) {
          final isPaid = item.isPaid;
          final color =
              isPaid ? RetribusiColors.lunas : RetribusiColors.belumLunas;
          final statusLabel = isPaid ? 'LUNAS' : 'BELUM LUNAS';
          return SurfaceCard(
            onTap: () {},
            child: _RiwayatTagihanRow(
              label: item.title,
              nominal: item.formattedAmount,
              status: statusLabel,
              color: color,
            ),
          );
        }),
      ],
    );
  }
}

class _RiwayatTagihanRow extends StatelessWidget {
  const _RiwayatTagihanRow({
    required this.label,
    required this.nominal,
    required this.status,
    required this.color,
  });

  final String label;
  final String nominal;
  final String status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 13),
          ),
        ),
        Text(
          nominal,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
        ),
        const SizedBox(width: 10),
        StatusChip(label: status, color: color),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Wave Clipper
// ─────────────────────────────────────────────────────────────────────────────
class _RiwayatWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final h = size.height;
    final w = size.width;
    path.lineTo(0, h - 36);
    path.quadraticBezierTo(w * 0.25, h + 12, w * 0.5, h - 18);
    path.quadraticBezierTo(w * 0.75, h - 48, w, h - 24);
    path.lineTo(w, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
