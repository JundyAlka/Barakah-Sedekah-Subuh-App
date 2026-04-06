import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _biometric = false;
  bool _notifications = true;
  bool _collaborativeAlerts = true;

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(Icons.arrow_back_rounded, color: Theme.of(context).colorScheme.onSurface),
                    ),
                    const SizedBox(width: 14),
                    Text('⚙️ Pengaturan',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 20, fontWeight: FontWeight.w700)),
                  ],
                ).animate().fadeIn(duration: 400.ms),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Security Section
                  _SectionTitle('🔒 Keamanan'),
                  _SettingsTile(
                    icon: Icons.fingerprint_rounded,
                    title: 'Kunci Biometrik',
                    subtitle: 'Gunakan sidik jari / wajah untuk membuka aplikasi',
                    trailing: Switch(
                      value: _biometric,
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        setState(() => _biometric = v);
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Notification Section
                  _SectionTitle('🔔 Notifikasi'),
                  _SettingsTile(
                    icon: Icons.notifications_rounded,
                    title: 'Notifikasi Aktif',
                    subtitle: 'Terima pengingat sedekah harian',
                    trailing: Switch(
                      value: _notifications,
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        setState(() => _notifications = v);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  _SettingsTile(
                    icon: Icons.group_rounded,
                    title: 'Notifikasi Kolaborasi',
                    subtitle: 'Notif saat teman circle melakukan sedekah',
                    trailing: Switch(
                      value: _collaborativeAlerts,
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        setState(() => _collaborativeAlerts = v);
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Appearance Section
                  _SectionTitle('🎨 Tampilan'),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.palette_rounded, color: AppColors.primaryGreenLight, size: 20),
                            const SizedBox(width: 10),
                            Text('Tema', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 15)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _ThemeOption('Gelap', 'dark', Icons.dark_mode_rounded, 
                                ref.watch(themeControllerProvider) == ThemeMode.dark,
                                () => ref.read(themeControllerProvider.notifier).setThemeMode(ThemeMode.dark)),
                            const SizedBox(width: 10),
                            _ThemeOption('Terang', 'light', Icons.light_mode_rounded, 
                                ref.watch(themeControllerProvider) == ThemeMode.light,
                                () => ref.read(themeControllerProvider.notifier).setThemeMode(ThemeMode.light)),
                            const SizedBox(width: 10),
                            _ThemeOption('Otomatis', 'system', Icons.brightness_auto_rounded, 
                                ref.watch(themeControllerProvider) == ThemeMode.system,
                                () => ref.read(themeControllerProvider.notifier).setThemeMode(ThemeMode.system)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // About Section
                  _SectionTitle('ℹ️ Tentang'),
                  _SettingsTile(
                    icon: Icons.info_outline_rounded,
                    title: 'Versi Aplikasi',
                    subtitle: '1.0.0',
                    trailing: null,
                  ),
                  const SizedBox(height: 8),
                  _SettingsTile(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Kebijakan Privasi',
                    subtitle: null,
                    onTap: () {},
                    trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white38),
                  ),
                  const SizedBox(height: 8),
                  _SettingsTile(
                    icon: Icons.delete_outline_rounded,
                    title: 'Hapus Akun',
                    subtitle: 'Tindakan ini tidak dapat dibatalkan',
                    titleColor: AppColors.error,
                    onTap: () => context.showSnackBar('Fitur akan segera tersedia.'),
                    trailing: Icon(Icons.chevron_right_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
                  ),

                  const SizedBox(height: 32),
                ].asMap().entries.map((e) => e.value
                    .animate(delay: Duration(milliseconds: e.key * 30))
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.05)
                ).toList()),
              ),
            ),

            SliverToBoxAdapter(child: const SizedBox(height: AppSizes.xl)),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 13, fontWeight: FontWeight.w600)),
  );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: titleColor ?? AppColors.primaryGreenLight, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: titleColor ?? Theme.of(context).colorScheme.onSurface, fontSize: 15)),
                  if (subtitle != null)
                    Text(subtitle!, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4), fontSize: 12)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  const _ThemeOption(this.label, this.value, this.icon, this.isSelected, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: 200.ms,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryGreenLight : Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? Colors.transparent : Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.white.withOpacity(0.4), size: 20),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white.withOpacity(0.4),
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
            ],
          ),
        ),
      ),
    );
  }
}
