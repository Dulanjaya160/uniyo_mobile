// lib/widgets/user_profile_modal.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import 'uniyo_avatar.dart';
import 'verified_badge.dart';

class UserProfileModal extends ConsumerStatefulWidget {
  final UserModel user;

  const UserProfileModal({super.key, required this.user});

  @override
  ConsumerState<UserProfileModal> createState() => _UserProfileModalState();
}

class _UserProfileModalState extends ConsumerState<UserProfileModal> {
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    final currentMe = ref.watch(authProvider).value;
    final isMe = currentMe?.id == u.id;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Banner
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 90,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0A66C2), Color(0xFF1E3A8A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                Positioned(
                  bottom: -35,
                  left: 20,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: UniYoAvatar(
                      avatarUrl: u.avatar,
                      name: u.name,
                      radius: 36,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 44),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          u.name,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                      ),
                      if (u.verified) ...[
                        const SizedBox(width: 6),
                        const VerifiedBadge(size: 16),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  if (u.university != null)
                    Text(
                      u.university!,
                      style: const TextStyle(color: Color(0xFF0A66C2), fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  if (u.degree != null || u.title != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      (u.degree ?? u.title)!,
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                    ),
                  ],
                  if (u.studentId != null && u.studentId!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'ID: ${u.studentId} • Role: ${u.role}',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (u.bio != null && u.bio!.isNotEmpty) ...[
                    Text(
                      u.bio!,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (u.skills.isNotEmpty) ...[
                    const Text(
                      'Skills & Specializations',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: u.skills.map((s) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Text(
                            s,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF334155)),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (!isMe)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: Icon(_isConnected ? Icons.check : Icons.person_add_outlined, size: 16),
                        label: Text(_isConnected ? 'Connected' : 'Connect'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isConnected ? const Color(0xFFE2E8F0) : const Color(0xFF0A66C2),
                          foregroundColor: _isConnected ? const Color(0xFF334155) : Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          setState(() => _isConnected = !_isConnected);
                          if (_isConnected) {
                            ref.read(networkProvider.notifier).connect(u.id);
                          } else {
                            ref.read(networkProvider.notifier).disconnect(u.id);
                          }
                        },
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
