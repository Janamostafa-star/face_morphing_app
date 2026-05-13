import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'sign_in_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isEditing = false;
  bool _isLoading = false;
  String? _profileImagePath;
  final ImagePicker _picker = ImagePicker();
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _nameController.addListener(_checkForChanges);
  }

  void _checkForChanges() {
    final user = FirebaseAuth.instance.currentUser;
    final hasChanges = _nameController.text != (user?.displayName ?? '');
    if (hasChanges != _hasUnsavedChanges) {
      setState(() => _hasUnsavedChanges = hasChanges);
    }
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    final prefs = await SharedPreferences.getInstance();

    if (user != null) {
      setState(() {
        _nameController.text = user.displayName ?? '';
        _emailController.text = user.email ?? '';
        _profileImagePath = prefs.getString('profileImage');
      });
    }
  }

  Future<void> _pickProfileImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null) {
        final Directory appDir = await getApplicationDocumentsDirectory();
        final String dirPath = path.join(appDir.path, 'Profile');
        await Directory(dirPath).create(recursive: true);

        final String fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final String savedPath = path.join(dirPath, fileName);

        // Delete old profile picture if exists
        if (_profileImagePath != null) {
          try {
            await File(_profileImagePath!).delete();
          } catch (e) {
            print('Old file already deleted: $e');
          }
        }

        await File(image.path).copy(savedPath);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('profileImage', savedPath);

        setState(() => _profileImagePath = savedPath);

        _showSnackBar('Profile picture updated!', isError: false);
      }
    } catch (e) {
      _showSnackBar('Failed to pick image: $e', isError: true);
    }
  }

  Future<void> _removeProfileImage() async {
    final confirm = await _showConfirmDialog(
      title: 'Remove Photo',
      content: 'Remove your profile picture?',
      confirmText: 'Remove',
      icon: Icons.delete_outline,
      isDestructive: true,
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('profileImage');

      if (_profileImagePath != null) {
        try {
          await File(_profileImagePath!).delete();
        } catch (e) {
          print('Error deleting file: $e');
        }
      }

      setState(() => _profileImagePath = null);
      _showSnackBar('Profile picture removed', isError: false);
    }
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty) {
      _showSnackBar('Name cannot be empty', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.updateDisplayName(_nameController.text.trim());
        await user.reload();

        _showSnackBar('Profile updated successfully!', isError: false);
        setState(() {
          _isEditing = false;
          _hasUnsavedChanges = false;
        });
      }
    } catch (e) {
      _showSnackBar('Failed to update profile: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _changePassword() async {
    final currentPasswordController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool showCurrentPassword = false;
    bool showPassword = false;
    bool showConfirmPassword = false;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          backgroundColor: Colors.grey.shade900,
          title: Row(
            children: [
              Icon(Icons.lock_outline, color: Color(0xFFEC4899)),
              SizedBox(width: 10),
              Text('Change Password', style: TextStyle(color: Colors.white)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Current Password
                TextField(
                  controller: currentPasswordController,
                  obscureText: !showCurrentPassword,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Current Password',
                    hintStyle: TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: Icon(Icons.lock, color: Color(0xFFEC4899)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        showCurrentPassword ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white54,
                      ),
                      onPressed: () => setState(() => showCurrentPassword = !showCurrentPassword),
                    ),
                  ),
                ),
                SizedBox(height: 15),

                // New Password
                TextField(
                  controller: passwordController,
                  obscureText: !showPassword,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'New Password',
                    hintStyle: TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: Icon(Icons.lock_outline, color: Color(0xFFEC4899)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        showPassword ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white54,
                      ),
                      onPressed: () => setState(() => showPassword = !showPassword),
                    ),
                  ),
                ),
                SizedBox(height: 15),

                // Confirm Password
                TextField(
                  controller: confirmPasswordController,
                  obscureText: !showConfirmPassword,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Confirm New Password',
                    hintStyle: TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: Icon(Icons.lock_reset, color: Color(0xFFEC4899)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        showConfirmPassword ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white54,
                      ),
                      onPressed: () => setState(() => showConfirmPassword = !showConfirmPassword),
                    ),
                  ),
                ),
                SizedBox(height: 10),

                // Password requirements
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Password must contain:',
                        style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 5),
                      Text('• At least 6 characters', style: TextStyle(color: Colors.white60, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: TextStyle(color: Colors.white70)),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6B46C1), Color(0xFFEC4899)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ElevatedButton(
                onPressed: () {
                  if (currentPasswordController.text.isEmpty) {
                    _showSnackBar('Please enter current password', isError: true);
                    return;
                  }
                  if (passwordController.text.isEmpty) {
                    _showSnackBar('Please enter a new password', isError: true);
                    return;
                  }
                  if (passwordController.text.length < 6) {
                    _showSnackBar('Password must be at least 6 characters', isError: true);
                    return;
                  }
                  if (passwordController.text != confirmPasswordController.text) {
                    _showSnackBar('Passwords do not match', isError: true);
                    return;
                  }
                  Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                ),
                child: Text('Change', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );

    if (result == true && passwordController.text.isNotEmpty) {
      try {
        final user = FirebaseAuth.instance.currentUser;

        // Re-authenticate user first
        final credential = EmailAuthProvider.credential(
          email: user!.email!,
          password: currentPasswordController.text,
        );

        await user.reauthenticateWithCredential(credential);
        await user.updatePassword(passwordController.text);

        _showSnackBar('Password changed successfully!', isError: false);
      } catch (e) {
        if (e.toString().contains('wrong-password')) {
          _showSnackBar('Current password is incorrect', isError: true);
        } else if (e.toString().contains('requires-recent-login')) {
          _showSnackBar('Please log out and log back in to change password', isError: true);
        } else {
          _showSnackBar('Failed to change password: $e', isError: true);
        }
      }
    }
  }

  Future<void> _logout() async {
    if (_hasUnsavedChanges) {
      final discardChanges = await _showConfirmDialog(
        title: 'Unsaved Changes',
        content: 'You have unsaved changes. Do you want to discard them and logout?',
        confirmText: 'Discard & Logout',
        icon: Icons.warning_amber_rounded,
        isDestructive: true,
      );

      if (discardChanges != true) return;
    }

    final confirm = await _showConfirmDialog(
      title: 'Logout',
      content: 'Are you sure you want to logout?',
      confirmText: 'Logout',
      icon: Icons.logout,
      isDestructive: true,
    );

    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', false);

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const SignInScreen()),
              (route) => false,
        );
      }
    }
  }

  Future<bool?> _showConfirmDialog({
    required String title,
    required String content,
    required String confirmText,
    required IconData icon,
    bool isDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        backgroundColor: Colors.grey.shade900,
        title: Row(
          children: [
            Icon(icon, color: isDestructive ? Colors.red : Color(0xFFEC4899)),
            SizedBox(width: 10),
            Text(title, style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Text(content, style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDestructive
                    ? [Colors.red.shade600, Colors.red.shade800]
                    : [Color(0xFF6B46C1), Color(0xFFEC4899)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
              ),
              child: Text(confirmText, style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle,
              color: Colors.white,
            ),
            SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        margin: EdgeInsets.all(20),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    if (_hasUnsavedChanges && _isEditing) {
      final discard = await _showConfirmDialog(
        title: 'Discard Changes?',
        content: 'You have unsaved changes. Do you want to discard them?',
        confirmText: 'Discard',
        icon: Icons.warning_amber_rounded,
        isDestructive: true,
      );
      return discard ?? false;
    }
    return true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1a1a2e),
                Color(0xFF16213e),
                Color(0xFF0f3460),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.all(20),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: Colors.white, size: 28),
                        onPressed: () async {
                          if (await _onWillPop()) {
                            Navigator.pop(context);
                          }
                        },
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_hasUnsavedChanges && _isEditing) ...[
                        Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.orange.withOpacity(0.5)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.edit, color: Colors.orange, size: 14),
                              SizedBox(width: 5),
                              Text(
                                'Unsaved',
                                style: TextStyle(color: Colors.orange, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Profile Picture
                        Stack(
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (_profileImagePath != null) {
                                  showModalBottomSheet(
                                    context: context,
                                    backgroundColor: Colors.grey.shade900,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                                    ),
                                    builder: (context) => Container(
                                      padding: EdgeInsets.all(20),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 4,
                                            decoration: BoxDecoration(
                                              color: Colors.white24,
                                              borderRadius: BorderRadius.circular(2),
                                            ),
                                          ),
                                          SizedBox(height: 20),
                                          ListTile(
                                            leading: Icon(Icons.photo_camera, color: Color(0xFFEC4899)),
                                            title: Text('Change Photo', style: TextStyle(color: Colors.white)),
                                            onTap: () {
                                              Navigator.pop(context);
                                              _pickProfileImage();
                                            },
                                          ),
                                          ListTile(
                                            leading: Icon(Icons.delete, color: Colors.red),
                                            title: Text('Remove Photo', style: TextStyle(color: Colors.white)),
                                            onTap: () {
                                              Navigator.pop(context);
                                              _removeProfileImage();
                                            },
                                          ),
                                          ListTile(
                                            leading: Icon(Icons.close, color: Colors.white70),
                                            title: Text('Cancel', style: TextStyle(color: Colors.white70)),
                                            onTap: () => Navigator.pop(context),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                } else {
                                  _pickProfileImage();
                                }
                              },
                              child: Container(
                                width: 130,
                                height: 130,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: _profileImagePath == null
                                      ? LinearGradient(
                                    colors: [Color(0xFF6B46C1), Color(0xFFEC4899)],
                                  )
                                      : null,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFFEC4899).withOpacity(0.5),
                                      blurRadius: 20,
                                      spreadRadius: 3,
                                    ),
                                  ],
                                ),
                                child: _profileImagePath != null
                                    ? ClipOval(
                                  child: Image.file(
                                    File(_profileImagePath!),
                                    fit: BoxFit.cover,
                                    width: 130,
                                    height: 130,
                                  ),
                                )
                                    : Center(
                                  child: Text(
                                    user?.displayName?.isNotEmpty == true
                                        ? user!.displayName![0].toUpperCase()
                                        : user?.email?[0].toUpperCase() ?? 'U',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 50,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _pickProfileImage,
                                child: Container(
                                  padding: EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Color(0xFF6B46C1), Color(0xFFEC4899)],
                                    ),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Color(0xFF16213e), width: 3),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color(0xFFEC4899).withOpacity(0.5),
                                        blurRadius: 10,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                  child: Icon(Icons.camera_alt, color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 30),

                        // Edit Mode Toggle
                        if (!_isEditing)
                          Container(
                            margin: EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFF6B46C1), Color(0xFFEC4899)],
                              ),
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFFEC4899).withOpacity(0.3),
                                  blurRadius: 15,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: ElevatedButton.icon(
                              onPressed: () => setState(() => _isEditing = true),
                              icon: Icon(Icons.edit),
                              label: Text('Edit Profile'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                            ),
                          ),

                        // Profile Form
                        Container(
                          padding: EdgeInsets.all(25),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              TextField(
                                controller: _nameController,
                                enabled: _isEditing,
                                style: TextStyle(color: Colors.white, fontSize: 16),
                                decoration: InputDecoration(
                                  labelText: 'Name',
                                  labelStyle: TextStyle(color: Colors.white70),
                                  prefixIcon: Icon(Icons.person, color: Color(0xFFEC4899)),
                                  filled: true,
                                  fillColor: _isEditing
                                      ? Colors.white.withOpacity(0.1)
                                      : Colors.transparent,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(
                                      color: Color(0xFFEC4899),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 20),

                              TextField(
                                controller: _emailController,
                                enabled: false,
                                style: TextStyle(color: Colors.white60, fontSize: 16),
                                decoration: InputDecoration(
                                  labelText: 'Email',
                                  labelStyle: TextStyle(color: Colors.white70),
                                  prefixIcon: Icon(Icons.email, color: Color(0xFFEC4899)),
                                  filled: true,
                                  fillColor: Colors.transparent,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                  ),
                                ),
                              ),

                              if (_isEditing) ...[
                                SizedBox(height: 25),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          setState(() {
                                            _isEditing = false;
                                            _hasUnsavedChanges = false;
                                          });
                                          _loadUserData();
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.white.withOpacity(0.1),
                                          padding: EdgeInsets.symmetric(vertical: 15),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(15),
                                          ),
                                        ),
                                        child: Text('Cancel', style: TextStyle(color: Colors.white)),
                                      ),
                                    ),
                                    SizedBox(width: 15),
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [Color(0xFF6B46C1), Color(0xFFEC4899)],
                                          ),
                                          borderRadius: BorderRadius.circular(15),
                                        ),
                                        child: ElevatedButton(
                                          onPressed: _isLoading ? null : _saveProfile,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            shadowColor: Colors.transparent,
                                            padding: EdgeInsets.symmetric(vertical: 15),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(15),
                                            ),
                                          ),
                                          child: _isLoading
                                              ? SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                              : Text('Save', style: TextStyle(color: Colors.white)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),

                        SizedBox(height: 25),

                        // Settings Section
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Settings',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 15),

                              _buildActionButton(
                                icon: Icons.lock_outline,
                                title: 'Change Password',
                                onTap: _changePassword,
                              ),

                              SizedBox(height: 15),

                              _buildActionButton(
                                icon: Icons.info_outline,
                                title: 'About App',
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                      backgroundColor: Colors.grey.shade900,
                                      title: Row(
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [Color(0xFF6B46C1), Color(0xFFEC4899)],
                                              ),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Icon(Icons.face, color: Colors.white, size: 24),
                                          ),
                                          SizedBox(width: 10),
                                          Text('Face Morphing', style: TextStyle(color: Colors.white)),
                                        ],
                                      ),
                                      content: Text(
                                        'Version 1.0.0\n\nA modern face morphing application with Firebase authentication and beautiful UI.\n\nDeveloped with Flutter',
                                        style: TextStyle(color: Colors.white70, height: 1.5),
                                      ),
                                      actions: [
                                        Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [Color(0xFF6B46C1), Color(0xFFEC4899)],
                                            ),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: TextButton(
                                            onPressed: () => Navigator.pop(context),
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(horizontal: 15),
                                              child: Text('Close', style: TextStyle(color: Colors.white)),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),

                              SizedBox(height: 15),

                              _buildActionButton(
                                icon: Icons.logout,
                                title: 'Logout',
                                onTap: _logout,
                                isDestructive: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isDestructive
                ? Colors.red.withOpacity(0.3)
                : Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: isDestructive
                    ? LinearGradient(colors: [Colors.red.shade600, Colors.red.shade800])
                    : LinearGradient(colors: [Color(0xFF6B46C1), Color(0xFFEC4899)]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            SizedBox(width: 15),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
          ],
        ),
      ),
    );
  }
}