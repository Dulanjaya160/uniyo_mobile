// lib/screens/feed_screen.dart
// Community Feed matching UniYO web application.

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/uniyo_avatar.dart';
import '../widgets/verified_badge.dart';
import '../widgets/user_profile_modal.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _postInputController = TextEditingController();
  final Set<String> _expandedComments = {};
  final Map<String, TextEditingController> _commentControllers = {};

  @override
  void dispose() {
    _postInputController.dispose();
    for (final c in _commentControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _showCreatePostModal() {
    final user = ref.read(authProvider).value;
    final contentCtrl = TextEditingController();
    final tagsCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      UniYoAvatar(avatarUrl: user?.avatar, name: user?.name ?? 'Me', radius: 20),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'You',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                          ),
                          Text(
                            user?.university ?? 'Sri Lanka',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: TextField(
                      controller: contentCtrl,
                      maxLines: 4,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Share research, ask for project partners, or announce news...',
                        hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                        border: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tagsCtrl,
                    style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                    decoration: InputDecoration(
                      labelText: 'Tags (e.g. AI, Flutter, Robotics)',
                      labelStyle: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      fillColor: const Color(0xFFF8FAFC),
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFF0A66C2), width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A66C2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      final text = contentCtrl.text.trim();
                      if (text.isEmpty) return;
                      final tags = tagsCtrl.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList();
                      ref.read(postsProvider.notifier).createPost(text, tags: tags);
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('Post', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).value;
    final postsAsync = ref.watch(postsProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(postsProvider.notifier).refresh(),
      color: const Color(0xFF0A66C2),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Student Mini Profile Card (matching web app left sidebar)
          if (user != null) _buildProfileSnippetCard(user),

          const SizedBox(height: 16),

          // Create Post Prompt Box
          _buildCreatePostBox(user),

          const SizedBox(height: 20),

          // Posts List
          postsAsync.when(
            data: (posts) {
              if (posts.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.dynamic_feed_outlined, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        const Text(
                          'No feed posts yet.',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Color(0xFF475569)),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Be the first to share research or start a discussion!',
                          style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: posts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) => _buildPostCard(posts[index], user),
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(color: Color(0xFF0A66C2)),
              ),
            ),
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Error loading posts: $e', style: const TextStyle(color: Colors.red)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSnippetCard(UserModel u) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            height: 54,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0A66C2), Color(0xFF3B82F6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -28),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: UniYoAvatar(avatarUrl: u.avatar, name: u.name, radius: 28),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      u.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                    ),
                    if (u.verified) ...[
                      const SizedBox(width: 6),
                      const VerifiedBadge(size: 15),
                    ],
                  ],
                ),
                if (u.university != null) ...[
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      u.university!,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                if (u.bio != null && u.bio!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      u.bio!,
                      style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Color(0xFF475569)),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _metricCol('${u.stats?.connections ?? 9}', 'Network'),
                      _metricCol('${u.stats?.projects ?? 3}', 'Projects'),
                      _metricCol('${u.stats?.posts ?? 2}', 'Posts'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCol(String count, String label) {
    return Column(
      children: [
        Text(count, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
      ],
    );
  }

  Widget _buildCreatePostBox(UserModel? u) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              UniYoAvatar(avatarUrl: u?.avatar, name: u?.name ?? 'You', radius: 18),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: _showCreatePostModal,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Text(
                      'Share research, ask for project partners, or announce news...',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.image_outlined, size: 18, color: Color(0xFF0A66C2)),
                label: const Text('Media', style: TextStyle(color: Color(0xFF475569), fontSize: 12)),
                onPressed: _showCreatePostModal,
              ),
              TextButton.icon(
                icon: const Icon(Icons.attach_file_outlined, size: 18, color: Color(0xFF10B981)),
                label: const Text('File', style: TextStyle(color: Color(0xFF475569), fontSize: 12)),
                onPressed: _showCreatePostModal,
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.send_rounded, size: 14),
                label: const Text('Post', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A66C2),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _showCreatePostModal,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPostCard(PostModel p, UserModel? currentUser) {
    final isExpanded = _expandedComments.contains(p.id);
    final isAuthor = currentUser?.id == p.author.id;

    if (!_commentControllers.containsKey(p.id)) {
      _commentControllers[p.id] = TextEditingController();
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Author
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => UserProfileModal(
                        user: UserModel(
                          id: p.author.id,
                          role: p.author.role ?? 'student',
                          name: p.author.name,
                          email: '',
                          university: p.author.university,
                          avatar: p.author.avatar,
                          skills: [],
                          verified: true,
                        ),
                      ),
                    );
                  },
                  child: UniYoAvatar(avatarUrl: p.author.avatar, name: p.author.name, radius: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              p.author.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const VerifiedBadge(size: 14),
                        ],
                      ),
                      Text(
                        '${p.author.university} • ${p.createdAt.isNotEmpty ? p.createdAt : "Recent"}',
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (isAuthor)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_horiz, color: Color(0xFF94A3B8)),
                    onSelected: (val) {
                      if (val == 'delete') {
                        ref.read(postsProvider.notifier).deletePost(p.id);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, color: Colors.red, size: 18),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red, fontSize: 13)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              p.content,
              style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B), height: 1.4),
            ),
          ),

          // Tags
          if (p.tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: p.tags.map((t) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '#$t',
                      style: const TextStyle(color: Color(0xFF0A66C2), fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          // Image if attached
          if (p.image != null && p.image!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildPostImage(p.image!),
          ],

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Actions Bar: Likes & Comments
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                // Like Button
                TextButton.icon(
                  icon: Icon(
                    p.isLiked ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                    size: 16,
                    color: p.isLiked ? const Color(0xFF0A66C2) : const Color(0xFF64748B),
                  ),
                  label: Text(
                    p.likesCount > 0 ? '${p.likesCount} Likes' : 'Like',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: p.isLiked ? FontWeight.bold : FontWeight.normal,
                      color: p.isLiked ? const Color(0xFF0A66C2) : const Color(0xFF64748B),
                    ),
                  ),
                  onPressed: () => ref.read(postsProvider.notifier).toggleLike(p.id),
                ),

                const SizedBox(width: 8),

                // Comment Button
                TextButton.icon(
                  icon: const Icon(Icons.mode_comment_outlined, size: 16, color: Color(0xFF64748B)),
                  label: Text(
                    p.commentsCount > 0 ? '${p.commentsCount} Comments' : 'Comment',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  onPressed: () {
                    setState(() {
                      if (isExpanded) {
                        _expandedComments.remove(p.id);
                      } else {
                        _expandedComments.add(p.id);
                      }
                    });
                  },
                ),
              ],
            ),
          ),

          // Comments Section
          if (isExpanded) ...[
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            Container(
              padding: const EdgeInsets.all(12),
              color: const Color(0xFFF8FAFC),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Existing comments
                  ...p.comments.map((c) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            UniYoAvatar(avatarUrl: c.authorAvatar, name: c.authorName, radius: 14),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.authorName,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      c.text,
                                      style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),

                  // Add comment input
                  Row(
                    children: [
                      UniYoAvatar(avatarUrl: currentUser?.avatar, name: currentUser?.name ?? 'Me', radius: 14),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: TextField(
                            controller: _commentControllers[p.id],
                            decoration: const InputDecoration(
                              hintText: 'Write a comment...',
                              hintStyle: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              isDense: true,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send_rounded, color: Color(0xFF0A66C2), size: 18),
                        onPressed: () {
                          final text = _commentControllers[p.id]?.text.trim() ?? '';
                          if (text.isEmpty) return;
                          ref.read(postsProvider.notifier).addComment(p.id, text);
                          _commentControllers[p.id]?.clear();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPostImage(String raw) {
    if (raw.startsWith('http')) {
      return Image.network(
        raw,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }
    try {
      final b64 = raw.contains('base64,') ? raw.split('base64,').last.trim() : raw;
      final bytes = base64Decode(b64);
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    } catch (_) {
      return const SizedBox.shrink();
    }
  }
}
