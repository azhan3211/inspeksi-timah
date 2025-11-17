import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

import '../../../../core/constants/app_colors.dart';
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
    _StatusOption('Aman', AppColors.safeGreen),
    _StatusOption('Rawan / Perlu Dipantau', AppColors.safetyAmber),
    _StatusOption('Bahaya / Stop Kerja', AppColors.dangerRed),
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
    setState(() => _isSaving = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Temuan berhasil disimpan.')),
    );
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
    _initializeLocationAndTime();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return Scaffold(
      appBar: AppBar(title: Text(task.title)),
      bottomNavigationBar: SafeArea(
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
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20).copyWith(bottom: 120),
          children: [
            _MediaPickerCard(
              title: 'Dokumentasi Area',
              subtitle: 'Ambil foto dari kamera atau galeri',
              onCameraTap: () => _pickImage(ImageSource.camera),
              onGalleryTap: () => _pickImage(ImageSource.gallery),
              images: _images,
              onRemoveImage: _removeImage,
            ),
            const SizedBox(height: 20),
            Text(
              'Status Area',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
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
            ),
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
            const SizedBox(height: 24),
            Text(
              'Deskripsi Temuan',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Jelaskan kondisi area, rekomendasi tindakan, dll.',
              ),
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

class _StatusOption {
  const _StatusOption(this.label, this.color);

  final String label;
  final Color color;
}
