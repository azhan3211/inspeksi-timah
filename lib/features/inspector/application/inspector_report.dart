import '../../../core/api/models/inspection_report_model.dart';

class InspectorReport {
  const InspectorReport({
    required this.id,
    required this.title,
    required this.location,
    required this.inspectorName,
    required this.statusLabel,
    required this.statusColor,
    required this.reportedAt,
    required this.hazardCategory,
    this.customCategory,
    required this.description,
    required this.locationDetail,
    required this.shift,
    required this.photoUrls,
    this.verificationDecision,
    this.verificationSource,
    this.autoVerifiedAt,
    this.supervisorDecision,
    this.supervisorNotes,
    this.supervisorReviewedAt,
    this.supervisorName,
  });

  final String id;
  final String title;
  final String location;
  final String inspectorName;
  final String statusLabel;
  final int statusColor;
  final DateTime reportedAt;
  final String hazardCategory;
  final String? customCategory;
  final String description;
  final String locationDetail;
  final String shift;
  final List<String> photoUrls;
  final String? verificationDecision;
  final String? verificationSource;
  final DateTime? autoVerifiedAt;
  final String? supervisorDecision;
  final String? supervisorNotes;
  final DateTime? supervisorReviewedAt;
  final String? supervisorName;

  String get hazardLabel =>
      (customCategory != null && customCategory!.isNotEmpty) ? customCategory! : hazardCategory;

  String? get verificationLabel =>
      verificationDecision == null ? null : _mapDecisionLabel(verificationDecision!);

  int? get verificationColor =>
      verificationDecision == null ? null : _mapDecisionColor(verificationDecision!);

  String? get supervisorDecisionLabel =>
      supervisorDecision == null ? null : _mapDecisionLabel(supervisorDecision!);

  int? get supervisorDecisionColor =>
      supervisorDecision == null ? null : _mapDecisionColor(supervisorDecision!);

  factory InspectorReport.fromModel(InspectionReportModel model) {
    final area = model.area;
    final inspector = model.inspector;
    final statusLabel = switch (model.status) {
      'safe' => 'Safe',
      'dangerous' => 'Dangerous',
      'at_risk' => 'At Risk',
      _ => model.status,
    };
    final statusColor = switch (model.status) {
      'safe' => 0xFF2ECC71,
      'dangerous' => 0xFFE74C3C,
      'at_risk' => 0xFFF5A623,
      _ => 0xFF3498DB,
    };

    return InspectorReport(
      id: model.id.toString(),
      title: area?.name ?? 'Area #${model.areaId}',
      location: area?.code ?? '-',
      inspectorName: inspector?.name ?? 'Inspector',
      statusLabel: statusLabel,
      statusColor: statusColor,
      reportedAt: model.submittedAt ?? model.reportDate,
      hazardCategory: statusLabel,
      description: model.comment ?? '-',
      locationDetail: _stringFromDynamic(area?.metadata?['gps']) ?? area?.description ?? '-',
      shift: model.assignment?.frequency ?? 'N/A',
      photoUrls: const [],
      verificationDecision: model.verificationDecision,
      verificationSource: model.verificationSource,
      autoVerifiedAt: model.autoVerifiedAt,
      supervisorDecision: model.supervisorReview?.decision,
      supervisorNotes: model.supervisorReview?.notes,
      supervisorReviewedAt: model.supervisorReview?.reviewedAt,
      supervisorName: model.supervisorReview?.supervisor?.name,
    );
  }
}

String _mapDecisionLabel(String decision) {
  switch (decision) {
    case 'approved':
    case 'accept':
      return 'Approved';
    case 'rejected':
    case 'reject':
      return 'Rejected';
    case 'needs_action':
      return 'Needs Action';
    case 'auto_verified':
      return 'Auto-Verified';
    default:
      final normalized = decision.replaceAll('_', ' ');
      return normalized.isEmpty
          ? 'Unknown'
          : '${normalized[0].toUpperCase()}${normalized.substring(1)}';
  }
}

int _mapDecisionColor(String decision) {
  switch (decision) {
    case 'approved':
    case 'accept':
      return 0xFF2ECC71;
    case 'rejected':
    case 'reject':
      return 0xFFE74C3C;
    case 'needs_action':
      return 0xFFF5A623;
    case 'auto_verified':
      return 0xFF3498DB;
    default:
      return 0xFF95A5A6;
  }
}

String? _stringFromDynamic(dynamic value) {
  if (value == null) return null;
  final stringValue = value.toString().trim();
  if (stringValue.isEmpty || stringValue == 'null') return null;
  return stringValue;
}

final demoInspectorReports = [
  InspectorReport(
    id: 'R-240150',
    title: 'Pit A – East Slope',
    location: 'Zona Timur',
    inspectorName: 'Anita Rahman',
    statusLabel: 'Dangerous',
    statusColor: 0xFFE74C3C,
    reportedAt: DateTime.now().subtract(const Duration(hours: 1)),
    hazardCategory: 'Longsor',
    description:
        'Retakan baru sepanjang 8m terpantau dekat jalur hauling. Potensi longsor tinggi, area sudah diberi garis kuning.',
    locationDetail: 'Lat -2.05011, Lon 106.12001',
    shift: 'Shift Pagi',
    photoUrls: const [
      'https://picsum.photos/seed/pitaeast1/400/400',
      'https://picsum.photos/seed/pitaeast2/400/400',
    ],
  ),
  InspectorReport(
    id: 'R-240151',
    title: 'Stockpile Barat',
    location: 'Zona Barat',
    inspectorName: 'Fikri Saputra',
    statusLabel: 'At-Risk',
    statusColor: 0xFFF5A623,
    reportedAt: DateTime.now().subtract(const Duration(hours: 3)),
    hazardCategory: 'Genangan Air',
    description: 'Genangan setinggi 30 cm menutup jalur forklift. Pompa portabel dibutuhkan segera.',
    locationDetail: 'Lat -2.20000, Lon 106.11000',
    shift: 'Shift Pagi',
    photoUrls: const [
      'https://picsum.photos/seed/stockpilebarat/400/400',
    ],
  ),
  InspectorReport(
    id: 'R-240152',
    title: 'Workshop Mekanik',
    location: 'Zona Tengah',
    inspectorName: 'Nadia Utami',
    statusLabel: 'In-Repair',
    statusColor: 0xFF3498DB,
    reportedAt: DateTime.now().subtract(const Duration(hours: 5)),
    hazardCategory: 'Peralatan Rusak',
    description: 'Crane utama sedang diperbaiki, area ditutup sementara. Safety net sudah dipasang.',
    locationDetail: 'Lat -2.14550, Lon 106.09800',
    shift: 'Shift Pagi',
    photoUrls: const [
      'https://picsum.photos/seed/workshop1/400/400',
    ],
  ),
  InspectorReport(
    id: 'R-240140',
    title: 'Pelabuhan Utara',
    location: 'Zona Utara',
    inspectorName: 'Rangga Irawan',
    statusLabel: 'Dangerous',
    statusColor: 0xFFE74C3C,
    reportedAt: DateTime.now().subtract(const Duration(days: 1)),
    hazardCategory: 'Alat Berat dekat Tebing',
    description: 'Aktivitas alat berat terlalu dekat tepian dermaga. Segera buat barikade permanen.',
    locationDetail: 'Lat -2.08000, Lon 106.15000',
    shift: 'Shift Malam',
    photoUrls: const [
      'https://picsum.photos/seed/pelnorth1/400/400',
      'https://picsum.photos/seed/pelnorth2/400/400',
    ],
  ),
  InspectorReport(
    id: 'R-240132',
    title: 'Pit Selatan 7A',
    location: 'Zona Selatan',
    inspectorName: 'Fajar Gunawan',
    statusLabel: 'Safe',
    statusColor: 0xFF2ECC71,
    reportedAt: DateTime.now().subtract(const Duration(days: 2)),
    hazardCategory: 'Longsor',
    description: 'Tidak ditemukan perubahan kontur. Instrumen monitoring menunjukkan pergerakan normal.',
    locationDetail: 'Lat -2.12345, Lon 106.12345',
    shift: 'Shift Malam',
    photoUrls: const [
      'https://picsum.photos/seed/pitselatan/400/400',
    ],
  ),
  InspectorReport(
    id: 'R-240125',
    title: 'Plant Pengolahan',
    location: 'Zona Tengah',
    inspectorName: 'Nadia Utami',
    statusLabel: 'At-Risk',
    statusColor: 0xFFF5A623,
    reportedAt: DateTime.now().subtract(const Duration(days: 3)),
    hazardCategory: 'Area licin',
    description: 'Lantai licin dekat tangki utama, signage sementara sudah dipasang namun butuh pembersihan.',
    locationDetail: 'Lat -2.15000, Lon 106.13000',
    shift: 'Shift Pagi',
    photoUrls: const [
      'https://picsum.photos/seed/plantarea/400/400',
      'https://picsum.photos/seed/plantarea2/400/400',
    ],
  ),
  InspectorReport(
    id: 'R-240118',
    title: 'Pit Timur 4C',
    location: 'Zona Timur',
    inspectorName: 'Firman Sapto',
    statusLabel: 'Safe',
    statusColor: 0xFF2ECC71,
    reportedAt: DateTime.now().subtract(const Duration(days: 4)),
    hazardCategory: 'Retakan',
    description: 'Retakan lama sudah ditutup grouting, perimeter aman untuk operasi normal.',
    locationDetail: 'Lat -2.09567, Lon 106.19000',
    shift: 'Shift Siang',
    photoUrls: const [
      'https://picsum.photos/seed/pittimur/400/400',
    ],
  ),
  InspectorReport(
    id: 'R-240110',
    title: 'Dermaga Selatan',
    location: 'Zona Selatan',
    inspectorName: 'Anita Rahman',
    statusLabel: 'In-Repair',
    statusColor: 0xFF3498DB,
    reportedAt: DateTime.now().subtract(const Duration(days: 5)),
    hazardCategory: 'Struktur',
    description: 'Perbaikan decking tahap 2 berjalan. Area hanya untuk tim maintenance.',
    locationDetail: 'Lat -2.18000, Lon 106.09000',
    shift: 'Shift Malam',
    photoUrls: const [
      'https://picsum.photos/seed/dermaga/400/400',
    ],
  ),
];
