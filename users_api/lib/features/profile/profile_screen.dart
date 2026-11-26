import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  final _prefs = SharedPreferencesAsync();
  String? _avatarPath;

  @override
  void initState() {
    super.initState();
    unawaited(_loadAvatar());
  }

  Future<void> _loadAvatar() async {
    final saved = await _prefs.getString('avatarPath');
    if (!mounted || saved == null) return;
    if (await File(saved).exists() && mounted) {
      setState(() {
        _avatarPath = saved;
      });
    }
  }

  Future<void> _pickAndSave(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null) return;

    final dir = await getApplicationDocumentsDirectory();
    final targetPath = '${dir.path}/avatar.jpg';
    await File(picked.path).copy(targetPath);
    await _prefs.setString('avatarPath', targetPath);

    if (!mounted) return;
    setState(() {
      _avatarPath = targetPath;
    });
  }

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;

    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        await _pickAndSave(ImageSource.camera);
      case PermissionStatus.denied:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera permission is needed to take a photo.'),
          ),
        );
      case PermissionStatus.permanentlyDenied:
      case PermissionStatus.restricted:
        await _showOpenSettingsDialog();
    }
  }

  Future<void> _showOpenSettingsDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Camera permission disabled'),
        content: const Text(
          'Camera access is permanently denied. Enable it in app settings to take a photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await openAppSettings();
            },
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avatarPath = _avatarPath;
    final hasFile = avatarPath != null && File(avatarPath).existsSync();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 56,
                backgroundImage: hasFile ? FileImage(File(avatarPath)) : null,
                child: hasFile
                    ? null
                    : const Text('U', style: TextStyle(fontSize: 36)),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => _pickAndSave(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Choose photo'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take photo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
