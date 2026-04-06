// invite_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shared_widgets.dart';

class InviteScreen extends StatelessWidget {
  final String circleId;
  const InviteScreen({super.key, required this.circleId});

  @override
  Widget build(BuildContext context) {
    // In real app this would come from Firestore
    const inviteCode = 'SEDKAH'; // placeholder
    const circleName = 'Circle Saya'; // placeholder

    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Column(
                  children: [
                    const Text('🔗 Undang Teman',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700))
                        .animate().fadeIn(duration: 400.ms),
                    const SizedBox(height: 8),
                    Text('Bagikan kode atau QR code berikut',
                        style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13))
                        .animate(delay: 50.ms).fadeIn(duration: 400.ms),
                    const SizedBox(height: 28),

                    // QR Code
                    GlassCard(
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: QrImageView(
                              data: 'sedekah://circle/$circleId?code=$inviteCode',
                              version: QrVersions.auto,
                              size: 180,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text('Scan QR Code', style: TextStyle(color: Colors.white54, fontSize: 13)),
                        ],
                      ),
                    ).animate(delay: 100.ms).fadeIn(duration: 600.ms).scaleXY(begin: 0.8, curve: Curves.elasticOut),

                    const SizedBox(height: 16),

                    // Invite Code Display
                    GlassCard(
                      child: Column(
                        children: [
                          Text('Kode Undangan', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: inviteCode.split('').map((char) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 44, height: 52,
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreenLight.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.primaryGreenLight.withOpacity(0.4)),
                              ),
                              child: Center(
                                child: Text(char,
                                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                              ),
                            ).animate(delay: Duration(milliseconds: inviteCode.indexOf(char) * 80)).fadeIn(duration: 300.ms).slideY(begin: -0.3)).toList(),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Copy
                              GestureDetector(
                                onTap: () {
                                  Clipboard.setData(const ClipboardData(text: inviteCode));
                                  HapticFeedback.lightImpact();
                                  context.showSnackBar('Kode disalin!');
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white.withOpacity(0.15)),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.copy_rounded, color: Colors.white, size: 16),
                                      SizedBox(width: 6),
                                      Text('Salin', style: TextStyle(color: Colors.white, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Share
                              GestureDetector(
                                onTap: () => Share.share(
                                    'Bergabung ke circle "$circleName" di Sedekah Subuh Harian! Gunakan kode: $inviteCode atau klik: sedekah://circle/$circleId'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                  decoration: BoxDecoration(
                                    gradient: AppColors.primaryGradient,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.share_rounded, color: Colors.white, size: 16),
                                      SizedBox(width: 6),
                                      Text('Bagikan', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ).animate(delay: 200.ms).fadeIn(duration: 500.ms),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
