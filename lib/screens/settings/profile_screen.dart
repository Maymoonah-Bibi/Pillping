import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl  = TextEditingController(text: 'Ahmed Khan');
  final _phoneCtrl = TextEditingController(text: '03001234567');
  final _emailCtrl = TextEditingController(text: 'ahmed@example.com');
  final _ageCtrl   = TextEditingController(text: '45');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PillPingAppBar(title: 'My Profile', showBack: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Avatar
          Center(
            child: Stack(children: [
              Container(
                width: 90,
                height: 90,
                decoration: const BoxDecoration(
                    color: AppColors.primary, shape: BoxShape.circle),
                child: Center(
                  child: Text('A',
                      style: GoogleFonts.poppins(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2)),
                  child: const Icon(Icons.camera_alt,
                      size: 14, color: Colors.white),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 28),

          _field(label: 'Full Name', ctrl: _nameCtrl,
              icon: Icons.person_outline),
          const SizedBox(height: 14),
          _field(label: 'Phone Number', ctrl: _phoneCtrl,
              icon: Icons.phone_outlined,
              type: TextInputType.phone),
          const SizedBox(height: 14),
          _field(label: 'Email', ctrl: _emailCtrl,
              icon: Icons.email_outlined,
              type: TextInputType.emailAddress),
          const SizedBox(height: 14),
          _field(label: 'Age', ctrl: _ageCtrl,
              icon: Icons.cake_outlined,
              type: TextInputType.number),
          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Profile updated!'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                ));
              },
              child: const Text('Save Changes'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController ctrl,
    required IconData icon,
    TextInputType type = TextInputType.text,
  }) =>
      TextFormField(
        controller: ctrl,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primary),
        ),
      );
}
