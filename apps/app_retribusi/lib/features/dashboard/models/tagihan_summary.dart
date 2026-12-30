class MyBillsResult {
  const MyBillsResult({required this.bills, this.taxpayerId});
  final List<TagihanItem> bills;
  final String? taxpayerId;
}

class TaxpayerProfile {
  const TaxpayerProfile({
    required this.id,
    required this.fullName,
    required this.taxIdentificationNumber,
  });

  final String id;
  final String fullName;
  final String taxIdentificationNumber;

  factory TaxpayerProfile.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    return TaxpayerProfile(
      id: data['id']?.toString() ?? '',
      fullName: data['full_name'] as String? ?? data['name'] as String? ?? '',
      taxIdentificationNumber:
          data['tax_identification_number'] as String? ?? '',
    );
  }
}

enum TagihanStatus { unpaid, overdue, paid }

class TagihanItem {
  const TagihanItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.amount,
    required this.status,
    required this.dueDate,
  });

  final String id;
  final String title;
  final String description;
  final String category; // 'PASAR' | 'ASET' | 'SAMPAH' | 'LAINNYA'
  final int amount;
  final TagihanStatus status;
  final DateTime dueDate;

  factory TagihanItem.fromJson(Map<String, dynamic> json) {
    final statusRaw = (json['status']?.toString() ?? '').toUpperCase();
    final status = switch (statusRaw) {
      'PAID' || 'LUNAS' => TagihanStatus.paid,
      'OVERDUE' || 'JATUH_TEMPO' => TagihanStatus.overdue,
      'PARTIAL' => TagihanStatus.unpaid,
      'VOID' => TagihanStatus.unpaid,
      _ => TagihanStatus.unpaid,
    };

    final categoryRaw = (json['category']?.toString() ??
            json['type']?.toString() ??
            json['source_type']?.toString() ??
            'LAINNYA')
        .toUpperCase();
    final category = switch (categoryRaw) {
      'PASAR' || 'TRADITIONAL' => 'PASAR',
      'ASET' || 'SEWA_ASET' || 'SEWA ASET' || 'RENTAL' => 'ASET',
      'SAMPAH' || 'GARBAGE' => 'SAMPAH',
      _ => 'LAINNYA',
    };

    final dueDateRaw =
        json['due_date'] as String? ?? json['dueDate'] as String?;
    final dueDate = dueDateRaw != null
        ? DateTime.tryParse(dueDateRaw) ?? DateTime.now()
        : DateTime.now();

    final description = json['description']?.toString() ??
        json['subtitle']?.toString() ??
        json['source_id']?.toString() ??
        (json['period']?.toString() ?? '');

    final amount = (json['amount'] as num?)?.toInt() ??
        (json['total_amount'] as num?)?.toInt() ??
        (json['principal_amount'] as num?)?.toInt() ??
        0;

    final title = json['title']?.toString() ??
        json['bill_number']?.toString() ??
        json['name']?.toString() ??
        'Tagihan';

    return TagihanItem(
      id: json['id']?.toString() ?? '',
      title: title,
      description: description,
      category: category,
      amount: amount,
      status: status,
      dueDate: dueDate,
    );
  }

  bool get isOverdue => status == TagihanStatus.overdue;
  bool get isPaid => status == TagihanStatus.paid;

  String get formattedAmount => 'Rp ${_formatNumber(amount)}';

  String get dueDateLabel {
    if (isOverdue) return 'Lewat jatuh tempo';
    final d = dueDate;
    final bulan = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ][d.month];
    return 'Jatuh tempo: ${d.day} $bulan ${d.year}';
  }
}

class DashboardSummary {
  const DashboardSummary(this.tagihan);

  final List<TagihanItem> tagihan;

  int get totalBelumLunas =>
      tagihan.where((t) => !t.isPaid).fold(0, (sum, t) => sum + t.amount);

  int get jumlahBelumLunas => tagihan.where((t) => !t.isPaid).length;

  int get jumlahJatuhTempo => tagihan.where((t) => t.isOverdue).length;

  String get formattedTotal => 'Rp ${_formatNumber(totalBelumLunas)}';

  List<TagihanItem> get terbaru =>
      tagihan.where((t) => !t.isPaid).take(5).toList();

  Map<String, List<TagihanItem>> get perKategori {
    final result = <String, List<TagihanItem>>{};
    for (final cat in ['PASAR', 'ASET', 'SAMPAH', 'LAINNYA']) {
      final items =
          tagihan.where((t) => t.category == cat && !t.isPaid).toList();
      if (items.isNotEmpty) result[cat] = items;
    }
    return result;
  }
}

String _formatNumber(int amount) {
  return amount.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (m) => '${m[1]}.',
      );
}
