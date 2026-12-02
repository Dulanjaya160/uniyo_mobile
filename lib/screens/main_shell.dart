// lib/screens/main_shell.dart
// Main responsive application shell matching the UniYO web platform navigation.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../widgets/uniyo_app_bar.dart';

// Screens
import 'feed_screen.dart';
import 'collaborate_screen.dart';
import 'professors_screen.dart';
import 'jobs_screen.dart';
import 'network_screen.dart';
import 'profile_screen.dart';

// Business Screens
import 'business/business_screen.dart';

// URL Launcher for Web Admin Portal
import 'package:url_launcher/url_launcher.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentTabIndex = 0;
  String? _lastRole;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) context.go('/login');
          });
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final role = user.role;
        final tabs = _getTabsForRole(role);

        if (_lastRole != role) {
          _lastRole = role;
          _currentTabIndex = 0;
        }

        final safeIndex = _currentTabIndex < tabs.length ? _currentTabIndex : 0;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: UniYoAppBar(
            onProfileTap: () {
              // Switch to profile tab
              final profIdx = tabs.indexWhere((t) => t.id == 'profile');
              if (profIdx != -1) setState(() => _currentTabIndex = profIdx);
            },
            onLogout: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
          body: tabs[safeIndex].builder(),
          bottomNavigationBar: _buildBottomNav(tabs, safeIndex),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }

  Widget _buildBottomNav(List<_RoleTab> tabs, int currentIndex) {
    Widget buildTabItem(_RoleTab tab, int index) {
      final isSelected = index == currentIndex;
      return InkWell(
        onTap: () => setState(() => _currentTabIndex = index),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? tab.selectedIcon : tab.icon,
                size: 22,
                color: isSelected ? const Color(0xFF0A66C2) : const Color(0xFF64748B),
              ),
              const SizedBox(height: 3),
              Text(
                tab.label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? const Color(0xFF0A66C2) : const Color(0xFF64748B),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: tabs.length <= 6
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(
                    tabs.length,
                    (index) => Expanded(child: buildTabItem(tabs[index], index)),
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: List.generate(
                      tabs.length,
                      (index) => SizedBox(
                        width: 72,
                        child: buildTabItem(tabs[index], index),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  List<_RoleTab> _getTabsForRole(String role) {
    switch (role) {
      case 'business':
        return [
          _RoleTab(
            id: 'feed',
            label: 'Home',
            icon: Icons.home_outlined,
            selectedIcon: Icons.home,
            builder: () => const FeedScreen(),
          ),
          _RoleTab(
            id: 'enterprise',
            label: 'Enterprise',
            icon: Icons.corporate_fare_outlined,
            selectedIcon: Icons.corporate_fare,
            builder: () => const BusinessScreen(),
          ),
          _RoleTab(
            id: 'collaborate',
            label: 'Collaborate',
            icon: Icons.people_outline,
            selectedIcon: Icons.people,
            builder: () => const CollaborateScreen(),
          ),
          _RoleTab(
            id: 'jobs',
            label: 'Jobs',
            icon: Icons.business_center_outlined,
            selectedIcon: Icons.business_center,
            builder: () => const JobsScreen(),
          ),
          _RoleTab(
            id: 'network',
            label: 'Network',
            icon: Icons.hub_outlined,
            selectedIcon: Icons.hub,
            builder: () => const NetworkScreen(),
          ),
          _RoleTab(
            id: 'profile',
            label: 'Profile',
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            builder: () => const ProfileScreen(),
          ),
        ];

      case 'admin':
        return [
          _RoleTab(
            id: 'web_admin',
            label: 'Web Admin',
            icon: Icons.admin_panel_settings_outlined,
            selectedIcon: Icons.admin_panel_settings,
            builder: () => const AdminWebPortalScreen(),
          ),
          _RoleTab(
            id: 'feed',
            label: 'Home',
            icon: Icons.home_outlined,
            selectedIcon: Icons.home,
            builder: () => const FeedScreen(),
          ),
          _RoleTab(
            id: 'profile',
            label: 'Profile',
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            builder: () => const ProfileScreen(),
          ),
        ];

      // Professor uses the same tabs as student:
      // Home, Collaborate, Professors, Jobs, Network, Profile.
      case 'professor':
      case 'student':
      default:
        return [
          _RoleTab(
            id: 'feed',
            label: 'Home',
            icon: Icons.home_outlined,
            selectedIcon: Icons.home,
            builder: () => const FeedScreen(),
          ),
          _RoleTab(
            id: 'collaborate',
            label: 'Collaborate',
            icon: Icons.people_outline,
            selectedIcon: Icons.people,
            builder: () => const CollaborateScreen(),
          ),
          _RoleTab(
            id: 'professors',
            label: 'Professors',
            icon: Icons.school_outlined,
            selectedIcon: Icons.school,
            builder: () => const ProfessorsScreen(),
          ),
          _RoleTab(
            id: 'jobs',
            label: 'Jobs',
            icon: Icons.business_center_outlined,
            selectedIcon: Icons.business_center,
            builder: () => const JobsScreen(),
          ),
          _RoleTab(
            id: 'network',
            label: 'Network',
            icon: Icons.hub_outlined,
            selectedIcon: Icons.hub,
            builder: () => const NetworkScreen(),
          ),
          _RoleTab(
            id: 'profile',
            label: 'Profile',
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            builder: () => const ProfileScreen(),
          ),
        ];
    }
  }
}

class _RoleTab {
  final String id;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget Function() builder;

  const _RoleTab({
    required this.id,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.builder,
  });
}

class AdminWebPortalScreen extends StatelessWidget {
  const AdminWebPortalScreen({super.key});

  Future<void> _launchWebAdmin(BuildContext context) async {
    final uri = Uri.parse('https://uniyo-eight.vercel.app');
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not launch https://uniyo-eight.vercel.app')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error launching URL: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.admin_panel_settings, size: 36, color: Color(0xFF0A66C2)),
              ),
              const SizedBox(height: 20),
              const Text(
                'UniYO Web Admin Portal',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                'Administrative governance (verifications, university curation, content moderation, and metrics) is managed directly via the official Web Admin Console.',
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A66C2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Open Web Admin Console', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                onPressed: () => _launchWebAdmin(context),
              ),
              const SizedBox(height: 14),
              const Text(
                'https://uniyo-eight.vercel.app',
                style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
