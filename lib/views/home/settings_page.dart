import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../../controllers/settings_controller.dart';
import '../../services/language_service.dart';
import '../../services/translations.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Couleurs de l'app - Thème Bleu Ciel
  static const Color primaryColor = Color(0xFF7777EE);
  static const Color primaryLight = Color(0xFF9999FF);
  
  final user = FirebaseAuth.instance.currentUser;

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: primaryColor),
            const SizedBox(width: 10),
            Text(tr(context, "about")),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Study with Me',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text('Version 1.0.0', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 20),
            Text(
              tr(context, "about_description"),
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            const Text(
              'Développé par:\nChaima Hamdaoui\nFarah Ben Nacer',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              tr(context, "close"),
              style: const TextStyle(color: primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsController>(context);
    final langService = Provider.of<LanguageService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr(context, "settings"),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileSection(),
            const SizedBox(height: 25),

            _buildSettingsSection(
              tr(context, "general"),
              Icons.settings_outlined,
              [
                _buildSwitchTile(
                  tr(context, "dark_mode"),
                  Icons.dark_mode,
                  settings.darkMode,
                  settings.toggleDarkMode,
                ),
                _buildSwitchTile(
                  tr(context, "notifications"),
                  Icons.notifications_outlined,
                  settings.notifications,
                  settings.toggleNotifications,
                ),
                _buildSwitchTile(
                  tr(context, "sound_effects"),
                  Icons.volume_up,
                  settings.soundEffects,
                  settings.toggleSoundEffects,
                ),
                _buildSwitchTile(
                  tr(context, "vibration"),
                  Icons.vibration,
                  settings.vibration,
                  settings.toggleVibration,
                ),
              ],
            ),

            const SizedBox(height: 25),

            _buildSettingsSection(
              tr(context, "account"),
              Icons.person_outline,
              [
                _buildActionTile(
                  tr(context, "edit_profile"),
                  Icons.edit_outlined,
                  () => Navigator.pushNamed(context, '/edit-profile'),
                ),
                _buildActionTile(
                  tr(context, "change_password"),
                  Icons.lock_outline,
                  () => Navigator.pushNamed(context, '/change-password'),
                ),
                _buildActionTile(
                  tr(context, "language"),
                  Icons.language,
                  () => Navigator.pushNamed(context, '/language'),
                  trailing: Text(
                    langService.currentLanguage == "fr"
                        ? "Français"
                        : langService.currentLanguage == "en"
                        ? "English"
                        : "العربية",
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            _buildSettingsSection(tr(context, "support"), Icons.support_agent, [
              _buildActionTile(
                tr(context, "help_center"),
                Icons.help_outline,
                () => Navigator.pushNamed(context, '/help-center'),
              ),
              _buildActionTile(
                tr(context, "contact_us"),
                Icons.email_outlined,
                () => Navigator.pushNamed(context, '/contact'),
              ),
              _buildActionTile(
                tr(context, "about"),
                Icons.info_outline,
                _showAboutDialog,
              ),
            ]),

            const SizedBox(height: 25),
            _buildLogoutButton(),
          ],
        ),
      ),
    );
  }

  // -----------------------------------------------------------
  // WIDGETS
  // -----------------------------------------------------------

  Widget _buildProfileSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.white,
            child: Text(
              user?.email?[0].toUpperCase() ?? 'U',
              style: const TextStyle(
                fontSize: 30,
                color: primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 20),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.displayName ?? 'Utilisateur',
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  user?.email ?? '',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(
    String title,
    IconData icon,
    List<Widget> items,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, color: primaryColor),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...items,
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    IconData icon,
    bool value,
    Function(bool) onChanged,
  ) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey),
      title: Text(title),
      trailing: Switch(
        value: value,
        activeTrackColor: primaryLight, // Correction: activeColor deprecated
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primaryColor;
          }
          return null;
        }),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildActionTile(
    String title,
    IconData icon,
    VoidCallback onTap, {
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey),
      title: Text(title),
      trailing:
          trailing ??
          Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
      onTap: onTap,
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(tr(context, "logout")),
              content: Text(tr(context, "logout_confirm")),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(tr(context, "cancel")),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _logout();
                  },
                  child: Text(
                    tr(context, "logout"),
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout, color: Colors.red),
              const SizedBox(width: 10),
              Text(
                tr(context, "logout"),
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}