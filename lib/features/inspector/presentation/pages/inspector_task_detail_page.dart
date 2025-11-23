import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/network/api_exception.dart';
import '../../application/inspector_task.dart';

class InspectorTaskDetailPage extends StatefulWidget {
  const InspectorTaskDetailPage({super.key, required this.task});

  final InspectorTask task;

  @override
  State<InspectorTaskDetailPage> createState() => _InspectorTaskDetailPageState();
}

class _InspectorTaskDetailPageState extends State<InspectorTaskDetailPage> {
  final _picker = ImagePicker();
  final _descriptionController = TextEditingController();
  final _deviceInfo = DeviceInfoPlugin();
  int _selectedStatus = 0;
  String _selectedCategory = 'Longsor';
  bool _isOtherCategory = false;
  final List<XFile> _images = [];
  String _currentLocation = 'Mengambil lokasi...';
  String _currentTime = '';
  int? _androidSdkInt;
  bool _isSaving = false;

  final _statusList = const [
    _StatusOption('Safe', AppColors.safeGreen),
    _StatusOption('At-Risk / Monitor', AppColors.safetyAmber),
    _StatusOption('Dangerous / Stop Work', AppColors.dangerRed),
  ];

  final _categories = const [
    'Longsor',
    'Retakan',
    'Genangan Air',
    'Alat Berat dekat Tebing',
    'Lainnya (isi manual)',
  ];

  Future<int?> _androidSdkVersion() async {
    if (!Platform.isAndroid) return null;
    if (_androidSdkInt != null) return _androidSdkInt;
    final info = await _deviceInfo.androidInfo;
    _androidSdkInt = info.version.sdkInt;
    return _androidSdkInt;
  }

  Future<Permission> _permissionForSource(ImageSource source) async {
    if (source == ImageSource.camera) {
      return Permission.camera;
    }
    if (Platform.isIOS) {
      return Permission.photos;
    }
    if (Platform.isAndroid) {
      final sdkInt = await _androidSdkVersion() ?? 0;
      if (sdkInt >= 33) {
        return Permission.photos;
      }
    }
    return Permission.storage;
  }

  Future<bool> _ensurePermission(Permission permission) async {
    final status = await permission.status;
    if (status.isGranted) return true;
    final result = await permission.request();
    return result.isGranted;
  }

  void _showPermissionError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Izin kamera/galeri dibutuhkan untuk melanjutkan'),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final permission = await _permissionForSource(source);
    final granted = await _ensurePermission(permission);
    if (!granted) {
      _showPermissionError();
      return;
    }

    final image = await _picker.pickImage(source: source, imageQuality: 70);
    if (image == null) return;
    setState(() => _images.add(image));
  }

  void _removeImage(int index) {
    setState(() => _images.removeAt(index));
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    if (!widget.task.isDueNow) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Laporan untuk tugas ini sudah selesai.')),
        );
      }
      return;
    }
    setState(() => _isSaving = true);
    final description = _descriptionController.text.trim();
    final photoPath = _images.isEmpty ? null : _images.first.path;
    final task = widget.task;

    try {
      await AppDependencies.api.createInspectionReport(
        areaId: task.areaId,
        reportDate: DateTime.now(),
        status: _statusApiValue(),
        assignmentId: task.id,
        comment: description.isEmpty ? null : description,
        photoPath: photoPath,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      final message = error is ApiException ? error.message : error.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan temuan: $message')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String _statusApiValue() {
    switch (_selectedStatus) {
      case 1:
        return 'at_risk';
      case 2:
        return 'dangerous';
      default:
        return 'safe';
    }
  }

  String _formatNow(DateTime now) {
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    final year = now.year;
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return '$day-$month-$year $hour:$minute WIB';
  }

  void _setCurrentTime() {
    final now = DateTime.now();
    setState(() {
      _currentTime = _formatNow(now);
    });
  }

  Future<void> _initializeLocationAndTime() async {
    _setCurrentTime();
    await _updateLocation();
  }

  Future<bool> _ensureLocationPermission() async {
    final status = await Permission.locationWhenInUse.status;
    if (status.isGranted) return true;
    final result = await Permission.locationWhenInUse.request();
    if (result.isGranted) return true;
    _showPermissionError();
    return false;
  }

  Future<void> _updateLocation() async {
    final granted = await _ensureLocationPermission();
    if (!granted) return;

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aktifkan GPS untuk mengambil lokasi.')),
      );
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentLocation =
            'Lat ${position.latitude.toStringAsFixed(5)}, Lon ${position.longitude.toStringAsFixed(5)}';
        _currentTime = _formatNow(DateTime.now());
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mendapatkan lokasi.')),
      );
      setState(() {
        _currentLocation = 'Lokasi tidak tersedia';
      });
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.task.isDueNow) {
      _initializeLocationAndTime();
    } else {
      final reportedAt = widget.task.latestReportSubmittedAt ?? widget.task.latestReportDate;
      if (reportedAt != null) {
        _currentTime = _formatNow(reportedAt);
      }
      _currentLocation = widget.task.location;
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final canSubmit = task.isDueNow;
    return Scaffold(
      appBar: AppBar(title: Text(task.title)),
      bottomNavigationBar: canSubmit ? _buildSubmitButton() : _buildCompletedFooter(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20).copyWith(bottom: 120),
          children: [
            if (!canSubmit) ...[
              _CompletedInfo(task: task),
              const SizedBox(height: 20),
            ],
            if (canSubmit)
              _MediaPickerCard(
                title: 'Dokumentasi Area',
                subtitle: 'Ambil foto dari kamera atau galeri',
                onCameraTap: () => _pickImage(ImageSource.camera),
                onGalleryTap: () => _pickImage(ImageSource.gallery),
                images: _images,
                onRemoveImage: _removeImage,
              )
            else
              _ReadOnlyMediaCard(
                photoPath: task.latestReportPhotoPath,
                attachments: task.latestReportAttachments,
              ),
            const SizedBox(height: 20),
            Text(
              'Status Area',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (canSubmit)
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: List.generate(_statusList.length, (index) {
                  final status = _statusList[index];
                  final isSelected = _selectedStatus == index;
                  return ChoiceChip(
                    label: Text(status.label),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedStatus = index),
                    selectedColor: status.color.withOpacity(0.15),
                    labelStyle: TextStyle(
                      color: isSelected ? status.color : AppColors.slate,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }),
              )
            else
              _ReadOnlyField(
                value: task.latestReportStatus ?? 'Completed',
                icon: Icons.verified_outlined,
              ),
            if (canSubmit) ...[
              const SizedBox(height: 24),
              Text(
                'Kategori Bahaya',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: _categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedCategory = value;
                    _isOtherCategory = value == 'Lainnya (isi manual)';
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Pilih kategori',
                ),
              ),
              if (_isOtherCategory) ...[
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Tuliskan kategori manual',
                  ),
                ),
              ],
            ],
            const SizedBox(height: 24),
            Text(
              'Deskripsi Temuan',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (canSubmit)
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Jelaskan kondisi area, rekomendasi tindakan, dll.',
                ),
              )
            else
              _ReadOnlyField(
                value: task.latestReportComment?.isNotEmpty == true
                    ? task.latestReportComment!
                    : 'No description provided.',
                icon: Icons.description_outlined,
                alignTop: true,
              ),
            const SizedBox(height: 24),
            Text(
              'Lokasi & Waktu',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFD),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE3E8EF)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.my_location, color: AppColors.primaryBlue),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentLocation,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _currentTime.isEmpty ? 'Mengambil waktu inspeksi...' : _currentTime,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.slate,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (canSubmit)
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Perbarui lokasi',
                      onPressed: _updateLocation,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: FilledButton.icon(
          onPressed: _isSaving ? null : _handleSave,
          icon: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_rounded),
          label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Temuan'),
        ),
      ),
    );
  }

  Widget _buildCompletedFooter() {
    final nextDue = widget.task.nextDueDate;
    final nextDueText =
        nextDue == null ? '' : 'Silakan kembali pada ${_formatDateOnly(nextDue)} untuk laporan berikutnya.';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Text(
          nextDueText.isEmpty
              ? 'Laporan untuk tugas ini sudah selesai.'
              : 'Laporan untuk tugas ini sudah selesai.\n$nextDueText',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
        ),
      ),
    );
  }

  String _formatDateOnly(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }
}

class _CompletedInfo extends StatelessWidget {
  const _CompletedInfo({required this.task});

  final InspectorTask task;

  @override
  Widget build(BuildContext context) {
    final nextDue = task.nextDueDate;
    final latest = task.latestReportSubmittedAt ?? task.latestReportDate;
    final latestStatus = task.latestReportStatus;
    final details = <String>[];
    if (latest != null) {
      final formatted = _formatDate(latest);
      details.add('Laporan terakhir dikirim pada $formatted${latestStatus != null ? ' • Status $latestStatus' : ''}.');
    }
    if (nextDue != null) {
      details.add('Jadwal laporan berikutnya: ${_formatDate(nextDue)}.');
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.safeGreen.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.safeGreen.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.safeGreen),
                ),
                child: const Icon(Icons.check, color: AppColors.safeGreen),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Laporan hari ini sudah diselesaikan.',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...details.map(
              (detail) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  detail,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.midnightBlue),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }
}

class _MediaPickerCard extends StatelessWidget {
  const _MediaPickerCard({
    required this.title,
    required this.subtitle,
    required this.onCameraTap,
    required this.onGalleryTap,
    required this.images,
    required this.onRemoveImage,
  });

  final String title;
  final String subtitle;
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;
  final List<XFile> images;
  final void Function(int index) onRemoveImage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE3E8EF)),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.camera_alt_outlined, color: AppColors.primaryBlue),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppColors.slate),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCameraTap,
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('Kamera'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onGalleryTap,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galeri'),
                ),
              ),
            ],
          ),
          if (images.isNotEmpty) ...[
            const SizedBox(height: 16),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final image = images[index];
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: kIsWeb
                              ? Image.network(image.path, fit: BoxFit.cover)
                              : Image.file(
                                  File(image.path),
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => onRemoveImage(index),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(4),
                            child: const Icon(Icons.close, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReadOnlyMediaCard extends StatelessWidget {
  const _ReadOnlyMediaCard({
    this.photoPath,
    this.attachments = const [],
  });

  final String? photoPath;
  final List<String> attachments;

  @override
  Widget build(BuildContext context) {
    final imageUrl = _resolveImageUrl(photoPath);
    final hasMedia = imageUrl != null || attachments.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE3E8EF)),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.camera_alt_outlined, color: AppColors.primaryBlue),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dokumentasi Tersimpan',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasMedia
                          ? 'Lampiran dari inspeksi sebelumnya.'
                          : 'Tidak ada media untuk laporan ini.',
                      style:
                          Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.slate),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (imageUrl != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFF5F5F5),
                    alignment: Alignment.center,
                    child: Text(
                      'Unable to load photo',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.slate),
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (imageUrl == null && photoPath != null && photoPath!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.image_not_supported_outlined, color: AppColors.slate),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    photoPath!,
                    style:
                        Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.slate),
                  ),
                ),
              ],
            ),
          ],
          if (attachments.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: attachments
                  .map(
                    (file) => Chip(
                      avatar: const Icon(Icons.attachment, size: 16),
                      label: Text(file.split('/').last),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  String? _resolveImageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    return null;
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({
    required this.value,
    required this.icon,
    this.alignTop = false,
  });

  final String value;
  final IconData icon;
  final bool alignTop;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3E8EF)),
      ),
      child: Row(
        crossAxisAlignment: alignTop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primaryBlue),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.midnightBlue, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusOption {
  const _StatusOption(this.label, this.color);

  final String label;
  final Color color;
}
