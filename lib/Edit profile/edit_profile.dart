import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_outfit/providers/auth_provider.dart';
import 'package:flutter_outfit/providers/profile_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color _forestGreen = Color(0xFF1B3B2B);
  static const Color _borderGrey = Color(0xFFE0E0E0);
  static const Color _textDark = Color(0xFF1A1A1A);
  static const Color _textMuted = Color(0xFF4A4A4A);
  static const Color _background = Color(0xFFFBFBFB);

  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _emailController;
  late final TextEditingController _bioController;

  final List<String> _styleTags = [
    'Minimal',
    'Earth Tones',
    'Smart Casual',
    'Capsule',
  ];

  late Set<String> _selectedTags;

  @override
  void initState() {
    super.initState();
    final user = context.read<ProfileProvider>().user ??
        context.read<AuthProvider>().user;

    _nameController = TextEditingController(text: user?.fullName ?? 'Maya Lin');
    _usernameController =
        TextEditingController(text: user?.username ?? '@mayalin');
    _emailController =
        TextEditingController(text: user?.email ?? 'maya@looma.style');
    _bioController = TextEditingController(
      text: user?.bio ??
          'Curating effortless sage, linen, and earth-tone looks.',
    );
    _selectedTags = (user != null && user.styleTags.isNotEmpty)
        ? user.styleTags.toSet()
        : {'Minimal', 'Earth Tones'};
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Widget _fieldLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: _textDark,
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    String? hint,
    IconData? icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 13, color: _textDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: _textMuted),
        prefixIcon: icon == null ? null : Icon(icon, size: 17, color: _textMuted),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _borderGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _forestGreen, width: 1.5),
        ),
      ),
    );
  }

  Widget _profilePicture() {
    return Column(
      children: [
        Container(
          height: 90,
          width: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFF2F2F2),
            border: Border.all(color: _borderGrey),
          ),
          child: Center(
            child: Text(
              '${_nameController.text}\nportrait',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: _textMuted),
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () {
            _showMessage('Photo upload endpoint ready at POST /api/users/profile/photo');
          },
          icon: const Icon(Icons.camera_alt_outlined, size: 15),
          label: const Text('Change photo'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _forestGreen,
            side: const BorderSide(color: _borderGrey),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            textStyle: const TextStyle(fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _buildTag(String tag) {
    final selected = _selectedTags.contains(tag);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (selected) {
            _selectedTags.remove(tag);
          } else {
            _selectedTags.add(tag);
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? _forestGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? _forestGreen : _borderGrey),
        ),
        child: Text(
          tag,
          style: TextStyle(
            fontSize: 11,
            color: selected ? Colors.white : _textDark,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _saveChanges() async {
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty) {
      _showMessage('Please enter your name and email');
      return;
    }

    final profileProvider = context.read<ProfileProvider>();
    final ok = await profileProvider.updateProfile(
      fullName: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      bio: _bioController.text.trim(),
      styleTags: _selectedTags.toList(),
    );

    if (!mounted) return;
    if (ok) {
      if (profileProvider.user != null) {
        context.read<AuthProvider>().updateLocalUser(profileProvider.user!);
      }
      _showMessage('Profile updated successfully');
      Navigator.pop(context);
    } else {
      _showMessage(profileProvider.errorMessage ?? 'Could not update profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<ProfileProvider>().isSaving;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: _textDark),
        ),
        title: const Text(
          'Edit profile',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: _profilePicture()),
              const SizedBox(height: 22),
              _fieldLabel('Full name'),
              _textField(
                controller: _nameController,
                hint: 'Enter your full name',
              ),
              const SizedBox(height: 15),
              _fieldLabel('Username'),
              _textField(
                controller: _usernameController,
                hint: 'Enter username',
              ),
              const SizedBox(height: 15),
              _fieldLabel('Email address'),
              _textField(
                controller: _emailController,
                hint: 'Enter email address',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 15),
              _fieldLabel('Style bio'),
              _textField(
                controller: _bioController,
                hint: 'Write something about your style',
                maxLines: 3,
              ),
              const SizedBox(height: 18),
              _fieldLabel('Preferred style tags'),
              Wrap(
                spacing: 8,
                runSpacing: 9,
                children: _styleTags.map(_buildTag).toList(),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: isSaving ? null : _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _forestGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Save changes',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
