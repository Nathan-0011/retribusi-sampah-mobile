import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/notification_model.dart';
import '../repositories/notification_repository.dart';

/// Halaman daftar notifikasi user.
/// Route: /notifikasi
class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  final _repo = NotificationRepository();

  List<NotificationModel> _items = [];
  bool _isLoading = true;
  String? _error;
  bool _isMarkingAll = false;

  static const _accent = Color(0xFF1A56DB);
  static const _gradientStart = Color(0xFF1E3A8A);
  static const _gradientEnd = Color(0xFF3B82F6);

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
      final result = await _repo.getMyNotifications(limit: 50);
      if (mounted) {
        setState(() {
          _items = result.items;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _markRead(NotificationModel notif) async {
    if (notif.isRead) return;
    try {
      await _repo.markRead(notif.id);
      setState(() {
        _items = [
          for (final n in _items)
            if (n.id == notif.id)
              n.copyWith(status: 'read', readAt: DateTime.now())
            else
              n,
        ];
      });
    } catch (_) {
      // Tidak kritis — diabaikan
    }
  }

  Future<void> _markAllRead() async {
    if (!_items.any((n) => !n.isRead)) return;
    setState(() => _isMarkingAll = true);
    try {
      await _repo.markAllRead();
      final now = DateTime.now();
      setState(() {
        _items = _items
            .map((n) =>
                n.isRead ? n : n.copyWith(status: 'read', readAt: now))
            .toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menandai semua: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isMarkingAll = false);
    }
  }

  int get _unreadCount => _items.where((n) => !n.isRead).length;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F5F9),
        body: RefreshIndicator(
          onRefresh: _load,
          color: _accent,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              _buildAppBar(),
              if (_isLoading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                SliverFillRemaining(child: _buildError())
              else if (_items.isEmpty)
                SliverFillRemaining(child: _buildEmpty())
              else ...[  
                SliverToBoxAdapter(child: _buildSummaryBar()),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _NotifCard(
                        notif: _items[i],
                        onTap: () => _markRead(_items[i]),
                      ),
                      childCount: _items.length,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 120,
      backgroundColor: _gradientStart,
      foregroundColor: Colors.white,
      elevation: 0,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding:
            const EdgeInsetsDirectional.fromSTEB(56, 0, 16, 14),
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_gradientStart, _accent, _gradientEnd],
            ),
          ),
          child: SafeArea(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Notifikasi',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _unreadCount > 0
                          ? '$_unreadCount pesan belum dibaca'
                          : 'Semua pesan sudah dibaca',
                      style: TextStyle(
                        color: Colors.white.withAlpha(190),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      actions: [
        if (!_isLoading && _unreadCount > 0)
          _isMarkingAll
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  ),
                )
              : TextButton(
                  onPressed: _markAllRead,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text(
                    'Baca Semua',
                    style:
                        TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
        const SizedBox(width: 4),
      ],
    );
  }

  /// Bar ringkasan di bawah AppBar
  Widget _buildSummaryBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          _SummaryChip(
            label: 'Total',
            count: _items.length,
            color: const Color(0xFF64748B),
          ),
          if (_unreadCount > 0) ...[  
            const SizedBox(width: 16),
            _SummaryChip(
              label: 'Belum dibaca',
              count: _unreadCount,
              color: _accent,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _accent.withAlpha(15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.notifications_none_rounded,
                  size: 40, color: _accent.withAlpha(130)),
            ),
            const SizedBox(height: 20),
            const Text(
              'Belum ada notifikasi',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Color(0xFF1A202C)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Notifikasi tagihan, pembayaran,\ndan permohonan akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF718096)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 52, color: Colors.grey[350]),
            const SizedBox(height: 16),
            const Text(
              'Gagal memuat notifikasi',
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: Color(0xFF374151)),
            ),
            const SizedBox(height: 6),
            const Text(
              'Periksa koneksi internet Anda\nlalu coba lagi.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF718096)),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
              style: FilledButton.styleFrom(backgroundColor: _accent),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Chip ringkasan (total / belum dibaca)
// ─────────────────────────────────────────────────────────────────────────────
class _SummaryChip extends StatelessWidget {
  const _SummaryChip(
      {required this.label, required this.count, required this.color});

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: color.withAlpha(20),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: color),
          ),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card per notifikasi
// ─────────────────────────────────────────────────────────────────────────────
class _NotifCard extends StatelessWidget {
  const _NotifCard({required this.notif, required this.onTap});

  final NotificationModel notif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: notif.isRead ? Colors.white : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: notif.isRead
                    ? const Color(0xFFE2E8F0)
                    : const Color(0xFF93C5FD),
                width: notif.isRead ? 1 : 1.5,
              ),
            ),
            child: Stack(
              children: [
                // Konten utama
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    notif.isRead ? 14 : 18,
                    12,
                    14,
                    12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ikon event
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: notif.iconColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(notif.icon,
                            color: notif.iconColor, size: 22),
                      ),
                      const SizedBox(width: 12),
                      // Teks konten
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Baris judul + waktu
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    notif.title?.isNotEmpty == true
                                        ? notif.title!
                                        : notif.eventLabel,
                                    style: TextStyle(
                                      fontWeight: notif.isRead
                                          ? FontWeight.w600
                                          : FontWeight.w700,
                                      fontSize: 13.5,
                                      color: const Color(0xFF111827),
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Padding(
                                  padding: const EdgeInsets.only(top: 1),
                                  child: Text(
                                    _timeAgo(notif.createdAt),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            // Isi notifikasi
                            Text(
                              notif.body,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: notif.isRead
                                    ? const Color(0xFF718096)
                                    : const Color(0xFF374151),
                                height: 1.45,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 7),
                            // Label event type
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: notif.iconColor.withAlpha(18),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                notif.eventLabel,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: notif.iconColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Left accent bar — ditaruh via Stack agar tidak butuh
                // height constraint pada outer Row
                if (!notif.isRead)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 4,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1A56DB),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(13),
                          bottomLeft: Radius.circular(13),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m lalu';
    if (diff.inHours < 24) return '${diff.inHours}j lalu';
    if (diff.inDays < 7) return '${diff.inDays}h lalu';
    const m = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
    return '${dt.day} ${m[dt.month - 1]}';
  }
}
