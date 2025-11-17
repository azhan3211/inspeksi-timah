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

  String get hazardLabel =>
      (customCategory != null && customCategory!.isNotEmpty) ? customCategory! : hazardCategory;
}

final demoInspectorReports = [
  InspectorReport(
    id: 'R-240101',
    title: 'Pit Selatan 7A',
    location: 'Zona Selatan',
    inspectorName: 'Fikri Saputra',
    statusLabel: 'Safe',
    statusColor: 0xFF2ECC71,
    reportedAt: DateTime.now().subtract(const Duration(days: 1)),
    hazardCategory: 'Longsor',
    description: 'Lereng stabil dan tidak terdapat retakan baru. Jalur inspeksi aman.',
    locationDetail: 'Lat -2.12345, Lon 106.12345',
    shift: 'Shift Pagi',
    photoUrls: const [
      'https://picsum.photos/seed/pit1/400/400',
      'https://picsum.photos/seed/pit1b/400/400',
    ],
  ),
  InspectorReport(
    id: 'R-240095',
    title: 'Stockpile Barat',
    location: 'Zona Barat',
    inspectorName: 'Anita Rahman',
    statusLabel: 'At-Risk',
    statusColor: 0xFFF5A623,
    reportedAt: DateTime.now().subtract(const Duration(days: 3)),
    hazardCategory: 'Genangan Air',
    description: 'Terdapat genangan di sisi timur stockpile, butuh pompa sementara.',
    locationDetail: 'Lat -2.20000, Lon 106.11000',
    shift: 'Shift Siang',
    photoUrls: const [
      'https://picsum.photos/seed/stockpile1/400/400',
    ],
  ),
  InspectorReport(
    id: 'R-240082',
    title: 'Pelabuhan Utara',
    location: 'Zona Utara',
    inspectorName: 'Rangga Irawan',
    statusLabel: 'Dangerous',
    statusColor: 0xFFE74C3C,
    reportedAt: DateTime.now().subtract(const Duration(days: 5)),
    hazardCategory: 'Alat Berat dekat Tebing',
    description: 'Aktivitas alat berat terlalu dekat tepian dermaga. Segera buat barikade.',
    locationDetail: 'Lat -2.08000, Lon 106.15000',
    shift: 'Shift Malam',
    photoUrls: const [
      'https://picsum.photos/seed/pelabuhan1/400/400',
      'https://picsum.photos/seed/pelabuhan2/400/400',
      'https://picsum.photos/seed/pelabuhan3/400/400',
    ],
  ),
  InspectorReport(
    id: 'R-240078',
    title: 'Plant Pengolahan',
    location: 'Zona Tengah',
    inspectorName: 'Nadia Utami',
    statusLabel: 'At-Risk',
    statusColor: 0xFFF5A623,
    reportedAt: DateTime.now().subtract(const Duration(days: 8)),
    hazardCategory: 'Lainnya (isi manual)',
    customCategory: 'Area licin',
    description: 'Lantai dekat tangki utama licin karena residu, butuh pembersihan dan signage.',
    locationDetail: 'Lat -2.15000, Lon 106.13000',
    shift: 'Shift Pagi',
    photoUrls: const [
      'https://picsum.photos/seed/plant1/400/400',
      'https://picsum.photos/seed/plant2/400/400',
    ],
  ),
  InspectorReport(
    id: 'R-240060',
    title: 'Pit Timur 4C',
    location: 'Zona Timur',
    inspectorName: 'Fajar Gunawan',
    statusLabel: 'Safe',
    statusColor: 0xFF2ECC71,
    reportedAt: DateTime.now().subtract(const Duration(days: 12)),
    hazardCategory: 'Retakan',
    description: 'Retakan kecil sudah ditangani dengan penambahan penahan sementara.',
    locationDetail: 'Lat -2.09567, Lon 106.19000',
    shift: 'Shift Malam',
    photoUrls: const [
      'https://picsum.photos/seed/pit4c/400/400',
    ],
  ),
];
