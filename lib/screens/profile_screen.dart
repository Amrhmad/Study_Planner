import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../main.dart';
import '../app_state.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  static const routeName = '/profile';

  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Uint8List? profileImage;
  String name = '';
  String email = '';
  bool loading = true;
  bool savingImage = false;
  bool savingName = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      // Load the latest profile from the backend.
      final user = await ApiService.getProfile();

      if (!mounted) return;

      final image = user['profileImage'];

      setState(() {
        name = user['name']?.toString() ?? '';
        email = user['email']?.toString() ?? '';

        if (image is String && image.isNotEmpty) {
          final encodedImage =
              image.contains(',') ? image.split(',').last : image;
          profileImage = base64Decode(encodedImage);
        } else {
          profileImage = null;
        }

        loading = false;
      });

      await StudyPlannerState.instance.setCurrentName(name);
    } catch (e) {
      // If the server cannot be reached, show a clear error.
      if (!mounted) return;

      setState(() => loading = false);
      showMessage('Could not load profile from server. Please try again.');
    }
  }

  Future<void> chooseImage() async {
    try {
      final picker = ImagePicker();

      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 65,
        maxWidth: 600,
        maxHeight: 600,
      );

      if (image == null) return;

      setState(() => savingImage = true);

      final bytes = await image.readAsBytes();

      final encodedImage = 'data:image/jpeg;base64,${base64Encode(bytes)}';

      // Save image in the backend database.
      final user = await ApiService.updateProfile(
        profileImage: encodedImage,
      );

      if (!mounted) return;

      setState(() {
        profileImage = bytes;
        savingImage = false;
        name = user['name']?.toString() ?? name;
        email = user['email']?.toString() ?? email;
      });

      showMessage('Profile photo saved successfully.');
    } catch (e) {
      if (!mounted) return;

      setState(() => savingImage = false);
      showMessage('Could not save photo. Please try again.');
    }
  }

  Future<void> editName() async {
    final controller = TextEditingController(text: name);

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit your name'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full name',
              hintText: 'Enter your name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = controller.text.trim();

                if (value.isNotEmpty) {
                  Navigator.pop(dialogContext, value);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (newName == null || newName.isEmpty || newName == name) {
      return;
    }

    setState(() => savingName = true);

    try {
      // Save the new name in the backend database.
      final user = await ApiService.updateProfile(name: newName);

      if (!mounted) return;

      final savedName = user['name']?.toString() ?? newName;

      setState(() {
        name = savedName;
        savingName = false;
      });

      await StudyPlannerState.instance.setCurrentName(savedName);

      if (!mounted) return;

      showMessage('Name saved successfully.');
    } catch (e) {
      if (!mounted) return;

      setState(() => savingName = false);
      showMessage('Could not save name. Please try again.');
    }
  }

  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'Are you sure you want to log out of your account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await ApiService.logout();

    if (!mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      LoginScreen.routeName,
      (route) => false,
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFF),
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.text,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(22),
              children: [
                const SizedBox(height: 18),
                Center(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.lightPurple,
                                width: 3,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 66,
                              backgroundColor: AppColors.purple,
                              backgroundImage: profileImage != null
                                  ? MemoryImage(profileImage!)
                                  : null,
                              child: profileImage == null
                                  ? Text(
                                      name.isEmpty
                                          ? 'S'
                                          : name[0].toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 42,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Material(
                              color: AppColors.purple,
                              shape: const CircleBorder(),
                              child: InkWell(
                                onTap: savingImage ? null : chooseImage,
                                customBorder: const CircleBorder(),
                                child: Padding(
                                  padding: const EdgeInsets.all(11),
                                  child: savingImage
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.camera_alt,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        name.isEmpty ? 'Student' : name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        email,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: savingName ? null : editName,
                        icon: savingName
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.edit_outlined, size: 18),
                        label: Text(
                          savingName ? 'Saving...' : 'Edit name',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Account settings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.lightPurple,
                          child: Icon(
                            Icons.person_outline,
                            color: AppColors.purple,
                          ),
                        ),
                        title: const Text('Personal Information'),
                        subtitle: const Text('Edit your display name'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: savingName ? null : editName,
                      ),
                      const Divider(height: 1, indent: 65),
                      ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.lightPurple,
                          child: Icon(
                            Icons.email_outlined,
                            color: AppColors.purple,
                          ),
                        ),
                        title: const Text('Email Address'),
                        subtitle: Text(
                          email.isEmpty ? 'No email available' : email,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: logout,
                    icon: const Icon(Icons.logout),
                    label: const Text(
                      'Log Out',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF04438),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
    );
  }
}
