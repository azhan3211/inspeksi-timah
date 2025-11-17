import 'package:flutter/foundation.dart';

import '../../inspector/application/inspector_report.dart';

enum GlobalCheckpointStatus { normal, underInvestigation, underRepair, closed }

extension GlobalCheckpointStatusLabel on GlobalCheckpointStatus {
  String get label {
    switch (this) {
      case GlobalCheckpointStatus.normal:
        return 'Normal';
      case GlobalCheckpointStatus.underInvestigation:
        return 'Under Investigation';
      case GlobalCheckpointStatus.underRepair:
        return 'Under Repair';
      case GlobalCheckpointStatus.closed:
        return 'Closed';
    }
  }
}

enum ActionPriority { critical, high, medium, low }

extension ActionPriorityLabel on ActionPriority {
  String get label {
    switch (this) {
      case ActionPriority.critical:
        return 'Critical';
      case ActionPriority.high:
        return 'High';
      case ActionPriority.medium:
        return 'Medium';
      case ActionPriority.low:
        return 'Low';
    }
  }
}

enum ActionStatus { open, inProgress, waitingVerification, completed, verified, closed }

extension ActionStatusLabel on ActionStatus {
  String get label {
    switch (this) {
      case ActionStatus.open:
        return 'Open';
      case ActionStatus.inProgress:
        return 'In Progress';
      case ActionStatus.waitingVerification:
        return 'Waiting Verification';
      case ActionStatus.completed:
        return 'Completed';
      case ActionStatus.verified:
        return 'Verified';
      case ActionStatus.closed:
        return 'Closed';
    }
  }
}

class SupervisorActionUpdate {
  const SupervisorActionUpdate({
    required this.author,
    required this.note,
    required this.createdAt,
    this.photoUrls = const [],
  });

  final String author;
  final String note;
  final DateTime createdAt;
  final List<String> photoUrls;
}

class SupervisorActionItem {
  const SupervisorActionItem({
    required this.id,
    required this.title,
    required this.description,
    required this.assignee,
    required this.dueDate,
    required this.priority,
    required this.status,
    this.updates = const [],
  });

  final String id;
  final String title;
  final String description;
  final String assignee;
  final DateTime dueDate;
  final ActionPriority priority;
  final ActionStatus status;
  final List<SupervisorActionUpdate> updates;

  SupervisorActionItem copyWith({
    String? title,
    String? description,
    String? assignee,
    DateTime? dueDate,
    ActionPriority? priority,
    ActionStatus? status,
    List<SupervisorActionUpdate>? updates,
  }) {
    return SupervisorActionItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      assignee: assignee ?? this.assignee,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      updates: updates ?? this.updates,
    );
  }
}

class SupervisorComment {
  const SupervisorComment({
    required this.author,
    required this.note,
    required this.createdAt,
  });

  final String author;
  final String note;
  final DateTime createdAt;
}

class SupervisorReport {
  const SupervisorReport({
    required this.report,
    required this.dailyStatus,
    required this.globalStatus,
    required this.actionItems,
    required this.comments,
  });

  final InspectorReport report;
  final String dailyStatus;
  final GlobalCheckpointStatus globalStatus;
  final List<SupervisorActionItem> actionItems;
  final List<SupervisorComment> comments;

  SupervisorReport copyWith({
    String? dailyStatus,
    GlobalCheckpointStatus? globalStatus,
    List<SupervisorActionItem>? actionItems,
    List<SupervisorComment>? comments,
  }) {
    return SupervisorReport(
      report: report,
      dailyStatus: dailyStatus ?? this.dailyStatus,
      globalStatus: globalStatus ?? this.globalStatus,
      actionItems: actionItems ?? this.actionItems,
      comments: comments ?? this.comments,
    );
  }
}

final demoSupervisorReports = [
  SupervisorReport(
    report: demoInspectorReports[0],
    dailyStatus: 'Dangerous',
    globalStatus: GlobalCheckpointStatus.underInvestigation,
    actionItems: [
      SupervisorActionItem(
        id: 'WO-4101',
        title: 'Stabilkan lereng dengan shotcrete sementara',
        description: 'Tim geoteknik memasang shotcrete sepanjang 10m untuk menahan longsor.',
        assignee: 'Tim Geoteknik',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        priority: ActionPriority.critical,
        status: ActionStatus.inProgress,
        updates: [
          SupervisorActionUpdate(
            author: 'Supervisor Lapangan',
            note: 'Peralatan sudah di mobilisasi. Shotcrete dimulai pukul 10.00.',
            createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          ),
        ],
      ),
      SupervisorActionItem(
        id: 'WO-4102',
        title: 'Pasang sensor getaran tambahan',
        description: 'Tambahkan dua sensor tilt untuk monitoring realtime.',
        assignee: 'Tim Instrumentasi',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        priority: ActionPriority.high,
        status: ActionStatus.open,
        updates: const [],
      ),
    ],
    comments: [
      SupervisorComment(
        author: 'Supervisor Dina',
        note: 'Prioritas tinggi, update progres tiap 6 jam.',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ],
  ),
  SupervisorReport(
    report: demoInspectorReports[1],
    dailyStatus: 'At-Risk',
    globalStatus: GlobalCheckpointStatus.underInvestigation,
    actionItems: [
      SupervisorActionItem(
        id: 'WO-4090',
        title: 'Aktifkan pompa portabel di sisi barat',
        description: 'Tarik selang tambahan dan buang air ke kolam retensi.',
        assignee: 'Tim Mekanik',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        priority: ActionPriority.high,
        status: ActionStatus.inProgress,
        updates: const [],
      ),
    ],
    comments: const [],
  ),
  SupervisorReport(
    report: demoInspectorReports[2],
    dailyStatus: 'In-Repair',
    globalStatus: GlobalCheckpointStatus.underRepair,
    actionItems: [
      SupervisorActionItem(
        id: 'WO-4088',
        title: 'Validasi pekerjaan crane workshop',
        description: 'Pastikan checklist perbaikan tahap 2 selesai.',
        assignee: 'Tim Maintenance',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        priority: ActionPriority.medium,
        status: ActionStatus.waitingVerification,
        updates: [
          SupervisorActionUpdate(
            author: 'Tim Maintenance',
            note: 'Komponen utama diganti. Menunggu pengecekan supervisor.',
            createdAt: DateTime.now().subtract(const Duration(hours: 4)),
            photoUrls: const ['https://picsum.photos/seed/workshopaction/400/400'],
          ),
        ],
      ),
    ],
    comments: const [],
  ),
  SupervisorReport(
    report: demoInspectorReports[3],
    dailyStatus: 'Dangerous',
    globalStatus: GlobalCheckpointStatus.underRepair,
    actionItems: [
      SupervisorActionItem(
        id: 'WO-4070',
        title: 'Pasang barikade permanen dermaga',
        description: 'Gunakan H-beam dan wire rope untuk menutup akses.',
        assignee: 'Tim Safety',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        priority: ActionPriority.critical,
        status: ActionStatus.waitingVerification,
        updates: const [],
      ),
      SupervisorActionItem(
        id: 'WO-4071',
        title: 'Pengalihan jalur hauling',
        description: 'Koordinasikan jadwal dengan operasi agar menjauh dari tepi dermaga.',
        assignee: 'Tim Operasi',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        priority: ActionPriority.high,
        status: ActionStatus.inProgress,
        updates: const [],
      ),
    ],
    comments: [
      SupervisorComment(
        author: 'Supervisor Rudi',
        note: 'Butuh foto pembuktian setelah pagar selesai.',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
      ),
    ],
  ),
  SupervisorReport(
    report: demoInspectorReports[4],
    dailyStatus: 'Safe',
    globalStatus: GlobalCheckpointStatus.normal,
    actionItems: const [],
    comments: [
      SupervisorComment(
        author: 'Supervisor Budi',
        note: 'Checkpoint stabil, monitor tiap 12 jam.',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ],
  ),
  SupervisorReport(
    report: demoInspectorReports[5],
    dailyStatus: 'At-Risk',
    globalStatus: GlobalCheckpointStatus.underInvestigation,
    actionItems: [
      SupervisorActionItem(
        id: 'WO-4055',
        title: 'Pembersihan area licin',
        description: 'Tim housekeeping dan safety signage permanen.',
        assignee: 'Tim Housekeeping',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        priority: ActionPriority.medium,
        status: ActionStatus.open,
        updates: const [],
      ),
    ],
    comments: const [],
  ),
  SupervisorReport(
    report: demoInspectorReports[6],
    dailyStatus: 'Safe',
    globalStatus: GlobalCheckpointStatus.normal,
    actionItems: [
      SupervisorActionItem(
        id: 'WO-4040',
        title: 'Review data sensor lereng',
        description: 'Analisa data sensor untuk memastikan kestabilan pasca hujan.',
        assignee: 'Tim Geoteknik',
        dueDate: DateTime.now().add(const Duration(days: 3)),
        priority: ActionPriority.medium,
        status: ActionStatus.closed,
        updates: const [],
      ),
    ],
    comments: const [],
  ),
  SupervisorReport(
    report: demoInspectorReports[7],
    dailyStatus: 'In-Repair',
    globalStatus: GlobalCheckpointStatus.underRepair,
    actionItems: [
      SupervisorActionItem(
        id: 'WO-4025',
        title: 'Audit pekerjaan decking',
        description: 'Verifikasi QA pekerjaan decking dermaga.',
        assignee: 'Tim Perbaikan Dermaga',
        dueDate: DateTime.now().add(const Duration(days: 4)),
        priority: ActionPriority.high,
        status: ActionStatus.inProgress,
        updates: const [],
      ),
    ],
    comments: const [],
  ),
];

const supervisorActionAssignees = [
  'Tim Geoteknik',
  'Tim Instrumentasi',
  'Tim Mekanik',
  'Tim Maintenance',
  'Tim Operasi',
  'Tim Safety',
  'Tim Housekeeping',
  'Tim Perbaikan Dermaga',
  'Supervisor Lapangan',
];

class SupervisorReportController extends ChangeNotifier {
  SupervisorReportController() : _reports = List.of(demoSupervisorReports);

  List<SupervisorReport> _reports;
  final List<String> _assignees = List.of(supervisorActionAssignees);

  List<SupervisorReport> get reports => List.unmodifiable(_reports);
  List<String> get assignees => List.unmodifiable(_assignees);

  void updateDailyStatus(SupervisorReport target, String newStatus) {
    _reports = _reports
        .map(
          (report) => report.report.id == target.report.id
              ? report.copyWith(dailyStatus: newStatus)
              : report,
        )
        .toList();
    notifyListeners();
  }

  void updateGlobalStatus(SupervisorReport target, GlobalCheckpointStatus status) {
    _reports = _reports
        .map(
          (report) => report.report.id == target.report.id
              ? report.copyWith(globalStatus: status)
              : report,
        )
        .toList();
    notifyListeners();
  }

  void addComment(SupervisorReport target, SupervisorComment comment) {
    _reports = _reports
        .map(
          (report) => report.report.id == target.report.id
              ? report.copyWith(comments: [...report.comments, comment])
              : report,
        )
        .toList();
    notifyListeners();
  }

  void addAction(SupervisorReport target, SupervisorActionItem action) {
    _reports = _reports
        .map(
          (report) => report.report.id == target.report.id
              ? report.copyWith(actionItems: [...report.actionItems, action])
              : report,
        )
        .toList();
    notifyListeners();
  }

  void updateAction({
    required SupervisorReport target,
    required SupervisorActionItem updated,
  }) {
    _reports = _reports
        .map(
          (report) => report.report.id == target.report.id
              ? report.copyWith(
                  actionItems: report.actionItems
                      .map((action) => action.id == updated.id ? updated : action)
                      .toList(),
                )
              : report,
        )
        .toList();
    notifyListeners();
  }

  void removeAction({
    required SupervisorReport target,
    required SupervisorActionItem action,
  }) {
    _reports = _reports
        .map(
          (report) => report.report.id == target.report.id
              ? report.copyWith(
                  actionItems:
                      report.actionItems.where((item) => item.id != action.id).toList(),
                )
              : report,
        )
        .toList();
    notifyListeners();
  }
}
