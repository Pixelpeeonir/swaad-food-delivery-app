import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_data_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_theme.dart';
import '../../widgets/fade_slide.dart';
import '../admin/admin_home_screen.dart';
import 'addresses_screen.dart';
import 'favourites_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editProfile(BuildContext context) async {
    final data = context.read<UserDataProvider>();
    final auth = context.read<AuthProvider>();
    final profile = await data.getProfile();
    if (!context.mounted) return;

    final nameCtrl = TextEditingController(
      text: (profile['name'] ?? auth.user?.displayName ?? '').toString(),
    );
    final phoneCtrl = TextEditingController(
      text: (profile['phone'] ?? '').toString(),
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Profile edit karo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Naam'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Mobile number'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final nav = Navigator.of(ctx);
              await data.updateProfile(
                name: nameCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
              );
              await auth.user?.updateDisplayName(nameCtrl.text.trim());
              nav.pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    phoneCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthProvider>().user;
    final themeProvider = context.watch<ThemeProvider>();
    final isAdmin = context.watch<UserDataProvider>().isAdmin;
    final name = (user?.displayName ?? '').trim();

    Widget tile(
      IconData icon,
      String title,
      VoidCallback onTap, {
      Widget? trailing,
    }) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: AppTheme.softShadow(context),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                trailing ??
                    const Icon(Icons.chevron_right_rounded, color: Colors.grey),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          children: [
            FadeSlide(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 46,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '🙂',
                      style: const TextStyle(
                        fontSize: 40,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name.isNotEmpty ? name : 'Swaad user',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(user?.email ?? '', style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: 26),
            FadeSlide(
              delayMs: 120,
              child: Column(
                children: [
                  if (isAdmin)
                    tile(
                      Icons.admin_panel_settings_outlined,
                      'Admin Panel',
                      () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AdminHomeScreen(),
                          ),
                        );
                      },
                    ),
                  tile(
                    Icons.edit_outlined,
                    'Profile edit karo',
                    () => _editProfile(context),
                  ),
                  tile(Icons.location_on_outlined, 'Mere addresses', () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AddressesScreen(),
                      ),
                    );
                  }),
                  tile(Icons.favorite_border_rounded, 'Meri favourites', () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const FavouritesScreen(),
                      ),
                    );
                  }),
                  tile(
                    Icons.dark_mode_outlined,
                    'Dark mode',
                    () => context.read<ThemeProvider>().toggle(),
                    trailing: Switch(
                      value: themeProvider.isDark,
                      activeThumbColor: AppColors.primary,
                      onChanged: (_) => context.read<ThemeProvider>().toggle(),
                    ),
                  ),
                  tile(
                    Icons.logout_rounded,
                    'Logout',
                    () => context.read<AuthProvider>().signOut(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FadeSlide(
              delayMs: 240,
              child: Column(
                children: [
                  Text('Swaad v1.0', style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    'Founder: Er. Saloni Verma',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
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
