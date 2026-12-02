// lib/widgets/uniyo_app_bar.dart
// Top navigation bar matching the UniYO web application.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import 'uniyo_avatar.dart';
import 'ai_collaborator_drawer.dart';
import 'notification_sheet.dart';

class UniYoLogo extends StatelessWidget {
  final double fontSize;
  final bool showSubtitle;

  const UniYoLogo({
    super.key,
    this.fontSize = 22,
    this.showSubtitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: const Color(0xFF0A66C2),
                ),
                children: const [
                  TextSpan(text: 'Uni'),
                  TextSpan(
                    text: 'Yo',
                    style: TextStyle(color: Color(0xFF0A66C2)),
                  ),
                ],
              ),
            ),
            // Graduation cap over the 'i'
            Positioned(
              top: -fontSize * 0.45,
              left: fontSize * 0.88,
              child: Icon(
                Icons.school,
                size: fontSize * 0.65,
                color: const Color(0xFF0A66C2),
              ),
            ),
          ],
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 2),
          Text(
            'INTEGRATED STUDENT & INVESTOR HUB',
            style: TextStyle(
              fontSize: fontSize * 0.35,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ],
    );
  }
}

class UniYoAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final VoidCallback? onProfileTap;
  final VoidCallback? onLogout;

  const UniYoAppBar({
    super.key,
    this.onProfileTap,
    this.onLogout,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  String _getAiAssistantTitle(String role) {
    switch (role) {
      case 'professor':
        return 'AI Faculty';
      case 'business':
        return 'AI Investor';
      case 'admin':
        return 'AI Admin';
      case 'student':
      default:
        return 'AI Collaborator';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).value;
    final notifs = ref.watch(notificationsProvider).value ?? [];
    final unreadCount = notifs.where((n) => !n.isRead).length;
    final role = user?.role ?? 'student';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              // Logo
              const UniYoLogo(fontSize: 22),

              const Spacer(),

              // AI Collaborator Button (vibrant purple-indigo gradient)
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => AiCollaboratorDrawer(currentUser: user),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4F46E5), Color(0xFF2563EB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4F46E5).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 16),
                      const SizedBox(width: 5),
                      Text(
                        _getAiAssistantTitle(role),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Notifications Bell with Badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF475569), size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const NotificationSheet(),
                      );
                    },
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Color(0xFFEF4444),
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          unreadCount > 9 ? '9+' : '$unreadCount',
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(width: 8),

              // User Avatar
              if (user != null)
                GestureDetector(
                  onTap: onProfileTap,
                  child: UniYoAvatar(
                    avatarUrl: user.avatar,
                    name: user.name,
                    radius: 16,
                    showOnlineIndicator: true,
                  ),
                ),

              const SizedBox(width: 6),

              // Logout Button
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Color(0xFF64748B), size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                tooltip: 'Log out',
                onPressed: onLogout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
