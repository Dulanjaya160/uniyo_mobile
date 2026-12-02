// lib/screens/professors_screen.dart
// Professor Consultations & Research Masterclasses matching UniYO web app.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/uniyo_avatar.dart';
import '../widgets/verified_badge.dart';

class ProfessorsScreen extends ConsumerStatefulWidget {
  const ProfessorsScreen({super.key});

  @override
  ConsumerState<ProfessorsScreen> createState() => _ProfessorsScreenState();
}

class _ProfessorsScreenState extends ConsumerState<ProfessorsScreen> {
  String _searchQuery = '';
  ProfessorModel? _selectedProfessor;
  int _activeTab = 0; // 0: Learning & Consultations, 1: Reviews

  void _showBookConsultationModal(ProfessorModel prof) {
    final dateCtrl = TextEditingController(text: 'Tomorrow');
    final timeCtrl = TextEditingController(text: '10:00 AM');
    final topicCtrl = TextEditingController(text: 'Thesis and Machine Learning Guidance');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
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
                const Icon(Icons.calendar_today_rounded, color: Color(0xFF0A66C2)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Book Consultation with ${prof.name}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(prof.university, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx).pop()),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: topicCtrl,
              decoration: InputDecoration(
                labelText: 'Consultation Topic / Inquiries *',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: dateCtrl,
                    decoration: InputDecoration(
                      labelText: 'Date',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: timeCtrl,
                    decoration: InputDecoration(
                      labelText: 'Time Slot',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0A66C2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                await ref.read(professorsProvider.notifier).bookSession(
                      prof.id,
                      prof.name,
                      dateCtrl.text.trim(),
                      timeCtrl.text.trim(),
                      topicCtrl.text.trim(),
                    );
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Office hour session booked with ${prof.name}! Check your notifications.')),
                );
              },
              child: const Text('Confirm Booking', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showAskQuestionModal(ProfessorModel prof) {
    final qCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ask ${prof.name} a Question'),
        content: TextField(
          controller: qCtrl,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'e.g. What foundational mathematics do you recommend for transformer models?',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (qCtrl.text.trim().isEmpty) return;
              ref.read(professorsProvider.notifier).askQuestion(prof.id, qCtrl.text.trim());
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Question submitted to professor!')));
            },
            child: const Text('Submit Question'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profsAsync = ref.watch(professorsProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(professorsProvider.notifier).refresh(),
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
                    Icon(Icons.school, color: Color(0xFF0A66C2), size: 24),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Professor Consultations & Research Masterclasses',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Connect with Sri Lankan university lecturers for research guidance, thesis advising, and accredited courses.',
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
                      hintText: 'Search professors or universities...',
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

          // Professors List & Profile Detail
          profsAsync.when(
            data: (profs) {
              final filtered = profs.where((p) {
                if (_searchQuery.isEmpty) return true;
                final q = _searchQuery.toLowerCase();
                return p.name.toLowerCase().contains(q) ||
                    p.university.toLowerCase().contains(q) ||
                    p.title.toLowerCase().contains(q);
              }).toList();

              if (filtered.isEmpty) {
                return const Center(child: Text('No professors found.'));
              }

              final activeProf = _selectedProfessor ?? filtered.first;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AVAILABLE PROFESSORS',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B), letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 8),

                  // Horizontal selector of professors
                  SizedBox(
                    height: 90,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (ctx, i) {
                        final p = filtered[i];
                        final isSel = p.id == activeProf.id;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedProfessor = p),
                          child: Container(
                            width: 220,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSel ? const Color(0xFF0A66C2) : const Color(0xFFE2E8F0),
                                width: isSel ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                UniYoAvatar(avatarUrl: p.avatar, name: p.name, radius: 18),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              p.name,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const VerifiedBadge(size: 12),
                                        ],
                                      ),
                                      Text(
                                        p.university,
                                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Detail Card of Active Professor
                  _buildProfessorDetailCard(activeProf),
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

  Widget _buildProfessorDetailCard(ProfessorModel prof) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UniYoAvatar(avatarUrl: prof.avatar, name: prof.name, radius: 30),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  prof.name,
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const VerifiedBadge(size: 16),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${prof.title} • ${prof.university}',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.videocam_outlined, size: 14, color: Color(0xFF64748B)),
                              const SizedBox(width: 4),
                              Text('${prof.videos.length} videos', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                              const SizedBox(width: 12),
                              const Icon(Icons.star_outline, size: 14, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text('${prof.rating} (${prof.reviews.length})', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  prof.bio,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.calendar_month_outlined, size: 16),
                        label: const Text('Book consultation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A66C2),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _showBookConsultationModal(prof),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.help_outline, size: 16),
                      label: const Text('Ask Q&A', style: TextStyle(fontSize: 13)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0A66C2),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => _showAskQuestionModal(prof),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tabs: Learning & Consultations vs Reviews
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.grey.shade200),
                bottom: BorderSide(color: Colors.grey.shade200),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _activeTab = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _activeTab == 0 ? const Color(0xFF0A66C2) : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: Text(
                        'Learning & consultations',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: _activeTab == 0 ? FontWeight.bold : FontWeight.normal,
                          color: _activeTab == 0 ? const Color(0xFF0A66C2) : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _activeTab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _activeTab == 1 ? const Color(0xFF0A66C2) : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: Text(
                        'Reviews (${prof.reviews.length})',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: _activeTab == 1 ? FontWeight.bold : FontWeight.normal,
                          color: _activeTab == 1 ? const Color(0xFF0A66C2) : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: _activeTab == 0
                ? _buildCoursesSection(prof)
                : _buildReviewsSection(prof),
          ),
        ],
      ),
    );
  }

  Widget _buildCoursesSection(ProfessorModel prof) {
    // Default fallback sample courses if empty
    final videos = prof.videos.isNotEmpty
        ? prof.videos
        : [
            const ProfessorVideo(
              id: 'vid_1',
              title: 'Data Science Research Methodology for Undergraduates',
              duration: '35 min',
              price: 'LKR 1500',
              enrolledCount: 128,
            ),
            const ProfessorVideo(
              id: 'vid_2',
              title: 'Building Agentic AI Systems with Tool-Calling Orchestrations',
              duration: '42 min',
              price: 'Free',
              enrolledCount: 1,
            ),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Teaching videos & mini-courses',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
            ),
            Text('${videos.length} available', style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 12),
        ...videos.map((v) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 100,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0F172A),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: Color(0xFF0A66C2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow, color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${v.duration} • ${v.enrolledCount} enrolled', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                            Text(
                              v.price,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: v.price == 'Free' ? const Color(0xFF10B981) : const Color(0xFF0A66C2),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildReviewsSection(ProfessorModel prof) {
    if (prof.reviews.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: const [
              Icon(Icons.rate_review_outlined, color: Colors.grey, size: 36),
              SizedBox(height: 8),
              Text('No reviews yet', style: TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ),
        ),
      );
    }
    return Column(
      children: prof.reviews.map((r) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          title: Text(r.studentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          subtitle: Text(r.comment),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 16),
              Text('${r.rating}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
        ),
      )).toList(),
    );
  }
}
