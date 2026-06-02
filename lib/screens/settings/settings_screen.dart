// settings_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../routes/app_routes.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _smsEnabled      = true;
  bool _darkMode        = true;
  String _language      = 'English';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PillPingAppBar(title: 'Settings', showBack: true),
      body: ListView(
        children: [
          // Profile tile
          _SettingsTile(
            icon: Icons.person_outline,
            title: 'Profile',
            subtitle: 'Edit your personal information',
            onTap: () => context.push(AppRoutes.profile),
          ),
          const Divider(indent: 56, height: 1),
          _SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Notification Preferences',
            subtitle: 'Manage reminder settings',
            onTap: () => context.push(AppRoutes.notifPrefs),
          ),
          const Divider(indent: 56, height: 1),

          // SMS toggle
          _SettingsSwitch(
            icon: Icons.sms_outlined,
            title: 'SMS Reminders',
            subtitle: 'Receive SMS when push not acknowledged',
            value: _smsEnabled,
            onChanged: (v) => setState(() => _smsEnabled = v),
          ),
          const Divider(indent: 56, height: 1),

          // Dark mode
          _SettingsSwitch(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            subtitle: 'Use dark theme',
            value: _darkMode,
            onChanged: (v) => setState(() => _darkMode = v),
          ),
          const Divider(indent: 56, height: 1),

          // Language
          _SettingsTile(
            icon: Icons.language_outlined,
            title: 'Language',
            subtitle: _language,
            onTap: () => _showLanguageDialog(),
          ),
          const Divider(indent: 56, height: 1),

          _SettingsTile(
            icon: Icons.history_outlined,
            title: 'Dose History',
            subtitle: 'View your full adherence report',
            onTap: () => context.push(AppRoutes.doseHistory),
          ),
          const Divider(indent: 56, height: 1),

          _SettingsTile(
            icon: Icons.help_outline,
            title: 'Help & Support',
            subtitle: 'Contact support or FAQ',
            onTap: () {},
          ),
          const Divider(indent: 56, height: 1),

          _SettingsTile(
            icon: Icons.logout,
            title: 'Sign Out',
            subtitle: 'Log out of your account',
            iconColor: AppColors.danger,
            onTap: () => context.go(AppRoutes.login),
          ),
          const SizedBox(height: 40),

          Center(
            child: Text('PillPing v1.0.0',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppColors.textSecondary)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['English', 'اردو'].map((lang) => RadioListTile(
            title: Text(lang),
            value: lang,
            groupValue: _language,
            activeColor: AppColors.primary,
            onChanged: (v) {
              setState(() => _language = v!);
              Navigator.pop(context);
            },
          )).toList(),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final Color? iconColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: iconColor ?? AppColors.primary),
    title: Text(title, style: Theme.of(context).textTheme.titleMedium),
    subtitle: Text(subtitle,
        style: GoogleFonts.poppins(
            fontSize: 12, color: AppColors.textSecondary)),
    trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
    onTap: onTap,
    contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
  );
}

class _SettingsSwitch extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => SwitchListTile(
    secondary: Icon(icon, color: AppColors.primary),
    title: Text(title, style: Theme.of(context).textTheme.titleMedium),
    subtitle: Text(subtitle,
        style: GoogleFonts.poppins(
            fontSize: 12, color: AppColors.textSecondary)),
    value: value,
    activeColor: AppColors.primary,
    onChanged: onChanged,
    contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
  );
}
