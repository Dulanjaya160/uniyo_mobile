// lib/screens/business/business_screen.dart
// Enterprise & Business Workspace matching BusinessView.jsx from UniYO web application.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/uniyo_avatar.dart';

class BusinessScreen extends ConsumerStatefulWidget {
  const BusinessScreen({super.key});

  @override
  ConsumerState<BusinessScreen> createState() => _BusinessScreenState();
}

class _BusinessScreenState extends ConsumerState<BusinessScreen> {
  int _activeTab = 0; // 0: Overview, 1: Portfolio, 2: Jobs, 3: Deal Flow, 4: Founders, 5: Compliance
  String _dealflowSearch = '';

  static const _subTabs = [
    'Overview',
    'Portfolio',
    'Jobs',
    'Deal Flow',
    'Founders',
    'Compliance',
  ];

  void _showCreateJobModal() {
    final titleCtrl = TextEditingController();
    final locCtrl = TextEditingController(text: 'Colombo / Hybrid');
    final stipendCtrl = TextEditingController(text: 'LKR 80,000 / mo');
    final descCtrl = TextEditingController();
    String type = 'Internship';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => Container(
          height: MediaQuery.of(ctx).size.height * 0.88,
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
                    const Icon(Icons.business_center_rounded, color: Color(0xFFD97706)),
                    const SizedBox(width: 10),
                    const Text('Create Job Posting', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const Spacer(),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx).pop()),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Job Title *',
                        hintText: 'e.g. Associate AI Research Engineer',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: type,
                      items: ['Internship', 'Full-time', 'Part-time', 'Contract', 'Graduate']
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) => setDlgState(() => type = v!),
                      decoration: const InputDecoration(labelText: 'Job Type', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: locCtrl,
                            decoration: const InputDecoration(labelText: 'Location', border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: stipendCtrl,
                            decoration: const InputDecoration(labelText: 'Stipend / Salary', border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: descCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description and Required Skills *',
                        hintText: 'Describe responsibilities, stack requirements, and mentorship provided...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD97706),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () async {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) return;
                        final user = ref.read(authProvider).value;
                        await ref.read(internshipsProvider.notifier).createInternship(
                              title: title,
                              company: user?.company ?? user?.name ?? 'Verified Enterprise',
                              location: locCtrl.text.trim(),
                              stipend: stipendCtrl.text.trim(),
                              type: type,
                              description: descCtrl.text.trim(),
                            );
                        if (mounted) {
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Job opportunity published to students!')),
                          );
                        }
                      },
                      child: const Text('Publish to Students', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showScheduleMeetingModal(InvestmentModel inv) {
    final dateCtrl = TextEditingController(text: 'Next Wednesday');
    final timeCtrl = TextEditingController(text: '3:00 PM');
    final linkCtrl = TextEditingController(text: 'https://meet.google.com/uni-deal');
    final notesCtrl = TextEditingController(text: 'Initial technical and financial due diligence discussion.');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Schedule Pitch Meeting — ${inv.projectTitle}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'Proposed Date')),
              const SizedBox(height: 10),
              TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: 'Time Slot')),
              const SizedBox(height: 10),
              TextField(controller: linkCtrl, decoration: const InputDecoration(labelText: 'Video Meeting Link')),
              const SizedBox(height: 10),
              TextField(controller: notesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Agenda / Notes')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD97706), foregroundColor: Colors.white),
            onPressed: () async {
              await ref.read(investmentsProvider.notifier).schedulePitchMeeting(
                    inv.id,
                    dateCtrl.text.trim(),
                    timeCtrl.text.trim(),
                    linkCtrl.text.trim(),
                    notesCtrl.text.trim(),
                  );
              if (mounted) {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pitch meeting scheduled!')),
                );
              }
            },
            child: const Text('Confirm Meeting'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).value;
    final investments = ref.watch(investmentsProvider).value ?? [];
    final allJobs = ref.watch(internshipsProvider).value ?? [];
    final myJobs = allJobs.where((j) => j.ownerId == user?.id || user?.id == 'usr_biz_1').toList();
    final allProjects = ref.watch(projectsProvider).value ?? [];
    final seekingProjects = allProjects.where((p) => p.seekingInvestment).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Slate-950 Enterprise Header (matching web BusinessView.jsx) ──
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF090D16), // slate-950
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B), // amber-500
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.apartment_rounded, color: Color(0xFF090D16), size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  user?.company ?? user?.name ?? 'Enterprise Partner',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.verified_rounded, color: Color(0xFF34D399), size: 16),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Verified enterprise workspace · ${user?.industry ?? "Early Stage DeepTech & AI"}',
                            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: const [
                    Icon(Icons.check_circle_rounded, color: Color(0xFF34D399), size: 14),
                    SizedBox(width: 6),
                    Text(
                      'Connected to UniYO student and faculty network',
                      style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // ── Sub-Tabs Nav ──
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_subTabs.length, (idx) {
                      final isSelected = _activeTab == idx;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          onTap: () => setState(() => _activeTab = idx),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFFF59E0B) : Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _subTabs[idx],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? const Color(0xFF090D16) : const Color(0xFFCBD5E1),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── Active Sub-View ──
          if (_activeTab == 0)
            _buildOverviewTab(user, investments, myJobs)
          else if (_activeTab == 1)
            _buildPortfolioTab(investments)
          else if (_activeTab == 2)
            _buildJobsTab(myJobs)
          else if (_activeTab == 3)
            _buildDealflowTab(seekingProjects, investments)
          else if (_activeTab == 4)
            _buildFoundersTab(seekingProjects)
          else
            _buildComplianceTab(user),
        ],
      ),
    );
  }

  // ── 1. Overview Tab ──────────────────────────────────────────────────────────
  Widget _buildOverviewTab(UserModel? user, List<InvestmentModel> investments, List<InternshipModel> myJobs) {
    final activeCount = investments.where((i) => !['Passed', 'Exited'].contains(i.status)).length;
    final distinctFounders = investments.map((i) => i.studentLead).toSet().length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 5 KPI Cards Row
        Row(
          children: [
            Expanded(child: _kpiCard('Capital tracked', 'LKR 12.5M', Icons.account_balance_wallet_outlined)),
            const SizedBox(width: 8),
            Expanded(child: _kpiCard('Active deals', '$activeCount', Icons.track_changes_rounded)),
            const SizedBox(width: 8),
            Expanded(child: _kpiCard('Founders backed', '$distinctFounders', Icons.people_outline_rounded)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _kpiCard('Jobs posted', '${myJobs.length}', Icons.work_outline_rounded)),
            const SizedBox(width: 8),
            Expanded(child: _kpiCard('Target return', '24% IRR', Icons.trending_up_rounded)),
          ],
        ),

        const SizedBox(height: 16),

        // Capital Deployment Plan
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Capital deployment plan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      SizedBox(height: 2),
                      Text('Track commitments against your enterprise mandate.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  ),
                  TextButton(
                    onPressed: () => setState(() => _activeTab = 1),
                    child: const Text('View portfolio >', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFD97706))),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: 0.65,
                  minHeight: 10,
                  backgroundColor: const Color(0xFFF1F5F9),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('LKR 12.5M tracked', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                  Text('${investments.length} active opportunities', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                ],
              ),
              const SizedBox(height: 16),
              const Text('SECTOR ALLOCATION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8), letterSpacing: 0.5)),
              const SizedBox(height: 10),
              _sectorRow('AI & Machine Learning', 0.42, '42%'),
              const SizedBox(height: 8),
              _sectorRow('AgriTech & Climate IoT', 0.28, '28%'),
              const SizedBox(height: 8),
              _sectorRow('Enterprise SaaS & FinTech', 0.30, '30%'),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Quick Shortcuts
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
              const Text('Enterprise Actions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD97706),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.add_circle_outline, size: 16),
                      label: const Text('Post Career Job', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      onPressed: _showCreateJobModal,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0F172A),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.search_rounded, size: 16),
                      label: const Text('Screen Deals', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      onPressed: () => setState(() => _activeTab = 3),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kpiCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFFD97706)),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _sectorRow(String name, double progress, String pct) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(name, style: const TextStyle(fontSize: 11, color: Color(0xFF334155))),
            Text(pct, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0A66C2)),
          ),
        ),
      ],
    );
  }

  // ── 2. Portfolio Tab ────────────────────────────────────────────────────────
  Widget _buildPortfolioTab(List<InvestmentModel> investments) {
    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Investment Portfolio', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 2),
                  Text('Every pitch and venture linked to this enterprise account.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${investments.length} records',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFB45309)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (investments.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: const [
                    Icon(Icons.folder_open_rounded, size: 40, color: Color(0xFF94A3B8)),
                    SizedBox(height: 10),
                    Text('No investments yet. Open Deal Flow to screen student ventures.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ],
                ),
              ),
            )
          else
            ...investments.map((inv) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(inv.projectTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              inv.status,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF047857)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Lead: ${inv.studentLead}', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                      const SizedBox(height: 2),
                      Text('Target: ${inv.targetAmount}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0A66C2))),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.event_available, size: 14, color: Color(0xFF64748B)),
                              const SizedBox(width: 4),
                              Text(inv.meetingSlot ?? 'Meeting pending', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            ],
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD97706),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.video_call, size: 14),
                            label: const Text('Manage Pitch', style: TextStyle(fontSize: 11)),
                            onPressed: () => _showScheduleMeetingModal(inv),
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  // ── 3. Jobs Tab ─────────────────────────────────────────────────────────────
  Widget _buildJobsTab(List<InternshipModel> jobs) {
    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Jobs & Hiring', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 2),
                  Text('Post opportunities visible to Sri Lankan undergraduates.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD97706),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Create Job', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                onPressed: _showCreateJobModal,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (jobs.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: const [
                    Icon(Icons.work_off_outlined, size: 40, color: Color(0xFF94A3B8)),
                    SizedBox(height: 10),
                    Text('No company jobs posted yet.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ],
                ),
              ),
            )
          else
            ...jobs.map((j) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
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
                          Expanded(
                            child: Text(j.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${j.applicants.length} applicants',
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('${j.type} · ${j.location} · ${j.stipend}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      const SizedBox(height: 8),
                      Text(j.description, style: const TextStyle(fontSize: 12, color: Color(0xFF334155)), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                            onPressed: () async {
                              await ref.read(internshipsProvider.notifier).deleteInternship(j.id);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Job posting deleted')),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  // ── 4. Deal Flow Tab ────────────────────────────────────────────────────────
  Widget _buildDealflowTab(List<ProjectModel> projects, List<InvestmentModel> investments) {
    final trackedIds = investments.map((i) => i.projectId).toSet();
    final filtered = projects.where((p) {
      if (_dealflowSearch.isEmpty) return true;
      final q = _dealflowSearch.toLowerCase();
      return p.title.toLowerCase().contains(q) || p.description.toLowerCase().contains(q);
    }).toList();

    return Column(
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
              Row(
                children: const [
                  Icon(Icons.dashboard_customize_rounded, color: Color(0xFFD97706), size: 20),
                  SizedBox(width: 8),
                  Text('Student Deal Flow', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              const SizedBox(height: 4),
              const Text('Screen student ventures, request pitch meetings, and move deals into your pipeline.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              const SizedBox(height: 12),
              TextField(
                onChanged: (v) => setState(() => _dealflowSearch = v),
                decoration: InputDecoration(
                  hintText: 'Search ventures, skills, or founders...',
                  hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  prefixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF94A3B8)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  isDense: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No student ventures seeking investment.')))
        else
          ...filtered.map((p) {
            final isTracked = trackedIds.contains(p.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${p.tractionScore}/100',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Led by ${p.ownerName}', style: const TextStyle(fontSize: 12, color: Color(0xFF0A66C2), fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(p.description, style: const TextStyle(fontSize: 12, color: Color(0xFF475569)), maxLines: 3, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isTracked ? const Color(0xFF059669) : const Color(0xFFD97706),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: Icon(isTracked ? Icons.check : Icons.handshake_outlined, size: 16),
                      label: Text(
                        isTracked ? 'Already in Pipeline' : 'Request Pitch Meeting',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      onPressed: isTracked
                          ? null
                          : () async {
                              await ref.read(investmentsProvider.notifier).proposeInvestment(
                                    p.id,
                                    p.title,
                                    p.ownerName,
                                    p.investmentGoal ?? 'LKR 1,500,000',
                                  );
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Pitch request sent to student founders!')),
                                );
                              }
                            },
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  // ── 5. Founders Tab ─────────────────────────────────────────────────────────
  Widget _buildFoundersTab(List<ProjectModel> projects) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Student Founders', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 2),
          const Text('Founders connected to projects in your discovery network.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          const SizedBox(height: 16),
          ...projects.map((p) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    UniYoAvatar(name: p.ownerName, radius: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.ownerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 2),
                          Text('Founder · ${p.title}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  // ── 6. Compliance Tab ───────────────────────────────────────────────────────
  Widget _buildComplianceTab(UserModel? user) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Settings & Compliance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 2),
          const Text('Enterprise verification records and regulatory compliance.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          const SizedBox(height: 16),
          _complianceRow('Verification status', 'Verified Enterprise', isBadge: true),
          _complianceRow('Company', user?.company ?? 'Lanka Venture Partners PLC'),
          _complianceRow('Industry', user?.industry ?? 'Early Stage DeepTech & AI'),
          _complianceRow('Business Reg Number (BRN)', user?.enterpriseProfile?['brn']?.toString() ?? 'PV-89201-LK'),
          _complianceRow('TIN / VAT Record', user?.enterpriseProfile?['tin']?.toString() ?? 'TIN-10928374'),
          _complianceRow('Investment Stage', user?.enterpriseProfile?['stage']?.toString() ?? 'Seed & Series A'),
          _complianceRow('Cheque Range', user?.enterpriseProfile?['chequeRange']?.toString() ?? 'LKR 2M – 10M'),
          _complianceRow('Target Sectors', user?.enterpriseProfile?['thesisSectors']?.toString() ?? 'AI/ML, Climate, FinTech, SaaS'),
        ],
      ),
    );
  }

  Widget _complianceRow(String label, String value, {bool isBadge = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          if (isBadge)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF059669))),
            )
          else
            Flexible(
              child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)), textAlign: TextAlign.right),
            ),
        ],
      ),
    );
  }
}
