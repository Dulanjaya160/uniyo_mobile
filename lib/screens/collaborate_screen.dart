// lib/screens/collaborate_screen.dart
// Collaboration Workspace matching UniYO web application.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/uniyo_avatar.dart';
import '../widgets/user_profile_modal.dart';

class CollaborateScreen extends ConsumerStatefulWidget {
  const CollaborateScreen({super.key});

  @override
  ConsumerState<CollaborateScreen> createState() => _CollaborateScreenState();
}

class _CollaborateScreenState extends ConsumerState<CollaborateScreen> {
  String _searchQuery = '';
  ProjectModel? _selectedProject;
  String _activeTab = 'overview';

  void _showCreateProjectModal() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final skillsCtrl = TextEditingController();
    final amountCtrl = TextEditingController(text: 'LKR 1,000,000');
    String whoCanJoin = 'all';
    String visibility = 'Public';
    bool seekingInvestment = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              height: MediaQuery.of(ctx).size.height * 0.88,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.rocket_launch, color: Color(0xFF0A66C2), size: 20),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Create Project',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF0F172A)),
                            ),
                            Text(
                              'Open to students across Sri Lankan campuses.',
                              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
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
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        TextField(
                          controller: titleCtrl,
                          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                          decoration: InputDecoration(
                            labelText: 'Project Title *',
                            labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                            fillColor: const Color(0xFFF8FAFC),
                            filled: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: descCtrl,
                          maxLines: 3,
                          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                          decoration: InputDecoration(
                            labelText: 'Description *',
                            labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                            fillColor: const Color(0xFFF8FAFC),
                            filled: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: skillsCtrl,
                          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                          decoration: InputDecoration(
                            labelText: 'Skills needed (comma separated) *',
                            hintText: 'e.g. Flutter, Python, IoT, React',
                            labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                            fillColor: const Color(0xFFF8FAFC),
                            filled: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Who can join?',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                        ),
                        Row(
                          children: [
                            Radio<String>(
                              value: 'all',
                              groupValue: whoCanJoin,
                              activeColor: const Color(0xFF0A66C2),
                              onChanged: (v) => setModalState(() => whoCanJoin = v!),
                            ),
                            const Text('All universities', style: TextStyle(fontSize: 13, color: Color(0xFF1E293B))),
                            const SizedBox(width: 16),
                            Radio<String>(
                              value: 'custom',
                              groupValue: whoCanJoin,
                              activeColor: const Color(0xFF0A66C2),
                              onChanged: (v) => setModalState(() => whoCanJoin = v!),
                            ),
                            const Text('Custom selection', style: TextStyle(fontSize: 13, color: Color(0xFF1E293B))),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Visibility',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                        ),
                        Row(
                          children: [
                            Radio<String>(
                              value: 'Public',
                              groupValue: visibility,
                              activeColor: const Color(0xFF0A66C2),
                              onChanged: (v) => setModalState(() => visibility = v!),
                            ),
                            const Text('Public', style: TextStyle(fontSize: 13, color: Color(0xFF1E293B))),
                            const SizedBox(width: 16),
                            Radio<String>(
                              value: 'Private',
                              groupValue: visibility,
                              activeColor: const Color(0xFF0A66C2),
                              onChanged: (v) => setModalState(() => visibility = v!),
                            ),
                            const Text('Private', style: TextStyle(fontSize: 13, color: Color(0xFF1E293B))),
                          ],
                        ),
                        const SizedBox(height: 12),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Seeking investment',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                          subtitle: const Text(
                            'Visible to accredited Sri Lankan enterprise investors',
                            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                          value: seekingInvestment,
                          activeColor: const Color(0xFF0A66C2),
                          onChanged: (v) => setModalState(() => seekingInvestment = v ?? false),
                        ),
                        if (seekingInvestment) ...[
                          const SizedBox(height: 8),
                          TextField(
                            controller: amountCtrl,
                            style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                            decoration: InputDecoration(
                              labelText: 'Target Investment Amount',
                              labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                              fillColor: const Color(0xFFF8FAFC),
                              filled: true,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0A66C2),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () async {
                            final title = titleCtrl.text.trim();
                            if (title.isEmpty) return;
                            final skills = skillsCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
                            await ref.read(projectsProvider.notifier).createProject(
                                  title: title,
                                  description: descCtrl.text.trim(),
                                  skillsNeeded: skills,
                                  whoCanJoin: whoCanJoin,
                                  visibility: visibility,
                                  seekingInvestment: seekingInvestment,
                                  investmentGoal: amountCtrl.text.trim(),
                                );
                            Navigator.of(ctx).pop();
                          },
                          child: const Text('Create Project', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ),
                      ],
                    ),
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
    if (_selectedProject != null) {
      return _buildProjectWorkspaceDetail(_selectedProject!);
    }

    final projectsAsync = ref.watch(projectsProvider);
    final user = ref.watch(authProvider).value;

    return RefreshIndicator(
      onRefresh: () => ref.read(projectsProvider.notifier).refresh(),
      color: const Color(0xFF0A66C2),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Collaboration Workspace',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Create cross-university projects, invite teammates and faculty advisors, and coordinate tasks.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('New Project', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A66C2),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  onPressed: _showCreateProjectModal,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Investor Activity Box (web app banner)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.monetization_on_outlined, color: Color(0xFFD97706), size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Investor activity on your projects',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF92400E)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Review pitch requests and schedule meetings with interested investors.',
                  style: TextStyle(fontSize: 11, color: Color(0xFFB45309)),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFEF3C7)),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text('Hotel management • Amja Tech PVT LTD', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('Approved', style: TextStyle(fontSize: 11, color: Color(0xFF059669), fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Search Field
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: const InputDecoration(
                hintText: 'Search projects by title or skill...',
                hintStyle: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                prefixIcon: Icon(Icons.search, size: 20, color: Color(0xFF94A3B8)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Projects List
          projectsAsync.when(
            data: (projects) {
              final filtered = projects.where((p) {
                if (_searchQuery.isEmpty) return true;
                final q = _searchQuery.toLowerCase();
                return p.title.toLowerCase().contains(q) ||
                    p.description.toLowerCase().contains(q) ||
                    p.skillsNeeded.any((s) => s.toLowerCase().contains(q));
              }).toList();

              if (filtered.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Center(
                    child: Column(
                      children: const [
                        Icon(Icons.hub_outlined, size: 48, color: Colors.grey),
                        SizedBox(height: 12),
                        Text('No projects found', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        SizedBox(height: 4),
                        Text('Click "New Project" to kickstart a collaboration.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) => _buildProjectCard(filtered[index], user),
              );
            },
            loading: () => const Center(
              child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator(color: Color(0xFF0A66C2))),
            ),
            error: (e, _) => Center(
              child: Padding(padding: const EdgeInsets.all(24), child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectCard(ProjectModel p, UserModel? currentUser) {
    return GestureDetector(
      onTap: () => setState(() => _selectedProject = p),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Badges & Traction
            Row(
              children: [
                // Visibility
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.public, size: 12, color: Color(0xFF059669)),
                      const SizedBox(width: 4),
                      Text(p.visibility.toUpperCase(), style: const TextStyle(fontSize: 10, color: Color(0xFF059669), fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Investment Badge
                if (p.seekingInvestment)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'INVEST • ${p.investmentGoal ?? "LKR 1,000,000"}',
                      style: const TextStyle(fontSize: 10, color: Color(0xFFD97706), fontWeight: FontWeight.bold),
                    ),
                  ),

                const Spacer(),

                // Traction Score
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Traction', style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8))),
                    Text(
                      '${p.tractionScore}/100',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF10B981)),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Title
            Text(
              p.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 4),
            Text(
              p.description,
              style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 12),

            // Skills pills
            if (p.skillsNeeded.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: p.skillsNeeded.map((s) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      s,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0A66C2)),
                    ),
                  );
                }).toList(),
              ),

            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),

            // Bottom: Team members & Advisor
            Row(
              children: [
                Text(
                  'Team (${p.members.length}):',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 6),
                ...p.members.take(3).map((m) => Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: UniYoAvatar(avatarUrl: m.avatar, name: m.name, radius: 10),
                    )),
                const Spacer(),
                if (p.advisor != null) ...[
                  const Icon(Icons.school, size: 14, color: Color(0xFF0A66C2)),
                  const SizedBox(width: 4),
                  Text(
                    p.advisor!.name,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF0A66C2), fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Project Workspace Detail View ──────────────────────────────────────────

  Widget _buildProjectWorkspaceDetail(ProjectModel project) {
    // Keep project updated from Riverpod state
    final allProjects = ref.watch(projectsProvider).value ?? [];
    final currentP = allProjects.firstWhere((p) => p.id == project.id, orElse: () => project);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(currentP.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _selectedProject = null),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  _subTabItem('overview', 'Overview', Icons.dashboard_outlined),
                  _subTabItem('tasks', 'Tasks (${currentP.tasks.length})', Icons.checklist_outlined),
                  _subTabItem('chat', 'Chat', Icons.chat_bubble_outline),
                  _subTabItem('team', 'Team (${currentP.members.length})', Icons.people_outline),
                  _subTabItem('meetings', 'Meetings (${currentP.meetings.length})', Icons.calendar_today_outlined),
                  _subTabItem('repos', 'Repos (${currentP.repositories.length})', Icons.code),
                  _subTabItem('docs', 'Docs (${currentP.documents.length})', Icons.description_outlined),
                  _subTabItem('activity', 'Activity', Icons.history),
                ],
              ),
            ),
          ),
        ),
      ),
      body: _buildSubTabContent(currentP),
    );
  }

  Widget _subTabItem(String id, String label, IconData icon) {
    final isSelected = _activeTab == id;
    return GestureDetector(
      onTap: () => setState(() => _activeTab = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? const Color(0xFF0A66C2) : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? const Color(0xFF0A66C2) : const Color(0xFF64748B)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? const Color(0xFF0A66C2) : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubTabContent(ProjectModel p) {
    switch (_activeTab) {
      case 'tasks':
        return _buildTasksTab(p);
      case 'chat':
        return _buildChatTab(p);
      case 'team':
        return _buildTeamTab(p);
      case 'meetings':
        return _buildMeetingsTab(p);
      case 'repos':
        return _buildReposTab(p);
      case 'docs':
        return _buildDocsTab(p);
      case 'activity':
        return _buildActivityTab(p);
      case 'overview':
      default:
        return _buildOverviewTab(p);
    }
  }

  Widget _buildOverviewTab(ProjectModel p) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
              const Text('Project Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 8),
              Text(p.description, style: const TextStyle(fontSize: 13, height: 1.4, color: Color(0xFF334155))),
              const SizedBox(height: 16),
              const Text('Skills Needed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: p.skillsNeeded.map((s) => Chip(
                  label: Text(s, style: const TextStyle(fontSize: 11, color: Color(0xFF0A66C2))),
                  backgroundColor: const Color(0xFFEFF6FF),
                  side: BorderSide.none,
                )).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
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
              const Text('Traction & Investment Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Traction Readiness Score:'),
                  Text('${p.tractionScore}/100', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF10B981))),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Seeking Investment:'),
                  Text(p.seekingInvestment ? 'YES' : 'NO', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0A66C2))),
                ],
              ),
              if (p.investmentGoal != null) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Target Cheque:'),
                    Text(p.investmentGoal!, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTasksTab(ProjectModel p) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0A66C2),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Task', style: TextStyle(color: Colors.white)),
        onPressed: () => _showAddTaskModal(p.id),
      ),
      body: p.tasks.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.checklist, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No tasks yet. Create one to organize work!'),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: p.tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) {
                final t = p.tasks[i];
                final isDone = t.status == 'done';
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: isDone,
                        activeColor: const Color(0xFF10B981),
                        onChanged: (v) {
                          ref.read(projectsProvider.notifier).updateTaskStatus(
                                p.id,
                                t.id,
                                (v ?? false) ? 'done' : 'todo',
                              );
                        },
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                decoration: isDone ? TextDecoration.lineThrough : null,
                                color: isDone ? Colors.grey : const Color(0xFF0F172A),
                              ),
                            ),
                            if (t.assigneeName != null || t.dueDate != null)
                              Text(
                                '${t.assigneeName != null ? "Assigned: " + t.assigneeName! : ""} ${t.dueDate != null ? "• Due: " + t.dueDate! : ""}',
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                        onPressed: () => ref.read(projectsProvider.notifier).deleteTask(p.id, t.id),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _showAddTaskModal(String projectId) {
    final titleCtrl = TextEditingController();
    final assigneeCtrl = TextEditingController();
    final dueCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Task Title *')),
            TextField(controller: assigneeCtrl, decoration: const InputDecoration(labelText: 'Assignee Name')),
            TextField(controller: dueCtrl, decoration: const InputDecoration(labelText: 'Due Date')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              ref.read(projectsProvider.notifier).addTask(
                    projectId,
                    titleCtrl.text.trim(),
                    assignee: assigneeCtrl.text.trim(),
                    dueDate: dueCtrl.text.trim(),
                  );
              Navigator.of(ctx).pop();
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Widget _buildChatTab(ProjectModel p) {
    final textCtrl = TextEditingController();
    return Column(
      children: [
        Expanded(
          child: p.chatMessages.isEmpty
              ? const Center(child: Text('No project messages yet. Say hi to your team!'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: p.chatMessages.length,
                  itemBuilder: (ctx, i) {
                    final m = p.chatMessages[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          UniYoAvatar(avatarUrl: m.senderAvatar, name: m.senderName, radius: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(m.senderName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                      Text(m.timestamp, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(m.text, style: const TextStyle(fontSize: 13, color: Color(0xFF334155))),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: textCtrl,
                  decoration: InputDecoration(
                    hintText: 'Type project message...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send, color: Color(0xFF0A66C2)),
                onPressed: () {
                  if (textCtrl.text.trim().isEmpty) return;
                  ref.read(projectsProvider.notifier).sendChatMessage(p.id, textCtrl.text.trim());
                  textCtrl.clear();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTeamTab(ProjectModel p) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Teammates', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            TextButton.icon(
              icon: const Icon(Icons.person_add_outlined, size: 16),
              label: const Text('Invite Teammate'),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invite link copied or invite sent to peer.')),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...p.members.map((m) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: UniYoAvatar(avatarUrl: m.avatar, name: m.name, radius: 18),
                title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(m.university ?? m.role),
                trailing: Chip(label: Text(m.role, style: const TextStyle(fontSize: 10))),
              ),
            )),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Faculty Advisor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            if (p.advisor == null)
              TextButton.icon(
                icon: const Icon(Icons.school_outlined, size: 16),
                label: const Text('Request Advisor'),
                onPressed: () => _showRequestAdvisorModal(p.id),
              ),
          ],
        ),
        if (p.advisor != null)
          Card(
            child: ListTile(
              leading: UniYoAvatar(avatarUrl: p.advisor!.avatar, name: p.advisor!.name, radius: 18),
              title: Text(p.advisor!.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(p.advisor!.title ?? p.advisor!.university ?? 'Faculty Advisor'),
              trailing: const Chip(
                label: Text('Advisor', style: TextStyle(fontSize: 10, color: Color(0xFF0A66C2))),
                backgroundColor: Color(0xFFEFF6FF),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Text('No faculty advisor assigned yet. Request an accredited Sri Lankan professor to mentor this project!'),
          ),
      ],
    );
  }

  void _showRequestAdvisorModal(String projectId) {
    final profs = ref.read(professorsProvider).value ?? [];
    String? selectedProf = profs.isNotEmpty ? profs.first.id : null;
    final noteCtrl = TextEditingController(text: 'We would love your guidance on our software architecture and thesis.');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Request Faculty Advisor'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedProf,
                items: profs.map((prof) => DropdownMenuItem(value: prof.id, child: Text(prof.name, style: const TextStyle(fontSize: 13)))).toList(),
                onChanged: (v) => setDialogState(() => selectedProf = v),
                decoration: const InputDecoration(labelText: 'Select Professor'),
              ),
              const SizedBox(height: 12),
              TextField(controller: noteCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Advisory Note')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (selectedProf != null) {
                  ref.read(projectsProvider.notifier).requestAdvisor(projectId, selectedProf!, noteCtrl.text.trim());
                }
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Advisor request sent!')));
              },
              child: const Text('Send Request'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeetingsTab(ProjectModel p) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0A66C2),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Schedule Meeting', style: TextStyle(color: Colors.white)),
        onPressed: () => _showAddMeetingModal(p.id),
      ),
      body: p.meetings.isEmpty
          ? const Center(child: Text('No scheduled meetings.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: p.meetings.length,
              itemBuilder: (ctx, i) {
                final m = p.meetings[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.video_call, color: Color(0xFF0A66C2), size: 32),
                    title: Text(m.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${m.date} at ${m.time}'),
                    trailing: m.link != null
                        ? TextButton(
                            child: const Text('Join'),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Join link: ${m.link}')));
                            },
                          )
                        : null,
                  ),
                );
              },
            ),
    );
  }

  void _showAddMeetingModal(String projectId) {
    final titleCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: 'Tomorrow');
    final timeCtrl = TextEditingController(text: '4:00 PM');
    final linkCtrl = TextEditingController(text: 'https://meet.google.com/uni-yo');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Schedule Meeting'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title *')),
            TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'Date')),
            TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: 'Time')),
            TextField(controller: linkCtrl, decoration: const InputDecoration(labelText: 'Meeting Link')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              ref.read(projectsProvider.notifier).addMeeting(
                    projectId,
                    titleCtrl.text.trim(),
                    dateCtrl.text.trim(),
                    timeCtrl.text.trim(),
                    link: linkCtrl.text.trim(),
                  );
              Navigator.of(ctx).pop();
            },
            child: const Text('Schedule'),
          ),
        ],
      ),
    );
  }

  Widget _buildReposTab(ProjectModel p) {
    final nameCtrl = TextEditingController();
    final urlCtrl = TextEditingController();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0A66C2),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Repo', style: TextStyle(color: Colors.white)),
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Link Git Repository'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Repo Name (e.g. frontend)')),
                  TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'GitHub / GitLab URL')),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) return;
                    ref.read(projectsProvider.notifier).addRepo(p.id, nameCtrl.text.trim(), urlCtrl.text.trim());
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Link Repo'),
                ),
              ],
            ),
          );
        },
      ),
      body: p.repositories.isEmpty
          ? const Center(child: Text('No repositories linked.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: p.repositories.length,
              itemBuilder: (ctx, i) {
                final r = p.repositories[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.code, color: Colors.black87),
                    title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(r.url),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildDocsTab(ProjectModel p) {
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0A66C2),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Doc', style: TextStyle(color: Colors.white)),
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Add Document / Resource'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Document Title')),
                  TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'Document URL / Drive Link')),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    ref.read(projectsProvider.notifier).addDoc(p.id, titleCtrl.text.trim(), urlCtrl.text.trim());
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Add Doc'),
                ),
              ],
            ),
          );
        },
      ),
      body: p.documents.isEmpty
          ? const Center(child: Text('No documents added yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: p.documents.length,
              itemBuilder: (ctx, i) {
                final d = p.documents[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.description, color: Color(0xFF0A66C2)),
                    title: Text(d.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(d.url),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildActivityTab(ProjectModel p) {
    return p.activity.isEmpty
        ? const Center(child: Text('No activity logged yet.'))
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: p.activity.length,
            itemBuilder: (ctx, i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    const Icon(Icons.circle, size: 8, color: Color(0xFF0A66C2)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(p.activity[i], style: const TextStyle(fontSize: 13))),
                  ],
                ),
              );
            },
          );
  }
}
