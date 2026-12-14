import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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
  static const Color backgroundColor = Color(0xFF11152B);
  static const Color cardColor = Color(0xFF222744);
  static const Color purpleColor = Color(0xFF9B89FF);
  static const Color mutedColor = Color(0xFFB8BBD1);
  static const Color goldColor = Color(0xFFE8C77A);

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
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFF343B5D)),
          ),
          title: const Text(
            'Edit your name',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Full name',
              hintText: 'Enter your name',
              labelStyle: const TextStyle(color: mutedColor),
              hintStyle: const TextStyle(color: mutedColor),
              filled: true,
              fillColor: backgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF3A4162)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: purpleColor),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: mutedColor),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: purpleColor,
                foregroundColor: Colors.white,
              ),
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
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Log out?',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to log out of your account?',
            style: TextStyle(color: mutedColor),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: mutedColor),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF04438),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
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
        backgroundColor: cardColor,
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: purpleColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: purpleColor, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: mutedColor,
          fontSize: 12,
        ),
      ),
      trailing: trailing ??
          (onTap != null
              ? const Icon(
                  Icons.chevron_right_rounded,
                  color: mutedColor,
                )
              : null),
      onTap: onTap,
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF35305F),
            Color(0xFF242747),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: purpleColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: goldColor,
                    width: 2,
                  ),
                ),
                child: CircleAvatar(
                  radius: 62,
                  backgroundColor: purpleColor,
                  backgroundImage:
                      profileImage != null ? MemoryImage(profileImage!) : null,
                  child: profileImage == null
                      ? Text(
                          name.isEmpty ? 'S' : name[0].toUpperCase(),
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
                  color: purpleColor,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: savingImage ? null : chooseImage,
                    customBorder: const CircleBorder(),
                    child: Padding(
                      padding: const EdgeInsets.all(11),
                      child: savingImage
                          ? const SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            name.isEmpty ? 'Student' : name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: mutedColor,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 15),
          OutlinedButton.icon(
            onPressed: savingName ? null : editName,
            icon: savingName
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: purpleColor,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.edit_outlined, size: 17),
            label: Text(
              savingName ? 'Saving...' : 'Edit Profile Name',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: purpleColor),
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 11,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(
          color: Colors.white,
          size: 26,
        ),
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: purpleColor),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
              children: [
                _buildProfileHeader(),
                const SizedBox(height: 30),
                const Row(
                  children: [
                    Icon(
                      Icons.settings_outlined,
                      color: goldColor,
                      size: 21,
                    ),
                    SizedBox(width: 9),
                    Text(
                      'Account Settings',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: const Color(0xFF343B5D)),
                  ),
                  child: Column(
                    children: [
                      _buildSettingsTile(
                        icon: Icons.person_outline_rounded,
                        title: 'Personal Information',
                        subtitle: 'Edit your display name',
                        onTap: savingName ? null : editName,
                      ),
                      const Divider(
                        height: 1,
                        indent: 72,
                        color: Color(0xFF343B5D),
                      ),
                      _buildSettingsTile(
                        icon: Icons.email_outlined,
                        title: 'Email Address',
                        subtitle: email.isEmpty ? 'No email available' : email,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Account',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: logout,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text(
                      'Log Out',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB93D50),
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
