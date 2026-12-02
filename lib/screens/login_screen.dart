// lib/screens/login_screen.dart
// Full authentication portal with Sign In, Multi-Step Register, and Admin Portal modal.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/models.dart';
import '../providers/providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // Mode: 'login' or 'register'
  String _authMode = 'login';
  String _role = 'student';

  // ── Login state ─────────────────────────────────────────────────────────────
  final _loginFormKey = GlobalKey<FormState>();
  final _loginEmail = TextEditingController(text: 'kusal.p@sliit.lk');
  final _loginPass = TextEditingController(text: '1234');
  bool _obscureLogin = true;
  String? _loginError;

  // ── Register state (Multi-step 1–4) ─────────────────────────────────────────
  int _regStep = 1;
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();
  final _step3FormKey = GlobalKey<FormState>();

  // Step 1: Account
  final _regName = TextEditingController();
  final _regEmail = TextEditingController();
  final _regPass = TextEditingController();
  final _regConfirmPass = TextEditingController();
  bool _obscureReg = true;
  bool _obscureConfirm = true;

  // Step 2: Identity
  String _selectedUniversity = 'SLIIT';
  final _studentId = TextEditingController();
  final _faculty = TextEditingController();
  final _degree = TextEditingController();
  final _academicTitle = TextEditingController(text: 'Senior Lecturer');
  final _company = TextEditingController();
  final _industry = TextEditingController(text: 'Early Stage DeepTech & AI');
  final _businessTitle = TextEditingController(text: 'Partner & Chief Talent Officer');
  final _brn = TextEditingController();

  // Step 3: Profile
  final _bio = TextEditingController(text: 'Passionate about innovation and collaborative technology.');
  final _skills = TextEditingController(text: 'Flutter, Python, AI/ML');
  String _investmentStage = 'Seed';
  final _chequeRange = TextEditingController(text: 'LKR 2M - 10M');
  final _thesisSectors = TextEditingController(text: 'AI/ML, Climate, SaaS');
  bool _bizDeclaration = false;

  // Step 4: Result
  UserModel? _registeredUser;
  bool _isRegistering = false;
  String? _registerError;

  static const _roles = [
    ('student', 'Student', Icons.school_outlined),
    ('professor', 'Professor', Icons.people_outline),
    ('business', 'Business', Icons.business_center_outlined),
  ];

  @override
  void dispose() {
    _loginEmail.dispose();
    _loginPass.dispose();
    _regName.dispose();
    _regEmail.dispose();
    _regPass.dispose();
    _regConfirmPass.dispose();
    _studentId.dispose();
    _faculty.dispose();
    _degree.dispose();
    _academicTitle.dispose();
    _company.dispose();
    _industry.dispose();
    _businessTitle.dispose();
    _brn.dispose();
    _bio.dispose();
    _skills.dispose();
    _chequeRange.dispose();
    _thesisSectors.dispose();
    super.dispose();
  }

  // ── Login action ────────────────────────────────────────────────────────────
  Future<void> _handleLogin() async {
    if (!_loginFormKey.currentState!.validate()) return;
    setState(() => _loginError = null);

    try {
      await ref.read(authProvider.notifier).login(
            _loginEmail.text.trim(),
            _loginPass.text.trim(),
            role: _role,
          );

      if (!mounted) return;
      final auth = ref.read(authProvider);
      auth.whenData((user) {
        if (user != null) context.go('/app');
      });
      auth.whenOrNull(error: (e, _) {
        setState(() => _loginError = e.toString());
      });
    } catch (e) {
      if (mounted) setState(() => _loginError = e.toString());
    }
  }

  // ── Register actions ────────────────────────────────────────────────────────
  void _nextStep() {
    setState(() => _registerError = null);
    if (_regStep == 1) {
      if (!_step1FormKey.currentState!.validate()) return;
      if (_regPass.text != _regConfirmPass.text) {
        setState(() => _registerError = 'Passwords do not match');
        return;
      }
      setState(() => _regStep = 2);
    } else if (_regStep == 2) {
      if (!_step2FormKey.currentState!.validate()) return;
      setState(() => _regStep = 3);
    }
  }

  void _prevStep() {
    if (_regStep > 1) {
      setState(() {
        _registerError = null;
        _regStep--;
      });
    }
  }

  Future<void> _submitRegistration() async {
    setState(() => _registerError = null);
    if (_role == 'business' && !_bizDeclaration) {
      setState(() => _registerError = 'Please confirm authorization to represent this entity.');
      return;
    }

    setState(() => _isRegistering = true);
    try {
      final payload = <String, dynamic>{
        'role': _role,
        'name': _regName.text.trim(),
        'email': _regEmail.text.trim().toLowerCase(),
        'password': _regPass.text.trim(),
        'bio': _bio.text.trim(),
        'skills': _skills.text.trim(),
      };

      if (_role == 'student') {
        payload['university'] = _selectedUniversity;
        payload['studentId'] = _studentId.text.trim();
        payload['faculty'] = _faculty.text.trim();
        payload['degree'] = _degree.text.trim();
      } else if (_role == 'professor') {
        payload['university'] = _selectedUniversity;
        payload['title'] = _academicTitle.text.trim();
        payload['faculty'] = _faculty.text.trim();
      } else if (_role == 'business') {
        payload['company'] = _company.text.trim();
        payload['industry'] = _industry.text.trim();
        payload['title'] = _businessTitle.text.trim();
        payload['brn'] = _brn.text.trim();
        payload['enterpriseProfile'] = {
          'stage': _investmentStage,
          'chequeRange': _chequeRange.text.trim(),
          'thesisSectors': _thesisSectors.text.trim(),
          'declaration': _bizDeclaration,
        };
      }

      final user = await ref.read(authProvider.notifier).register(payload);
      if (mounted) {
        setState(() {
          _registeredUser = user;
          _regStep = 4;
          _isRegistering = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isRegistering = false;
          _registerError = e.toString();
        });
      }
    }
  }

  void _finishRegistration() {
    if (_registeredUser != null) {
      context.go('/app');
    }
  }

  // ── Admin Portal Dialog ─────────────────────────────────────────────────────
  void _openAdminPortal() {
    final passCtrl = TextEditingController(text: '1234');
    String? localError;
    bool isAuthenticating = false;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return Dialog(
              backgroundColor: const Color(0xFF0F172A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFF334155)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header row: Icon + Title + Close
                    Row(
                      children: [
                        const Icon(Icons.vpn_key_rounded, color: Color(0xFF10B981), size: 22),
                        const SizedBox(width: 8),
                        const Text(
                          'Admin Portal',
                          style: TextStyle(
                            color: Color(0xFF10B981),
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF94A3B8), size: 20),
                          onPressed: () => Navigator.of(ctx).pop(),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text(
                          'Default password: ',
                          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF064E3B).withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            '1234',
                            style: TextStyle(
                              color: Color(0xFF34D399),
                              fontSize: 13,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (localError != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF450A0A),
                          border: Border.all(color: const Color(0xFF991B1B)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          localError!,
                          style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white, fontFamily: 'monospace'),
                      decoration: InputDecoration(
                        hintText: 'Password',
                        hintStyle: const TextStyle(color: Color(0xFF64748B)),
                        filled: true,
                        fillColor: const Color(0xFF020617),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF1E293B)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: isAuthenticating
                          ? null
                          : () async {
                              final pass = passCtrl.text.trim();
                              if (pass.isEmpty) {
                                setDialogState(() => localError = 'Please enter password');
                                return;
                              }
                              setDialogState(() {
                                isAuthenticating = true;
                                localError = null;
                              });

                              try {
                                await ref.read(authProvider.notifier).adminLogin(pass);
                                if (!ctx.mounted) return;
                                Navigator.of(ctx).pop();
                                if (!mounted) return;
                                context.go('/app');
                              } catch (e) {
                                setDialogState(() {
                                  isAuthenticating = false;
                                  localError = e.toString();
                                });
                              }
                            },
                      child: isAuthenticating
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text(
                              'Authenticate',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isAuthLoading = ref.watch(authProvider).isLoading || _isRegistering;

    return Scaffold(
      backgroundColor: const Color(0xFF060B16),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── Top Header Bar (Logo, Mode Toggle, Admin button) ──
                        _buildHeaderBar(cs),

                        // ── Centered Main Card Container ──────────────────────
                        Expanded(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 440),
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 20),
                                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0E172A),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: const Color(0xFF1E2A44), width: 1.2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.55),
                                      blurRadius: 28,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
                                  child: _authMode == 'login'
                                      ? _buildLoginForm(cs, isAuthLoading)
                                      : _buildRegisterForm(cs, isAuthLoading),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // ── Footer ───────────────────────────────────────────
                        const Padding(
                          padding: EdgeInsets.only(bottom: 6),
                          child: Center(
                            child: Text(
                              '© 2026 UniYO — Sri Lankan University Application Engine',
                              style: TextStyle(color: Color(0xFF475569), fontSize: 11),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── Header Bar ──────────────────────────────────────────────────────────────
  Widget _buildHeaderBar(ColorScheme cs) {
    return Row(
      children: [
        // Brand logo & title
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0A66C2), Color(0xFF2563EB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.school_rounded, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'UniYO',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
                letterSpacing: 0.3,
              ),
            ),
            Text(
              'INTEGRATED HUB',
              style: TextStyle(
                color: Color(0xFF60A5FA),
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),

        const Spacer(),

        // [Sign In | Register] Switch Pill
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0xFF0B132B),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFF1E293B)),
          ),
          child: Row(
            children: [
              _buildPillTab('Sign In', _authMode == 'login', () {
                setState(() {
                  _authMode = 'login';
                  _loginError = null;
                });
              }),
              _buildPillTab('Register', _authMode == 'register', () {
                setState(() {
                  _authMode = 'register';
                  _regStep = 1;
                  _registerError = null;
                });
              }),
            ],
          ),
        ),

        const SizedBox(width: 8),

        // Admin Portal Button with glowing green indicator
        InkWell(
          onTap: _openAdminPortal,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF0B132B),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.vpn_key_rounded, size: 16, color: Color(0xFF94A3B8)),
                Positioned(
                  top: 7,
                  right: 7,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPillTab(String title, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF0A66C2) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: active ? Colors.white : const Color(0xFF94A3B8),
            fontWeight: active ? FontWeight.bold : FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  // ── Role Selectors ──────────────────────────────────────────────────────────
  Widget _buildRoleSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: _roles.map((r) {
        final (key, label, icon) = r;
        final selected = _role == key;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: InkWell(
            onTap: () => setState(() => _role = key),
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF1E3A8A).withValues(alpha: 0.5) : const Color(0xFF0B132B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected ? const Color(0xFF3B82F6) : const Color(0xFF1E293B),
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 15,
                    color: selected ? const Color(0xFF60A5FA) : const Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF94A3B8),
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    ),
  );
}

  // ── Login Form ──────────────────────────────────────────────────────────────
  Widget _buildLoginForm(ColorScheme cs, bool isLoading) {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: Text(
              'Welcome to UniYO',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Sign in with your university email',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
            ),
          ),
          const SizedBox(height: 18),

          _buildRoleSelector(),

          const SizedBox(height: 20),

          if (_loginError != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF450A0A),
                border: Border.all(color: const Color(0xFF991B1B)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _loginError!,
                style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Email
          const Text('Email', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _loginEmail,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputStyle(
              hint: 'e.g. kusal.p@sliit.lk',
              prefix: Icons.email_outlined,
            ),
            validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
          ),

          const SizedBox(height: 14),

          // Password
          const Text('Password', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _loginPass,
            obscureText: _obscureLogin,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputStyle(
              hint: 'Password',
              prefix: Icons.lock_outline,
              suffix: IconButton(
                icon: Icon(
                  _obscureLogin ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: const Color(0xFF64748B),
                  size: 20,
                ),
                onPressed: () => setState(() => _obscureLogin = !_obscureLogin),
              ),
            ),
            validator: (v) => (v == null || v.isEmpty) ? 'Enter your password' : null,
          ),

          const SizedBox(height: 22),

          // Sign In Button
          FilledButton(
            onPressed: isLoading ? null : _handleLogin,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0A66C2),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                  )
                : const Text('Sign In', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ),

          const SizedBox(height: 18),

          // Seed accounts quick autofill chips
          Column(
            children: [
              const Text(
                'Quick Demo Accounts (pass: 1234):',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  _buildQuickSeedChip('Student', 'kusal.p@sliit.lk', 'student'),
                  _buildQuickSeedChip('Professor', 'rohan@cmb.ac.lk', 'professor'),
                  _buildQuickSeedChip('Business', 'dinesh@lankaventures.lk', 'business'),
                  _buildQuickSeedChip('Admin', 'admin@uniyo.lk', 'admin'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickSeedChip(String label, String email, String role) {
    final isCurrent = _loginEmail.text == email;
    return InkWell(
      onTap: () {
        setState(() {
          _loginEmail.text = email;
          _loginPass.text = '1234';
          _role = role;
          _loginError = null;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: isCurrent ? const Color(0xFF1E3A8A) : const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isCurrent ? const Color(0xFF3B82F6) : const Color(0xFF1E293B),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isCurrent ? Colors.white : const Color(0xFF94A3B8),
            fontSize: 11,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ── Register Form ───────────────────────────────────────────────────────────
  Widget _buildRegisterForm(ColorScheme cs, bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Step progress header: "Step X of 4  --  X. Title"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Step $_regStep of 4',
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w600),
            ),
            Text(
              _regStep == 1
                  ? '1. Account'
                  : _regStep == 2
                      ? '2. Identity'
                      : _regStep == 3
                          ? '3. Profile'
                          : '4. Review',
              style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Progress bar line
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: _regStep / 4.0,
            backgroundColor: const Color(0xFF1E293B),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0A66C2)),
            minHeight: 4,
          ),
        ),

        const SizedBox(height: 18),

        if (_regStep < 4) ...[
          _buildRoleSelector(),
          const SizedBox(height: 18),
        ],

        if (_registerError != null) ...[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF450A0A),
              border: Border.all(color: const Color(0xFF991B1B)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _registerError!,
              style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Steps
        if (_regStep == 1) _buildStep1Account(),
        if (_regStep == 2) _buildStep2Identity(),
        if (_regStep == 3) _buildStep3Profile(isLoading),
        if (_regStep == 4) _buildStep4Review(),
      ],
    );
  }

  // ── Step 1: Account ─────────────────────────────────────────────────────────
  Widget _buildStep1Account() {
    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Full Name *', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _regName,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputStyle(hint: 'e.g. Alex Rivera', prefix: Icons.person_outline),
            validator: (v) => (v == null || v.trim().length < 2) ? 'Name must be at least 2 characters' : null,
          ),
          const SizedBox(height: 12),

          const Text('Email *', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _regEmail,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputStyle(hint: 'e.g. alex@sliit.lk', prefix: Icons.email_outlined),
            validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Password *', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _regPass,
                      obscureText: _obscureReg,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: _inputStyle(
                        hint: '8+ chars',
                        prefix: Icons.lock_outline,
                        suffix: IconButton(
                          icon: Icon(
                            _obscureReg ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: const Color(0xFF64748B),
                            size: 18,
                          ),
                          onPressed: () => setState(() => _obscureReg = !_obscureReg),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 4) ? 'Min 4 characters' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Confirm *', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _regConfirmPass,
                      obscureText: _obscureConfirm,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: _inputStyle(
                        hint: 'Repeat',
                        prefix: Icons.lock_outline,
                        suffix: IconButton(
                          icon: Icon(
                            _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: const Color(0xFF64748B),
                            size: 18,
                          ),
                          onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                        ),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Confirm password' : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '8+ characters recommended, must contain letters and numbers.',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
          ),
          const SizedBox(height: 20),

          FilledButton(
            onPressed: _nextStep,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0A66C2),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Next', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Step 2: Identity ────────────────────────────────────────────────────────
  Widget _buildStep2Identity() {
    final unisAsync = ref.watch(universitiesProvider);

    return Form(
      key: _step2FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_role == 'student' || _role == 'professor') ...[
            const Text('University *', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            unisAsync.when(
              data: (list) {
                final effectiveList = list.isNotEmpty ? list : ['SLIIT', 'University of Colombo', 'University of Moratuwa'];
                if (!effectiveList.contains(_selectedUniversity) && effectiveList.isNotEmpty) {
                  _selectedUniversity = effectiveList.first;
                }
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF030712),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF1E293B)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedUniversity,
                      isExpanded: true,
                      dropdownColor: const Color(0xFF0F172A),
                      icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF94A3B8)),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      items: effectiveList.map((u) {
                        return DropdownMenuItem(
                          value: u,
                          child: Text(u, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedUniversity = v);
                      },
                    ),
                  ),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => TextFormField(
                initialValue: _selectedUniversity,
                onChanged: (v) => _selectedUniversity = v,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: _inputStyle(hint: 'University', prefix: Icons.account_balance_outlined),
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (_role == 'student') ...[
            const Text('Student ID *', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _studentId,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _inputStyle(hint: 'e.g. IT21045678', prefix: Icons.badge_outlined),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Student ID is required' : null,
            ),
            const SizedBox(height: 12),
            const Text('Faculty', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _faculty,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _inputStyle(hint: 'e.g. Faculty of Computing', prefix: Icons.domain_outlined),
            ),
            const SizedBox(height: 12),
            const Text('Degree Program', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _degree,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _inputStyle(hint: 'e.g. BSc (Hons) Software Engineering', prefix: Icons.school_outlined),
            ),
          ],

          if (_role == 'professor') ...[
            const Text('Academic Title *', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _academicTitle,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _inputStyle(hint: 'e.g. Professor / Senior Lecturer', prefix: Icons.badge_outlined),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 12),
            const Text('Department / Faculty', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _faculty,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _inputStyle(hint: 'e.g. Dept of Computer Science', prefix: Icons.domain_outlined),
            ),
          ],

          if (_role == 'business') ...[
            const Text('Company Name *', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _company,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _inputStyle(hint: 'e.g. Apex Ventures & Labs', prefix: Icons.business_outlined),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Company is required' : null,
            ),
            const SizedBox(height: 12),
            const Text('Industry *', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _industry,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _inputStyle(hint: 'e.g. DeepTech & AI / Fintech', prefix: Icons.trending_up_outlined),
            ),
            const SizedBox(height: 12),
            const Text('Your Role / Title *', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _businessTitle,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _inputStyle(hint: 'e.g. Managing Director / Partner', prefix: Icons.work_outline),
            ),
            const SizedBox(height: 12),
            const Text('Business Reg. No (BRN)', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _brn,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _inputStyle(hint: 'e.g. PV-123456', prefix: Icons.numbers_outlined),
            ),
          ],

          const SizedBox(height: 20),

          // Back & Next buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _prevStep,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF334155)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.arrow_back_rounded, size: 16, color: Color(0xFF94A3B8)),
                      SizedBox(width: 6),
                      Text('Back', style: TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _nextStep,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0A66C2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Next', style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Step 3: Profile ─────────────────────────────────────────────────────────
  Widget _buildStep3Profile(bool isLoading) {
    return Form(
      key: _step3FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Bio', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _bio,
            maxLines: 3,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: _inputStyle(hint: 'Share about your interests and goals...'),
          ),
          const SizedBox(height: 12),

          const Text('Skills (comma separated)', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _skills,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputStyle(hint: 'Flutter, Python, AI/ML, React', prefix: Icons.code_rounded),
          ),

          if (_role == 'business') ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0B132B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Investment Details', style: TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 10),
                  const Text('Stage', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 11)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF030712),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF1E293B)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _investmentStage,
                        isExpanded: true,
                        dropdownColor: const Color(0xFF0F172A),
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        items: ['Pre-seed', 'Seed', 'Series A', 'Series B+', 'Growth'].map((s) {
                          return DropdownMenuItem(value: s, child: Text(s));
                        }).toList(),
                        onChanged: (v) => setState(() => _investmentStage = v ?? 'Seed'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text('Cheque Range', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 11)),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _chequeRange,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: _inputStyle(hint: 'e.g. LKR 2M - 10M'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Checkbox(
                        value: _bizDeclaration,
                        activeColor: const Color(0xFF0A66C2),
                        onChanged: (v) => setState(() => _bizDeclaration = v ?? false),
                      ),
                      const Expanded(
                        child: Text(
                          'I am authorized to act on behalf of this business entity.',
                          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Back & Save & Verify button
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isLoading ? null : _prevStep,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF334155)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.arrow_back_rounded, size: 16, color: Color(0xFF94A3B8)),
                      SizedBox(width: 6),
                      Text('Back', style: TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: isLoading ? null : _submitRegistration,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0A66C2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Save & Verify', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Step 4: Review / Confirmation ───────────────────────────────────────────
  Widget _buildStep4Review() {
    final isVerified = _registeredUser?.verified ?? true;
    final reason = _registeredUser?.verificationReason ??
        (isVerified
            ? 'Account created and verified.'
            : 'Your profile has been submitted for manual admin review.');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: isVerified
                  ? const Color(0xFF064E3B).withValues(alpha: 0.6)
                  : const Color(0xFF78350F).withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isVerified ? Icons.check_circle_rounded : Icons.access_time_rounded,
              color: isVerified ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
              size: 44,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            isVerified ? 'Welcome to UniYO!' : 'Account Submitted for Review',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            reason,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 24),

        // User summary card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0B132B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF1E293B)),
          ),
          child: Column(
            children: [
              _summaryRow('Name', _registeredUser?.name ?? _regName.text),
              const Divider(color: Color(0xFF1E293B), height: 16),
              _summaryRow('Email', _registeredUser?.email ?? _regEmail.text),
              const Divider(color: Color(0xFF1E293B), height: 16),
              _summaryRow('Role', _role.toUpperCase()),
              if (_role == 'student' && _registeredUser?.university != null) ...[
                const Divider(color: Color(0xFF1E293B), height: 16),
                _summaryRow('University', _registeredUser!.university!),
              ],
            ],
          ),
        ),

        const SizedBox(height: 24),

        FilledButton(
          onPressed: _finishRegistration,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0A66C2),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text('Enter Workspace', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ── Input Decoration Helper ─────────────────────────────────────────────────
  InputDecoration _inputStyle({
    String? hint,
    IconData? prefix,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
      filled: true,
      fillColor: const Color(0xFF020617),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      prefixIcon: prefix != null ? Icon(prefix, color: const Color(0xFF64748B), size: 18) : null,
      suffixIcon: suffix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1E293B)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1E293B)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0A66C2), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444)),
      ),
    );
  }
}