// lib/screens/profile_screen.dart
// User Profile screen matching UniYO web application.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/uniyo_avatar.dart';
import '../widgets/verified_badge.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  void _showEditProfileModal(UserModel u) {
    final nameCtrl = TextEditingController(text: u.name);
    final bioCtrl = TextEditingController(text: u.bio ?? '');
    final skillsCtrl = TextEditingController(text: u.skills.join(', '));
    final degreeCtrl = TextEditingController(text: u.degree ?? '');
    final facultyCtrl = TextEditingController(text: u.faculty ?? '');
    final uniCtrl = TextEditingController(text: u.university ?? '');
    final titleCtrl = TextEditingController(text: u.title ?? '');
    final companyCtrl = TextEditingController(text: u.company ?? '');
    final industryCtrl = TextEditingController(text: u.industry ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
              child: Row(
                children: [
                  const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                  const Spacer(),
                  IconButton(icon: const Icon(Icons.close, color: Color(0xFF64748B)), onPressed: () => Navigator.of(ctx).pop()),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
                  const SizedBox(height: 12),
                  if (u.role == 'business') ...[
                    TextField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'Company / Fund Name')),
                    const SizedBox(height: 12),
                    TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title / Designation')),
                    const SizedBox(height: 12),
                    TextField(controller: industryCtrl, decoration: const InputDecoration(labelText: 'Industry / Focus Area')),
                    const SizedBox(height: 12),
                  ] else ...[
                    TextField(controller: uniCtrl, decoration: const InputDecoration(labelText: 'University / Institution')),
                    const SizedBox(height: 12),
                    TextField(controller: degreeCtrl, decoration: const InputDecoration(labelText: 'Degree / Program')),
                    const SizedBox(height: 12),
                    TextField(controller: facultyCtrl, decoration: const InputDecoration(labelText: 'Faculty / Department')),
                    const SizedBox(height: 12),
                  ],
                  TextField(controller: bioCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Bio / Headline')),
                  const SizedBox(height: 12),
                  TextField(
                    controller: skillsCtrl,
                    decoration: InputDecoration(
                      labelText: u.role == 'business' ? 'Investment Sectors & Expertise (comma separated)' : 'Skills (comma separated)',
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A66C2),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      final updatedSkills = skillsCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
                      await ref.read(authProvider.notifier).updateUser({
                        'name': nameCtrl.text.trim(),
                        'bio': bioCtrl.text.trim(),
                        'skills': updatedSkills,
                        'degree': degreeCtrl.text.trim(),
                        'faculty': facultyCtrl.text.trim(),
                        'university': uniCtrl.text.trim(),
                        'title': titleCtrl.text.trim(),
                        'company': companyCtrl.text.trim(),
                        'industry': industryCtrl.text.trim(),
                      });
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profile updated successfully!')),
                        );
                      }
                    },
                    child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).value;

    if (user == null) {
      return const Center(child: Text('No active user logged in.'));
    }

    final allPosts = ref.watch(postsProvider).value ?? [];
    final userPosts = allPosts.where((p) => p.author.id == user.id).toList();

    // Primary Title (Degree or Title or Company)
    final primaryTitle = user.degree ?? user.title ?? user.company;

    // Organization / University / Faculty / Industry
    final orgParts = [
      if (user.university != null && user.university!.isNotEmpty) user.university!,
      if (user.faculty != null && user.faculty!.isNotEmpty) user.faculty!,
      if (user.industry != null && user.industry!.isNotEmpty) user.industry!,
    ];

    // ID & Role
    final roleParts = [
      if (user.studentId != null && user.studentId!.isNotEmpty) 'Student ID: ${user.studentId}',
      if (user.role.isNotEmpty) 'Role: ${user.role}',
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Top Profile Card matching web ProfileView
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner
              Container(
                height: 120,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1D4ED8), Color(0xFF1E3A8A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),

              Transform.translate(
                offset: const Offset(0, -45),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar & Actions Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: UniYoAvatar(avatarUrl: user.avatar, name: user.name, radius: 44),
                          ),
                          const Spacer(),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.edit_outlined, size: 14),
                            label: const Text('Edit Profile', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF0A66C2),
                              side: const BorderSide(color: Color(0xFF0A66C2)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            ),
                            onPressed: () => _showEditProfileModal(user),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.logout, size: 14, color: Colors.red),
                            label: const Text('Logout', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.red)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFFCA5A5)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            ),
                            onPressed: () async {
                              await ref.read(authProvider.notifier).logout();
                              if (context.mounted) context.go('/login');
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Name + Verified Badge
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user.name,
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                          ),
                          if (user.verified) ...[
                            const SizedBox(width: 6),
                            const VerifiedBadge(size: 20),
                          ],
                        ],
                      ),

                      if (primaryTitle != null && primaryTitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          primaryTitle,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF334155), fontWeight: FontWeight.w600),
                        ),
                      ],

                      if (orgParts.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          orgParts.join(' • '),
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],

                      if (roleParts.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          roleParts.join(' • '),
                          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                        ),
                      ],

                      // Bio
                      if (user.bio != null && user.bio!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          user.bio!,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.4),
                        ),
                      ],

                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 14),

                      // Metrics Row
                      Row(
                        children: [
                          _statItem('${user.stats?.connections ?? 9}', 'Connections'),
                          _statItem('${user.stats?.projects ?? 3}', 'Projects'),
                          _statItem('${user.stats?.posts ?? userPosts.length}', 'Posts'),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: user.verified ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: user.verified ? const Color(0xFF6EE7B7) : const Color(0xFFFCD34D),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  user.verified ? Icons.shield_outlined : Icons.hourglass_top,
                                  size: 14,
                                  color: user.verified ? const Color(0xFF059669) : const Color(0xFFD97706),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  user.verified ? 'Verified' : 'Pending review',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: user.verified ? const Color(0xFF059669) : const Color(0xFFD97706),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Skills / Sectors Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.role == 'business' ? 'Investment Sectors & Expertise' : 'Skills',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 12),
              if (user.skills.isEmpty)
                const Text('No skills listed. Click "Edit Profile" to add.', style: TextStyle(color: Colors.grey, fontSize: 12))
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: user.skills.map((s) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Text(
                        s,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0A66C2)),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Your Posts Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your Posts (${userPosts.length})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (userPosts.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text('You have not posted yet.', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: userPosts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final post = userPosts[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                post.createdAt,
                                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                      title: const Text('Delete Post'),
                                      content: const Text('Are you sure you want to delete this post?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                                        TextButton(
                                          onPressed: () => Navigator.pop(c, true),
                                          child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    await ref.read(postsProvider.notifier).deletePost(post.id);
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(post.content, style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B), height: 1.4)),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.thumb_up_alt_outlined, size: 14, color: Color(0xFF64748B)),
                              const SizedBox(width: 4),
                              Text('${post.likesCount} Likes', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              const SizedBox(width: 16),
                              const Icon(Icons.comment_outlined, size: 14, color: Color(0xFF64748B)),
                              const SizedBox(width: 4),
                              Text('${post.commentsCount} Comments', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statItem(String count, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(count, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}
