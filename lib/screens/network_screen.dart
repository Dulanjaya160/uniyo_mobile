// lib/screens/network_screen.dart
// Sri Lankan Student Network matching UniYO web application.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/uniyo_avatar.dart';
import '../widgets/verified_badge.dart';
import '../widgets/user_profile_modal.dart';

class NetworkScreen extends ConsumerStatefulWidget {
  const NetworkScreen({super.key});

  @override
  ConsumerState<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends ConsumerState<NetworkScreen> {
  int _activeTab = 0; // 0: Discover, 1: My Network
  String _searchQuery = '';
  final Set<String> _connectedIds = {};

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(networkProvider);
    final currentUser = ref.watch(authProvider).value;

    return RefreshIndicator(
      onRefresh: () => ref.read(networkProvider.notifier).refresh(),
      color: const Color(0xFF0A66C2),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.hub_outlined, color: Color(0xFF0A66C2), size: 24),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Discover & Manage Network',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF0F172A)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Connect with Sri Lankan peers across all 43 state and defense universities.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: const InputDecoration(
                      hintText: 'Search by name, university, or skill...',
                      hintStyle: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                      prefixIcon: Icon(Icons.search, size: 18, color: Color(0xFF94A3B8)),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Tabs: Discover vs My Network
          usersAsync.when(
            data: (users) {
              final others = users.where((u) => u.id != currentUser?.id).toList();
              final discoverList = others.where((u) => !_connectedIds.contains(u.id)).toList();
              final myNetworkList = others.where((u) => _connectedIds.contains(u.id)).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ActionChip(
                        label: Text('Discover (${discoverList.length})'),
                        backgroundColor: _activeTab == 0 ? const Color(0xFF0A66C2) : const Color(0xFFF1F5F9),
                        labelStyle: TextStyle(
                          color: _activeTab == 0 ? Colors.white : const Color(0xFF334155),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        onPressed: () => setState(() => _activeTab = 0),
                      ),
                      const SizedBox(width: 8),
                      ActionChip(
                        label: Text('My Network (${myNetworkList.length})'),
                        backgroundColor: _activeTab == 1 ? const Color(0xFF0A66C2) : const Color(0xFFF1F5F9),
                        labelStyle: TextStyle(
                          color: _activeTab == 1 ? Colors.white : const Color(0xFF334155),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        onPressed: () => setState(() => _activeTab = 1),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // User Cards
                  _buildUserCardsList(_activeTab == 0 ? discoverList : myNetworkList),
                ],
              );
            },
            loading: () => const Center(
              child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator(color: Color(0xFF0A66C2))),
            ),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCardsList(List<UserModel> list) {
    final filtered = list.where((u) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return u.name.toLowerCase().contains(q) ||
          (u.university?.toLowerCase().contains(q) ?? false) ||
          (u.degree?.toLowerCase().contains(q) ?? false) ||
          u.skills.any((s) => s.toLowerCase().contains(q));
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: const [
              Icon(Icons.people_outline, size: 48, color: Colors.grey),
              SizedBox(height: 12),
              Text('No connections found in this list.', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (ctx, i) => _buildUserNetworkCard(filtered[i]),
    );
  }

  Widget _buildUserNetworkCard(UserModel u) {
    final isConnected = _connectedIds.contains(u.id);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Top Gradient Header Bar
          Container(
            height: 48,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          Transform.translate(
            offset: const Offset(0, -24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: UniYoAvatar(avatarUrl: u.avatar, name: u.name, radius: 26),
                  ),

                  const SizedBox(height: 6),

                  // Name & Verified Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          u.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      if (u.verified) ...[
                        const SizedBox(width: 4),
                        const VerifiedBadge(size: 14),
                      ],
                    ],
                  ),

                  // Degree
                  if (u.degree != null || u.title != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      (u.degree ?? u.title)!,
                      style: const TextStyle(color: Color(0xFF0A66C2), fontSize: 12, fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                    ),
                  ],

                  // University
                  if (u.university != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      u.university!,
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                      textAlign: TextAlign.center,
                    ),
                  ],

                  // Bio Quote
                  if (u.bio != null && u.bio!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '"${u.bio!}"',
                      style: const TextStyle(fontStyle: FontStyle.italic, color: Color(0xFF475569), fontSize: 12),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  const SizedBox(height: 14),

                  // Buttons: View Profile & Connect
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.visibility_outlined, size: 14),
                          label: const Text('View Profile', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF334155),
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (_) => UserProfileModal(user: u),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: Icon(isConnected ? Icons.check : Icons.person_add_outlined, size: 14),
                          label: Text(isConnected ? 'Connected ✓' : 'Connect', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isConnected ? const Color(0xFFD1FAE5) : const Color(0xFF0A66C2),
                            foregroundColor: isConnected ? const Color(0xFF065F46) : Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          onPressed: () {
                            setState(() {
                              if (isConnected) {
                                _connectedIds.remove(u.id);
                                ref.read(networkProvider.notifier).disconnect(u.id);
                              } else {
                                _connectedIds.add(u.id);
                                ref.read(networkProvider.notifier).connect(u.id);
                              }
                            });
                          },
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
    );
  }
}
