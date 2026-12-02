// lib/screens/jobs_screen.dart
// Student Jobs & Internships with full application modal matching web app.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/providers.dart';

class JobsScreen extends ConsumerStatefulWidget {
  const JobsScreen({super.key});

  @override
  ConsumerState<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends ConsumerState<JobsScreen> {
  String _searchQuery = '';

  void _showApplyModal(InternshipModel job) {
    final user = ref.read(authProvider).value;
    final nameCtrl = TextEditingController(text: user?.name ?? '');
    final emailCtrl = TextEditingController(text: user?.email ?? '');
    final phoneCtrl = TextEditingController(text: '+94 7X XXX XXXX');
    final uniCtrl = TextEditingController(text: user?.university ?? '');
    final degreeCtrl = TextEditingController(text: user?.degree ?? 'B.Sc (Hons) Information Technology');
    final facultyCtrl = TextEditingController(text: user?.faculty ?? 'Computing & AI');
    final gpaCtrl = TextEditingController(text: '3.85');
    final expCtrl = TextEditingController(text: 'Projects, internships, relevant skills, achievements...');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.90,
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Apply — ${job.title}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(job.company, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx).pop()),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name *')),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email *'))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone *'))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('EDUCATION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.grey, letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  TextField(controller: uniCtrl, decoration: const InputDecoration(labelText: 'University *')),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: degreeCtrl, decoration: const InputDecoration(labelText: 'Degree / Program *'))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: facultyCtrl, decoration: const InputDecoration(labelText: 'Faculty'))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: gpaCtrl, decoration: const InputDecoration(labelText: 'GPA (optional)')),
                  const SizedBox(height: 16),
                  const Text('EXPERIENCE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.grey, letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: expCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Experience *'),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.upload_file, color: Color(0xFF0A66C2)),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('Attach CV (PDF) *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            Text('resume_kusal_perera.pdf attached', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ],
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
                      await ref.read(internshipsProvider.notifier).applyToJob(job.id, {
                        'studentId': user?.id ?? '',
                        'fullName': nameCtrl.text.trim(),
                        'email': emailCtrl.text.trim(),
                        'phone': phoneCtrl.text.trim(),
                        'university': uniCtrl.text.trim(),
                        'degree': degreeCtrl.text.trim(),
                        'faculty': facultyCtrl.text.trim(),
                        'gpa': gpaCtrl.text.trim(),
                        'experience': expCtrl.text.trim(),
                        'cvBase64': 'cv_sample_pdf_attachment',
                      });
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Application submitted successfully to ${job.company}!')),
                      );
                    },
                    child: const Text('Submit Application', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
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
    final jobsAsync = ref.watch(internshipsProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(internshipsProvider.notifier).refresh(),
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
                    Icon(Icons.business_center, color: Color(0xFF0A66C2), size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Jobs & internships',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Opportunities posted by verified UniYO companies. Apply with your personal details, education, experience, and CV.',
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
                      hintText: 'Search jobs, companies, or keywords...',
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

          // Job Listings
          jobsAsync.when(
            data: (jobs) {
              final filtered = jobs.where((j) {
                if (_searchQuery.isEmpty) return true;
                final q = _searchQuery.toLowerCase();
                return j.title.toLowerCase().contains(q) ||
                    j.company.toLowerCase().contains(q) ||
                    j.description.toLowerCase().contains(q) ||
                    j.location.toLowerCase().contains(q);
              }).toList();

              if (filtered.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('No job openings found matching your query.'),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (ctx, i) => _buildJobCard(filtered[i]),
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

  Widget _buildJobCard(InternshipModel job) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${job.company} • ${job.type}',
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.send_rounded, size: 14),
                label: const Text('Apply', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A66C2),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _showApplyModal(job),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
              const SizedBox(width: 4),
              Text(job.location, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              const SizedBox(width: 14),
              const Icon(Icons.monetization_on_outlined, size: 14, color: Color(0xFF059669)),
              const SizedBox(width: 4),
              Text(job.stipend, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF059669))),
            ],
          ),

          const SizedBox(height: 12),
          Text(
            job.description,
            style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
