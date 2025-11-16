class InspectorTask {
  const InspectorTask({
    required this.id,
    required this.title,
    required this.location,
    required this.shift,
    required this.statusLabel,
    required this.statusColor,
    required this.isInspected,
    required this.hasNotification,
  });

  final String id;
  final String title;
  final String location;
  final String shift;
  final String statusLabel;
  final int statusColor;
  final bool isInspected;
  final bool hasNotification;
}

const demoInspectorTasks = [
  InspectorTask(
    id: 'T-1001',
    title: 'Pit Selatan 7A',
    location: 'Zona Selatan',
    shift: 'Shift Pagi',
    statusLabel: 'Safe',
    statusColor: 0xFF2ECC71,
    isInspected: true,
    hasNotification: false,
  ),
  InspectorTask(
    id: 'T-1002',
    title: 'Stockpile Barat',
    location: 'Zona Barat',
    shift: 'Shift Siang',
    statusLabel: 'At-Risk',
    statusColor: 0xFFF5A623,
    isInspected: false,
    hasNotification: true,
  ),
  InspectorTask(
    id: 'T-1003',
    title: 'Pelabuhan Utara',
    location: 'Zona Utara',
    shift: 'Shift Malam',
    statusLabel: 'Dangerous',
    statusColor: 0xFFE74C3C,
    isInspected: false,
    hasNotification: true,
  ),
  InspectorTask(
    id: 'T-1004',
    title: 'Plant Pengolahan',
    location: 'Zona Tengah',
    shift: 'Shift Pagi',
    statusLabel: 'Safe',
    statusColor: 0xFF2ECC71,
    isInspected: true,
    hasNotification: false,
  ),
];
