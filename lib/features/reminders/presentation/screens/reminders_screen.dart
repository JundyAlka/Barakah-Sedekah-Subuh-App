import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  TimeOfDay _selectedTime = const TimeOfDay(hour: 4, minute: 30);
  bool _isActive = true;
  bool _collaborativeAlert = true;
  String _soundType = 'normal';
  final List<bool> _days = [true, true, true, true, true, true, true]; // Mon-Sun

  void _updateNotification() {
    final service = ref.read(notificationServiceProvider);
    if (_isActive) {
      service.scheduleDaily(
        id: 1,
        title: 'Barakah Fajar Reminders',
        body: 'Alhamdulillah sudah masuk waktu subuh, yuk kita mulai hari yang berkah dengan sedekah ✨',
        hour: _selectedTime.hour,
        minute: _selectedTime.minute,
      );
    } else {
      service.cancel(1);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (ctx, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppColors.primaryGreenLight,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      HapticFeedback.selectionClick();
      setState(() => _selectedTime = picked);
      _updateNotification();
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeStr = _selectedTime.format(context);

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
                    Text('⏰ Pengingat',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 20, fontWeight: FontWeight.w700)),
                  ],
                ).animate().fadeIn(duration: 400.ms),
              ),
            ),

            // Big Clock Display
            SliverToBoxAdapter(
              child: Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickTime,
                      child: Text(
                        timeStr,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 72,
                          fontWeight: FontWeight.w200,
                          letterSpacing: 4,
                        ),
                      ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(
                        duration: 2000.ms,
                        color: AppColors.primaryGreenLight.withOpacity(0.3),
                      ),
                    ),
                    Text('Ketuk untuk ubah waktu',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4), fontSize: 12)),
                  ],
                ),
              ).animate(delay: 100.ms).fadeIn(duration: 600.ms),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Main Toggle
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: GlassCard(
                  child: Row(
                    children: [
                      const Text('🔔', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Pengingat Aktif',
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600)),
                            Text('Ingatkan setiap hari pada waktunya',
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontSize: 12)),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isActive,
                        onChanged: (v) {
                          HapticFeedback.selectionClick();
                          setState(() => _isActive = v);
                          _updateNotification();
                        },
                      ),
                    ],
                  ),
                ).animate(delay: 200.ms).fadeIn(duration: 500.ms),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            // Day Selector
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hari Aktif', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']
                            .asMap()
                            .entries
                            .map((e) => GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _days[e.key] = !_days[e.key]);
                                  },
                                  child: AnimatedContainer(
                                    duration: 200.ms,
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: _days[e.key] ? AppColors.primaryGreenLight : Colors.white.withOpacity(0.06),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _days[e.key] ? Colors.transparent : Colors.white.withOpacity(0.12),
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(e.value,
                                          style: TextStyle(
                                              color: _days[e.key] ? Colors.white : Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                                              fontSize: 11,
                                              fontWeight: _days[e.key] ? FontWeight.w600 : FontWeight.w400)),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ).animate(delay: 300.ms).fadeIn(duration: 500.ms),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            // Sound Type
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Jenis Suara', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      ...['gentle', 'normal', 'urgent'].map((type) {
                        final labels = {'gentle': '🤫 Senyap', 'normal': '🔔 Normal', 'urgent': '📢 Keras'};
                        return RadioListTile<String>(
                          value: type,
                          groupValue: _soundType,
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            setState(() => _soundType = v!);
                          },
                          title: Text(labels[type]!, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14)),
                          activeColor: AppColors.primaryGreenLight,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        );
                      }),
                    ],
                  ),
                ).animate(delay: 400.ms).fadeIn(duration: 500.ms),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            // Collaborative Alerts
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: GlassCard(
                  child: Row(
                    children: [
                      const Text('👥', style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Notifikasi Kolaborasi', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600)),
                            Text('Dapat notif saat teman circle selesai sedekah',
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontSize: 12)),
                          ],
                        ),
                      ),
                      Switch(
                        value: _collaborativeAlert,
                        onChanged: (v) {
                          HapticFeedback.selectionClick();
                          setState(() => _collaborativeAlert = v);
                        },
                      ),
                    ],
                  ),
                ).animate(delay: 500.ms).fadeIn(duration: 500.ms),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSizes.xl)),
          ],
        ),
      ),
    );
  }
}
