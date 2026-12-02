// lib/providers/providers.dart
// All Riverpod state providers for UniYO mobile.

import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/auth_storage.dart';

// ── Singletons ────────────────────────────────────────────────────────────────

final apiServiceProvider = Provider<ApiService>((_) => ApiService());
final authStorageProvider = Provider<AuthStorage>((_) => AuthStorage());

// ── Auth ──────────────────────────────────────────────────────────────────────

class AuthNotifier extends AsyncNotifier<UserModel?> {
  @override
  Future<UserModel?> build() => ref.read(authStorageProvider).load();

  Future<void> login(String email, String password, {String? role}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await ref.read(apiServiceProvider).login(email, password, role: role);
      await ref.read(authStorageProvider).save(res.user);
      return res.user;
    });
  }

  Future<void> adminLogin(String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await ref.read(apiServiceProvider).login('admin@uniyo.lk', password, role: 'admin');
      await ref.read(authStorageProvider).save(res.user);
      return res.user;
    });
  }

  Future<UserModel> register(Map<String, dynamic> data) async {
    state = const AsyncLoading();
    try {
      final user = await ref.read(apiServiceProvider).register(data);
      await ref.read(authStorageProvider).save(user);
      state = AsyncData(user);
      return user;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> updateUser(Map<String, dynamic> data) async {
    final current = state.value;
    if (current == null) return;
    try {
      final updated = await ref.read(apiServiceProvider).updateUser(current.id, data);
      await ref.read(authStorageProvider).save(updated);
      state = AsyncData(updated);
    } catch (_) {
      // optimistic update fallback
      final updated = UserModel(
        id: current.id,
        role: current.role,
        name: data['name']?.toString() ?? current.name,
        email: current.email,
        bio: data['bio']?.toString() ?? current.bio,
        skills: data['skills'] is List
            ? (data['skills'] as List).map((e) => e.toString()).toList()
            : current.skills,
        university: data['university']?.toString() ?? current.university,
        degree: data['degree']?.toString() ?? current.degree,
        faculty: data['faculty']?.toString() ?? current.faculty,
        studentId: current.studentId,
        company: data['company']?.toString() ?? current.company,
        verified: current.verified,
        verificationStatus: current.verificationStatus,
      );
      await ref.read(authStorageProvider).save(updated);
      state = AsyncData(updated);
    }
  }

  Future<void> setUser(UserModel user) async {
    await ref.read(authStorageProvider).save(user);
    state = AsyncData(user);
  }

  Future<void> logout() async {
    await ref.read(authStorageProvider).clear();
    state = const AsyncData(null);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, UserModel?>(AuthNotifier.new);

final universitiesProvider = FutureProvider<List<String>>((ref) async {
  return ref.read(apiServiceProvider).getUniversities();
});

// ── Posts (Community Feed) Provider ───────────────────────────────────────────

class PostsNotifier extends AsyncNotifier<List<PostModel>> {
  @override
  Future<List<PostModel>> build() async {
    try {
      return await ref.read(apiServiceProvider).getPosts();
    } catch (e) {
      return [];
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(apiServiceProvider).getPosts());
  }

  Future<void> createPost(String content, {String? imageBase64, List<String>? tags}) async {
    final user = ref.read(authProvider).value;
    if (user == null) return;

    final data = {
      'content': content,
      'authorId': user.id,
      'authorName': user.name,
      'university': user.university ?? 'Sri Lanka',
      if (imageBase64 != null) 'image': imageBase64,
      if (tags != null) 'tags': tags,
    };

    try {
      final newPost = await ref.read(apiServiceProvider).createPost(data);
      state = AsyncData([newPost, ...?state.value]);
    } catch (e) {
      // Optimistic local post if network fails
      final fallbackPost = PostModel(
        id: 'post_${DateTime.now().millisecondsSinceEpoch}',
        author: PostAuthor(
          id: user.id,
          name: user.name,
          university: user.university ?? 'Sri Lanka',
          avatar: user.avatar,
          role: user.role,
        ),
        content: content,
        image: imageBase64,
        tags: tags ?? [],
        likesCount: 0,
        isLiked: false,
        commentsCount: 0,
        comments: [],
        createdAt: 'Just now',
      );
      state = AsyncData([fallbackPost, ...?state.value]);
    }
  }

  Future<void> toggleLike(String postId) async {
    final user = ref.read(authProvider).value;
    if (user == null) return;

    final currentPosts = state.value ?? [];
    state = AsyncData(currentPosts.map((p) {
      if (p.id == postId) {
        final newLiked = !p.isLiked;
        return p.copyWith(
          isLiked: newLiked,
          likesCount: newLiked ? p.likesCount + 1 : max(0, p.likesCount - 1),
        );
      }
      return p;
    }).toList());

    try {
      await ref.read(apiServiceProvider).likePost(postId, user.id);
    } catch (_) {}
  }

  Future<void> addComment(String postId, String text) async {
    final user = ref.read(authProvider).value;
    if (user == null) return;

    final newComment = PostComment(
      id: 'comm_${DateTime.now().millisecondsSinceEpoch}',
      authorId: user.id,
      authorName: user.name,
      authorAvatar: user.avatar,
      text: text,
      createdAt: 'Just now',
    );

    final currentPosts = state.value ?? [];
    state = AsyncData(currentPosts.map((p) {
      if (p.id == postId) {
        final updatedComments = [...p.comments, newComment];
        return p.copyWith(
          comments: updatedComments,
          commentsCount: updatedComments.length,
        );
      }
      return p;
    }).toList());

    try {
      await ref.read(apiServiceProvider).addComment(postId, {
        'text': text,
        'authorId': user.id,
        'authorName': user.name,
        'authorAvatar': user.avatar,
      });
    } catch (_) {}
  }

  Future<void> deletePost(String postId) async {
    final currentPosts = state.value ?? [];
    state = AsyncData(currentPosts.where((p) => p.id != postId).toList());
    try {
      await ref.read(apiServiceProvider).deletePost(postId);
    } catch (_) {}
  }
}

final postsProvider = AsyncNotifierProvider<PostsNotifier, List<PostModel>>(PostsNotifier.new);

// ── Projects (Collaboration Workspace) Provider ───────────────────────────────

class ProjectsNotifier extends AsyncNotifier<List<ProjectModel>> {
  @override
  Future<List<ProjectModel>> build() async {
    final user = ref.read(authProvider).value;
    try {
      return await ref.read(apiServiceProvider).getProjects(viewerId: user?.id);
    } catch (e) {
      return [];
    }
  }

  Future<void> refresh() async {
    final user = ref.read(authProvider).value;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(apiServiceProvider).getProjects(viewerId: user?.id));
  }

  Future<ProjectModel> createProject({
    required String title,
    required String description,
    required List<String> skillsNeeded,
    required String whoCanJoin,
    required String visibility,
    required bool seekingInvestment,
    String? investmentGoal,
  }) async {
    final user = ref.read(authProvider).value;
    final data = {
      'ownerId': user?.id ?? '',
      'ownerName': user?.name ?? 'Student',
      'title': title,
      'description': description,
      'skillsNeeded': skillsNeeded,
      'openToUniversities': whoCanJoin,
      'visibility': visibility,
      'seekingInvestment': seekingInvestment,
      if (investmentGoal != null) 'investmentGoal': investmentGoal,
      'tractionScore': 85,
    };

    try {
      final p = await ref.read(apiServiceProvider).createProject(data);
      state = AsyncData([p, ...?state.value]);
      return p;
    } catch (e) {
      final fallbackProject = ProjectModel(
        id: 'proj_${DateTime.now().millisecondsSinceEpoch}',
        ownerId: user?.id ?? '',
        ownerName: user?.name ?? 'Student',
        title: title,
        description: description,
        skillsNeeded: skillsNeeded,
        seekingInvestment: seekingInvestment,
        investmentGoal: investmentGoal,
        tractionScore: 85,
        visibility: visibility,
        openToUniversities: whoCanJoin,
        createdAt: 'Just now',
        isOwner: true,
        members: [
          ProjectMember(
            id: user?.id ?? '',
            name: user?.name ?? 'Student',
            university: user?.university,
            role: 'Lead',
          )
        ],
        tasks: [],
        meetings: [],
        repositories: [],
        documents: [],
        chatMessages: [],
        activity: ['Project created'],
      );
      state = AsyncData([fallbackProject, ...?state.value]);
      return fallbackProject;
    }
  }

  Future<void> addTask(String projectId, String title, {String? dueDate, String? assignee}) async {
    final taskData = {
      'title': title,
      'status': 'todo',
      if (dueDate != null) 'dueDate': dueDate,
      if (assignee != null) 'assigneeName': assignee,
    };

    try {
      final task = await ref.read(apiServiceProvider).createTask(projectId, taskData);
      _updateProjectInState(projectId, (p) => ProjectModel(
        id: p.id,
        ownerId: p.ownerId,
        ownerName: p.ownerName,
        title: p.title,
        description: p.description,
        skillsNeeded: p.skillsNeeded,
        seekingInvestment: p.seekingInvestment,
        investmentGoal: p.investmentGoal,
        tractionScore: p.tractionScore,
        visibility: p.visibility,
        openToUniversities: p.openToUniversities,
        createdAt: p.createdAt,
        isMember: p.isMember,
        isOwner: p.isOwner,
        isAdvisor: p.isAdvisor,
        members: p.members,
        advisor: p.advisor,
        tasks: [...p.tasks, task],
        meetings: p.meetings,
        repositories: p.repositories,
        documents: p.documents,
        chatMessages: p.chatMessages,
        activity: ['Added task: $title', ...p.activity],
      ));
    } catch (_) {
      final localTask = ProjectTask(
        id: 'task_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        dueDate: dueDate,
        assigneeName: assignee,
      );
      _updateProjectInState(projectId, (p) => ProjectModel(
        id: p.id,
        ownerId: p.ownerId,
        ownerName: p.ownerName,
        title: p.title,
        description: p.description,
        skillsNeeded: p.skillsNeeded,
        seekingInvestment: p.seekingInvestment,
        investmentGoal: p.investmentGoal,
        tractionScore: p.tractionScore,
        visibility: p.visibility,
        openToUniversities: p.openToUniversities,
        createdAt: p.createdAt,
        isMember: p.isMember,
        isOwner: p.isOwner,
        isAdvisor: p.isAdvisor,
        members: p.members,
        advisor: p.advisor,
        tasks: [...p.tasks, localTask],
        meetings: p.meetings,
        repositories: p.repositories,
        documents: p.documents,
        chatMessages: p.chatMessages,
        activity: ['Added task: $title', ...p.activity],
      ));
    }
  }

  Future<void> updateTaskStatus(String projectId, String taskId, String newStatus) async {
    _updateProjectInState(projectId, (p) => ProjectModel(
      id: p.id,
      ownerId: p.ownerId,
      ownerName: p.ownerName,
      title: p.title,
      description: p.description,
      skillsNeeded: p.skillsNeeded,
      seekingInvestment: p.seekingInvestment,
      investmentGoal: p.investmentGoal,
      tractionScore: p.tractionScore,
      visibility: p.visibility,
      openToUniversities: p.openToUniversities,
      createdAt: p.createdAt,
      isMember: p.isMember,
      isOwner: p.isOwner,
      isAdvisor: p.isAdvisor,
      members: p.members,
      advisor: p.advisor,
      tasks: p.tasks.map((t) => t.id == taskId ? ProjectTask(id: t.id, title: t.title, status: newStatus, assigneeName: t.assigneeName, dueDate: t.dueDate) : t).toList(),
      meetings: p.meetings,
      repositories: p.repositories,
      documents: p.documents,
      chatMessages: p.chatMessages,
      activity: p.activity,
    ));

    try {
      await ref.read(apiServiceProvider).updateTask(projectId, taskId, {'status': newStatus});
    } catch (_) {}
  }

  Future<void> deleteTask(String projectId, String taskId) async {
    _updateProjectInState(projectId, (p) => ProjectModel(
      id: p.id,
      ownerId: p.ownerId,
      ownerName: p.ownerName,
      title: p.title,
      description: p.description,
      skillsNeeded: p.skillsNeeded,
      seekingInvestment: p.seekingInvestment,
      investmentGoal: p.investmentGoal,
      tractionScore: p.tractionScore,
      visibility: p.visibility,
      openToUniversities: p.openToUniversities,
      createdAt: p.createdAt,
      isMember: p.isMember,
      isOwner: p.isOwner,
      isAdvisor: p.isAdvisor,
      members: p.members,
      advisor: p.advisor,
      tasks: p.tasks.where((t) => t.id != taskId).toList(),
      meetings: p.meetings,
      repositories: p.repositories,
      documents: p.documents,
      chatMessages: p.chatMessages,
      activity: p.activity,
    ));
    try {
      await ref.read(apiServiceProvider).deleteTask(projectId, taskId);
    } catch (_) {}
  }

  Future<void> addMeeting(String projectId, String title, String date, String time, {String? link}) async {
    final meetingData = {'title': title, 'date': date, 'time': time, if (link != null) 'link': link};
    try {
      final meeting = await ref.read(apiServiceProvider).createMeeting(projectId, meetingData);
      _updateProjectInState(projectId, (p) => ProjectModel(
        id: p.id,
        ownerId: p.ownerId,
        ownerName: p.ownerName,
        title: p.title,
        description: p.description,
        skillsNeeded: p.skillsNeeded,
        seekingInvestment: p.seekingInvestment,
        investmentGoal: p.investmentGoal,
        tractionScore: p.tractionScore,
        visibility: p.visibility,
        openToUniversities: p.openToUniversities,
        createdAt: p.createdAt,
        isMember: p.isMember,
        isOwner: p.isOwner,
        isAdvisor: p.isAdvisor,
        members: p.members,
        advisor: p.advisor,
        tasks: p.tasks,
        meetings: [...p.meetings, meeting],
        repositories: p.repositories,
        documents: p.documents,
        chatMessages: p.chatMessages,
        activity: ['Scheduled meeting: $title', ...p.activity],
      ));
    } catch (_) {
      final localMeeting = ProjectMeeting(
        id: 'meet_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        date: date,
        time: time,
        link: link,
      );
      _updateProjectInState(projectId, (p) => ProjectModel(
        id: p.id,
        ownerId: p.ownerId,
        ownerName: p.ownerName,
        title: p.title,
        description: p.description,
        skillsNeeded: p.skillsNeeded,
        seekingInvestment: p.seekingInvestment,
        investmentGoal: p.investmentGoal,
        tractionScore: p.tractionScore,
        visibility: p.visibility,
        openToUniversities: p.openToUniversities,
        createdAt: p.createdAt,
        isMember: p.isMember,
        isOwner: p.isOwner,
        isAdvisor: p.isAdvisor,
        members: p.members,
        advisor: p.advisor,
        tasks: p.tasks,
        meetings: [...p.meetings, localMeeting],
        repositories: p.repositories,
        documents: p.documents,
        chatMessages: p.chatMessages,
        activity: ['Scheduled meeting: $title', ...p.activity],
      ));
    }
  }

  Future<void> addRepo(String projectId, String name, String url) async {
    try {
      final repo = await ref.read(apiServiceProvider).addRepo(projectId, {'name': name, 'url': url});
      _updateProjectInState(projectId, (p) => ProjectModel(
        id: p.id,
        ownerId: p.ownerId,
        ownerName: p.ownerName,
        title: p.title,
        description: p.description,
        skillsNeeded: p.skillsNeeded,
        seekingInvestment: p.seekingInvestment,
        investmentGoal: p.investmentGoal,
        tractionScore: p.tractionScore,
        visibility: p.visibility,
        openToUniversities: p.openToUniversities,
        createdAt: p.createdAt,
        isMember: p.isMember,
        isOwner: p.isOwner,
        isAdvisor: p.isAdvisor,
        members: p.members,
        advisor: p.advisor,
        tasks: p.tasks,
        meetings: p.meetings,
        repositories: [...p.repositories, repo],
        documents: p.documents,
        chatMessages: p.chatMessages,
        activity: ['Linked repo: $name', ...p.activity],
      ));
    } catch (_) {}
  }

  Future<void> addDoc(String projectId, String title, String url) async {
    try {
      final doc = await ref.read(apiServiceProvider).addDoc(projectId, {'title': title, 'url': url});
      _updateProjectInState(projectId, (p) => ProjectModel(
        id: p.id,
        ownerId: p.ownerId,
        ownerName: p.ownerName,
        title: p.title,
        description: p.description,
        skillsNeeded: p.skillsNeeded,
        seekingInvestment: p.seekingInvestment,
        investmentGoal: p.investmentGoal,
        tractionScore: p.tractionScore,
        visibility: p.visibility,
        openToUniversities: p.openToUniversities,
        createdAt: p.createdAt,
        isMember: p.isMember,
        isOwner: p.isOwner,
        isAdvisor: p.isAdvisor,
        members: p.members,
        advisor: p.advisor,
        tasks: p.tasks,
        meetings: p.meetings,
        repositories: p.repositories,
        documents: [...p.documents, doc],
        chatMessages: p.chatMessages,
        activity: ['Added document: $title', ...p.activity],
      ));
    } catch (_) {}
  }

  Future<void> sendChatMessage(String projectId, String text) async {
    final user = ref.read(authProvider).value;
    final newMsg = ProjectChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: user?.id ?? '',
      senderName: user?.name ?? 'Me',
      senderAvatar: user?.avatar,
      text: text,
      timestamp: 'Just now',
    );

    _updateProjectInState(projectId, (p) => ProjectModel(
      id: p.id,
      ownerId: p.ownerId,
      ownerName: p.ownerName,
      title: p.title,
      description: p.description,
      skillsNeeded: p.skillsNeeded,
      seekingInvestment: p.seekingInvestment,
      investmentGoal: p.investmentGoal,
      tractionScore: p.tractionScore,
      visibility: p.visibility,
      openToUniversities: p.openToUniversities,
      createdAt: p.createdAt,
      isMember: p.isMember,
      isOwner: p.isOwner,
      isAdvisor: p.isAdvisor,
      members: p.members,
      advisor: p.advisor,
      tasks: p.tasks,
      meetings: p.meetings,
      repositories: p.repositories,
      documents: p.documents,
      chatMessages: [...p.chatMessages, newMsg],
      activity: p.activity,
    ));

    try {
      await ref.read(apiServiceProvider).sendProjectMessage(projectId, {
        'text': text,
        'senderId': user?.id ?? '',
        'senderName': user?.name ?? 'Me',
      });
    } catch (_) {}
  }

  Future<void> requestAdvisor(String projectId, String profId, String note) async {
    try {
      await ref.read(apiServiceProvider).requestAdvisor(projectId, {
        'profId': profId,
        'note': note,
      });
    } catch (_) {}
  }

  void _updateProjectInState(String projectId, ProjectModel Function(ProjectModel) updateFn) {
    final currentList = state.value ?? [];
    state = AsyncData(currentList.map((p) => p.id == projectId ? updateFn(p) : p).toList());
  }
}

final projectsProvider = AsyncNotifierProvider<ProjectsNotifier, List<ProjectModel>>(ProjectsNotifier.new);

// ── Professors & Consultations Provider ───────────────────────────────────────

class ProfessorsNotifier extends AsyncNotifier<List<ProfessorModel>> {
  @override
  Future<List<ProfessorModel>> build() async {
    try {
      return await ref.read(apiServiceProvider).getProfessors();
    } catch (e) {
      return [];
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(apiServiceProvider).getProfessors());
  }

  Future<void> bookSession(String profId, String profName, String date, String time, String topic) async {
    final user = ref.read(authProvider).value;
    final data = {
      'profId': profId,
      'profName': profName,
      'studentId': user?.id ?? '',
      'studentName': user?.name ?? 'Student',
      'date': date,
      'time': time,
      'topic': topic,
    };
    await ref.read(apiServiceProvider).bookSession(data);
  }

  Future<void> enrollVideo(String profId, String videoId) async {
    final user = ref.read(authProvider).value;
    if (user != null) {
      try {
        await ref.read(apiServiceProvider).enrollVideo(videoId, user.id);
      } catch (_) {}
    }
  }

  Future<void> askQuestion(String profId, String question) async {
    final user = ref.read(authProvider).value;
    final data = {
      'question': question,
      'studentId': user?.id ?? '',
      'studentName': user?.name ?? 'Student',
    };
    await ref.read(apiServiceProvider).askProfessorQuestion(profId, data);
    await refresh();
  }

  Future<void> addReview(String profId, double rating, String comment) async {
    final user = ref.read(authProvider).value;
    final data = {
      'rating': rating,
      'comment': comment,
      'studentId': user?.id ?? '',
      'studentName': user?.name ?? 'Student',
    };
    await ref.read(apiServiceProvider).createProfessorReview(profId, data);
    await refresh();
  }
}

final professorsProvider = AsyncNotifierProvider<ProfessorsNotifier, List<ProfessorModel>>(ProfessorsNotifier.new);

// ── Jobs & Internships Provider ───────────────────────────────────────────────

class InternshipsNotifier extends AsyncNotifier<List<InternshipModel>> {
  @override
  Future<List<InternshipModel>> build() async {
    try {
      return await ref.read(apiServiceProvider).getInternships();
    } catch (e) {
      return [];
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(apiServiceProvider).getInternships());
  }

  Future<void> createInternship({
    required String title,
    required String company,
    required String location,
    required String stipend,
    required String type,
    required String description,
  }) async {
    final user = ref.read(authProvider).value;
    final data = {
      'ownerId': user?.id ?? '',
      'title': title,
      'company': company,
      'location': location,
      'stipend': stipend,
      'type': type,
      'description': description,
    };
    try {
      final item = await ref.read(apiServiceProvider).createInternship(data);
      state = AsyncData([item, ...?state.value]);
    } catch (_) {
      final local = InternshipModel(
        id: 'job_${DateTime.now().millisecondsSinceEpoch}',
        ownerId: user?.id ?? '',
        title: title,
        company: company,
        location: location,
        stipend: stipend,
        type: type,
        description: description,
        createdAt: 'Just now',
      );
      state = AsyncData([local, ...?state.value]);
    }
  }

  Future<void> applyToJob(String jobId, Map<String, dynamic> applicationData) async {
    await ref.read(apiServiceProvider).applyToInternship(jobId, applicationData);
    await refresh();
  }

  Future<void> updateApplicantStatus(String jobId, String applicantId, String newStatus) async {
    try {
      await ref.read(apiServiceProvider).updateApplicantStatus(jobId, applicantId, newStatus);
      await refresh();
    } catch (_) {}
  }

  Future<void> deleteInternship(String jobId) async {
    try {
      await ref.read(apiServiceProvider).deleteInternship(jobId);
    } catch (_) {}
    state = AsyncData((state.value ?? []).where((j) => j.id != jobId).toList());
  }
}

final internshipsProvider = AsyncNotifierProvider<InternshipsNotifier, List<InternshipModel>>(InternshipsNotifier.new);

// ── Investments Provider ──────────────────────────────────────────────────────

class InvestmentsNotifier extends AsyncNotifier<List<InvestmentModel>> {
  @override
  Future<List<InvestmentModel>> build() async {
    try {
      return await ref.read(apiServiceProvider).getInvestments();
    } catch (e) {
      return [];
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(apiServiceProvider).getInvestments());
  }

  Future<void> proposeInvestment(String projectId, String projectTitle, String studentLead, String amount) async {
    final user = ref.read(authProvider).value;
    final data = {
      'projectId': projectId,
      'projectTitle': projectTitle,
      'studentLead': studentLead,
      'investorId': user?.id ?? '',
      'investorName': user?.company ?? user?.name ?? 'Investor',
      'targetAmount': amount,
      'status': 'Approved',
    };
    try {
      final inv = await ref.read(apiServiceProvider).createInvestment(data);
      state = AsyncData([inv, ...?state.value]);
    } catch (_) {
      await refresh();
    }
  }

  Future<void> schedulePitchMeeting(String investmentId, String date, String time, String link, String notes) async {
    final data = {'date': date, 'time': time, 'link': link, 'notes': notes};
    await ref.read(apiServiceProvider).createInvestmentMeeting(investmentId, data);
    await refresh();
  }
}

final investmentsProvider = AsyncNotifierProvider<InvestmentsNotifier, List<InvestmentModel>>(InvestmentsNotifier.new);

// ── Network & Connections Provider ────────────────────────────────────────────

class NetworkNotifier extends AsyncNotifier<List<UserModel>> {
  @override
  Future<List<UserModel>> build() async {
    try {
      return await ref.read(apiServiceProvider).getUsers();
    } catch (e) {
      return [];
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(apiServiceProvider).getUsers());
  }

  Future<void> connect(String targetId) async {
    final user = ref.read(authProvider).value;
    if (user == null) return;
    try {
      await ref.read(apiServiceProvider).connectUser(user.id, targetId);
    } catch (_) {}
  }

  Future<void> disconnect(String targetId) async {
    final user = ref.read(authProvider).value;
    if (user == null) return;
    try {
      await ref.read(apiServiceProvider).disconnectUser(user.id, targetId);
    } catch (_) {}
  }
}

final networkProvider = AsyncNotifierProvider<NetworkNotifier, List<UserModel>>(NetworkNotifier.new);

// ── Admin Control Center Provider ─────────────────────────────────────────────

class AdminNotifier extends AsyncNotifier<List<VerificationQueueItem>> {
  @override
  Future<List<VerificationQueueItem>> build() async {
    try {
      return await ref.read(apiServiceProvider).getVerificationQueue();
    } catch (e) {
      return [];
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(apiServiceProvider).getVerificationQueue());
  }

  Future<void> verifyUser(String id, String action) async {
    try {
      await ref.read(apiServiceProvider).verifyUser(id, action);
      state = AsyncData((state.value ?? []).where((v) => v.id != id && v.userId != id).toList());
    } catch (_) {
      state = AsyncData((state.value ?? []).where((v) => v.id != id && v.userId != id).toList());
    }
  }
}

final adminProvider = AsyncNotifierProvider<AdminNotifier, List<VerificationQueueItem>>(AdminNotifier.new);

// ── Notifications Provider ────────────────────────────────────────────────────

final notificationsProvider = FutureProvider<List<NotificationModel>>((ref) async {
  final user = ref.watch(authProvider).value;
  if (user == null) return [];
  try {
    return await ref.read(apiServiceProvider).getNotifications(user.id);
  } catch (_) {
    return [
      const NotificationModel(
        id: 'notif_1',
        title: 'Welcome to UniYO!',
        message: 'Explore Sri Lankan university collaborations, student projects, and verified faculty advisors.',
        createdAt: '1h ago',
      ),
    ];
  }
});

// ── AI Chat Provider (Role Scoped) ────────────────────────────────────────────

final _chatLoadingState = StateProvider<bool>((_) => false);
final chatLoadingProvider = Provider<bool>((ref) => ref.watch(_chatLoadingState));

class ChatNotifier extends Notifier<List<ChatMessage>> {
  @override
  List<ChatMessage> build() => [];

  String _uid() => '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';

  Future<void> send(String role, String text) async {
    state = [
      ...state,
      ChatMessage(id: _uid(), sender: MessageSender.user, text: text, sources: [], timestamp: DateTime.now()),
    ];

    ref.read(_chatLoadingState.notifier).state = true;
    try {
      final res = await ref.read(apiServiceProvider).chat(role, text);
      state = [
        ...state,
        ChatMessage(
          id: _uid(),
          sender: MessageSender.assistant,
          text: res.response.isEmpty ? '(no response)' : res.response,
          sources: res.sources,
          timestamp: DateTime.now(),
        ),
      ];
    } on ApiException catch (e) {
      state = [
        ...state,
        ChatMessage(
          id: _uid(),
          sender: MessageSender.assistant,
          text: 'Error: ${e.message}',
          sources: [],
          timestamp: DateTime.now(),
        ),
      ];
    } finally {
      ref.read(_chatLoadingState.notifier).state = false;
    }
  }

  void clear() => state = [];
}

final chatProvider = NotifierProvider<ChatNotifier, List<ChatMessage>>(ChatNotifier.new);

// ── Professor Dedicated State Providers ───────────────────────────────────────

class ProfSessionsNotifier extends AsyncNotifier<List<OfficeHourSession>> {
  @override
  Future<List<OfficeHourSession>> build() async {
    final user = ref.watch(authProvider).value;
    if (user == null) return [];
    try {
      final sessions = await ref.read(apiServiceProvider).getSessions(params: {'profId': user.id});
      if (sessions.isNotEmpty) return sessions;
    } catch (_) {}

    return const [
      OfficeHourSession(
        id: 'sess_1',
        profId: 'usr_prof_cmb_1',
        profName: 'Prof. Rohan Abeyaratne',
        studentId: 'usr_student_sliit_1',
        studentName: 'Kusal Perera',
        university: 'SLIIT',
        type: 'Research Advisory',
        date: 'Oct 12, 2026',
        time: '10:30 AM',
        topic: 'Agentic AI Architecture & Thesis Proposal Review',
        status: 'Approved',
        meetingLink: 'https://meet.google.com/uniyo-advisory',
        responseMessage: 'Looking forward to reviewing your system diagram.',
        rating: 5.0,
        ratingComment: 'Extremely insightful session on distributed agent design.',
      ),
      OfficeHourSession(
        id: 'sess_2',
        profId: 'usr_prof_cmb_1',
        profName: 'Prof. Rohan Abeyaratne',
        studentId: 'usr_uom_3',
        studentName: 'Nethmi Silva',
        university: 'University of Moratuwa',
        type: 'Consultation',
        date: 'Oct 14, 2026',
        time: '02:00 PM',
        topic: 'Drone Telemetry Research Methodology & IEEE Standards',
        status: 'Pending',
      ),
      OfficeHourSession(
        id: 'sess_3',
        profId: 'usr_prof_cmb_1',
        profName: 'Prof. Rohan Abeyaratne',
        studentId: 'usr_uoc_2',
        studentName: 'Amara Weerasinghe',
        university: 'University of Colombo',
        type: 'Thesis Defense',
        date: 'Sep 28, 2026',
        time: '11:00 AM',
        topic: 'Biomedical Image Segmentation Pipeline Review',
        status: 'Approved',
        meetingLink: 'https://meet.google.com/uniyo-thesis',
        rating: 5.0,
        ratingComment: 'Professor gave clear directions for resolving loss curve convergence.',
      ),
    ];
  }

  Future<void> refresh() async {
    final user = ref.read(authProvider).value;
    if (user == null) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(apiServiceProvider).getSessions(params: {'profId': user.id}));
  }

  Future<void> approveSession(String sessionId, String meetingLink, {String? responseMessage}) async {
    final user = ref.read(authProvider).value;
    final current = state.value ?? [];
    state = AsyncData(current.map((s) {
      if (s.id == sessionId) {
        return OfficeHourSession(
          id: s.id,
          profId: s.profId,
          profName: s.profName,
          studentId: s.studentId,
          studentName: s.studentName,
          university: s.university,
          type: s.type,
          date: s.date,
          time: s.time,
          topic: s.topic,
          status: 'Approved',
          meetingLink: meetingLink,
          responseMessage: responseMessage ?? s.responseMessage,
          rejectionReason: null,
          rating: s.rating,
          ratingComment: s.ratingComment,
        );
      }
      return s;
    }).toList());

    try {
      await ref.read(apiServiceProvider).updateSession(sessionId, {
        'actorId': user?.id,
        'status': 'Approved',
        'meetingLink': meetingLink,
        if (responseMessage != null) 'responseMessage': responseMessage,
      });
    } catch (_) {}
  }

  Future<void> rejectSession(String sessionId, String rejectionReason, {String? responseMessage}) async {
    final user = ref.read(authProvider).value;
    final current = state.value ?? [];
    state = AsyncData(current.map((s) {
      if (s.id == sessionId) {
        return OfficeHourSession(
          id: s.id,
          profId: s.profId,
          profName: s.profName,
          studentId: s.studentId,
          studentName: s.studentName,
          university: s.university,
          type: s.type,
          date: s.date,
          time: s.time,
          topic: s.topic,
          status: 'Rejected',
          meetingLink: s.meetingLink,
          responseMessage: responseMessage ?? s.responseMessage,
          rejectionReason: rejectionReason,
          rating: s.rating,
          ratingComment: s.ratingComment,
        );
      }
      return s;
    }).toList());

    try {
      await ref.read(apiServiceProvider).updateSession(sessionId, {
        'actorId': user?.id,
        'status': 'Rejected',
        'rejectionReason': rejectionReason,
        if (responseMessage != null) 'responseMessage': responseMessage,
      });
    } catch (_) {}
  }

  Future<void> editSession(String sessionId, {required String date, required String time, required String topic}) async {
    final user = ref.read(authProvider).value;
    final current = state.value ?? [];
    state = AsyncData(current.map((s) {
      if (s.id == sessionId) {
        return OfficeHourSession(
          id: s.id,
          profId: s.profId,
          profName: s.profName,
          studentId: s.studentId,
          studentName: s.studentName,
          university: s.university,
          type: s.type,
          date: date,
          time: time,
          topic: topic,
          status: s.status,
          meetingLink: s.meetingLink,
          responseMessage: s.responseMessage,
          rejectionReason: s.rejectionReason,
          rating: s.rating,
          ratingComment: s.ratingComment,
        );
      }
      return s;
    }).toList());

    try {
      await ref.read(apiServiceProvider).updateSession(sessionId, {
        'actorId': user?.id,
        'date': date,
        'time': time,
        'topic': topic,
      });
    } catch (_) {}
  }

  Future<void> cancelSession(String sessionId) async {
    final user = ref.read(authProvider).value;
    final current = state.value ?? [];
    state = AsyncData(current.where((s) => s.id != sessionId).toList());
    try {
      await ref.read(apiServiceProvider).deleteSession(sessionId, user?.id ?? '');
    } catch (_) {}
  }
}

final profSessionsProvider = AsyncNotifierProvider<ProfSessionsNotifier, List<OfficeHourSession>>(ProfSessionsNotifier.new);

class ProfAvailabilityNotifier extends AsyncNotifier<List<AvailabilitySlot>> {
  @override
  Future<List<AvailabilitySlot>> build() async {
    final user = ref.watch(authProvider).value;
    if (user == null) return [];
    try {
      final slots = await ref.read(apiServiceProvider).getAvailability(user.id);
      if (slots.isNotEmpty) return slots;
    } catch (_) {}

    return const [
      AvailabilitySlot(id: 'avail_1', day: 'Monday', time: '10:00 AM - 12:00 PM'),
      AvailabilitySlot(id: 'avail_2', day: 'Wednesday', time: '02:00 PM - 04:00 PM'),
      AvailabilitySlot(id: 'avail_3', day: 'Friday', time: '09:00 AM - 11:00 AM'),
    ];
  }

  Future<void> addSlot(String day, String time) async {
    final user = ref.read(authProvider).value;
    if (user == null) return;
    final newSlot = AvailabilitySlot(
      id: 'slot_${DateTime.now().millisecondsSinceEpoch}',
      day: day,
      time: time,
    );
    state = AsyncData([...(state.value ?? []), newSlot]);

    try {
      await ref.read(apiServiceProvider).addAvailability(user.id, {'day': day, 'time': time});
    } catch (_) {}
  }

  Future<void> removeSlot(String slotId) async {
    final user = ref.read(authProvider).value;
    if (user == null) return;
    state = AsyncData((state.value ?? []).where((s) => s.id != slotId).toList());

    try {
      await ref.read(apiServiceProvider).deleteAvailability(user.id, slotId);
    } catch (_) {}
  }
}

final profAvailabilityProvider = AsyncNotifierProvider<ProfAvailabilityNotifier, List<AvailabilitySlot>>(ProfAvailabilityNotifier.new);

class ProfVideosNotifier extends AsyncNotifier<List<ProfessorVideo>> {
  @override
  Future<List<ProfessorVideo>> build() async {
    final user = ref.watch(authProvider).value;
    if (user == null) return [];
    try {
      final vids = await ref.read(apiServiceProvider).getProfessorVideos(user.id);
      if (vids.isNotEmpty) return vids;
    } catch (_) {}

    return const [
      ProfessorVideo(
        id: 'vid_1',
        title: 'Data Science Research Methodology for Undergraduates',
        description: 'Foundations of statistical analysis, hypothesis testing, and dataset validation for high-impact research publications.',
        videoUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        thumbnailUrl: 'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=600',
        thumbnail: 'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=600',
        duration: '35 min',
        durationMinutes: 35,
        price: 'LKR 1,500',
        tags: ['DataScience', 'Research', 'Methodology'],
        views: 240,
        avgRating: 4.9,
        enrolledCount: 128,
        impressions: [
          VideoImpression(
            id: 'imp_1',
            studentId: 'usr_student_sliit_1',
            studentName: 'Kusal Perera',
            rating: 5.0,
            comment: 'Very thorough explanation of hypothesis testing and validation datasets.',
            videoTitle: 'Data Science Research Methodology',
          ),
          VideoImpression(
            id: 'imp_2',
            studentId: 'usr_uoc_2',
            studentName: 'Amara Weerasinghe',
            rating: 4.8,
            comment: 'Helped tremendously with framing our IEEE paper methodology.',
            videoTitle: 'Data Science Research Methodology',
          ),
        ],
      ),
      ProfessorVideo(
        id: 'vid_2',
        title: 'Building Agentic AI Systems with Tool-Calling Orchestrations',
        description: 'Multi-agent frameworks, semantic routing, and production LLM orchestration patterns for engineering scholars.',
        videoUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        thumbnailUrl: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=600',
        thumbnail: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=600',
        duration: '42 min',
        durationMinutes: 42,
        price: 'Free',
        tags: ['AI', 'LLM', 'Agents', 'Flutter'],
        views: 412,
        avgRating: 4.8,
        enrolledCount: 89,
        impressions: [
          VideoImpression(
            id: 'imp_3',
            studentId: 'usr_uom_3',
            studentName: 'Chamath Perera',
            rating: 5.0,
            comment: 'Clear practical architectures for autonomous agent tool invocations.',
            videoTitle: 'Building Agentic AI Systems',
          ),
        ],
      ),
    ];
  }

  Future<void> createVideo(Map<String, dynamic> data) async {
    final user = ref.read(authProvider).value;
    if (user == null) return;
    try {
      final newVid = await ref.read(apiServiceProvider).createProfessorVideo(user.id, data);
      state = AsyncData([newVid, ...(state.value ?? [])]);
    } catch (_) {
      final localVid = ProfessorVideo.fromJson({
        'id': 'vid_${DateTime.now().millisecondsSinceEpoch}',
        ...data,
      });
      state = AsyncData([localVid, ...(state.value ?? [])]);
    }
  }

  Future<void> updateVideo(String videoId, Map<String, dynamic> data) async {
    final user = ref.read(authProvider).value;
    final current = state.value ?? [];
    state = AsyncData(current.map((v) {
      if (v.id == videoId) {
        return ProfessorVideo.fromJson({...v.toJson(), ...data});
      }
      return v;
    }).toList());

    if (user != null) {
      try {
        await ref.read(apiServiceProvider).updateProfessorVideo(user.id, videoId, data);
      } catch (_) {}
    }
  }

  Future<void> deleteVideo(String videoId) async {
    final user = ref.read(authProvider).value;
    state = AsyncData((state.value ?? []).where((v) => v.id != videoId).toList());
    if (user != null) {
      try {
        await ref.read(apiServiceProvider).deleteProfessorVideo(user.id, videoId);
      } catch (_) {}
    }
  }
}

final profVideosProvider = AsyncNotifierProvider<ProfVideosNotifier, List<ProfessorVideo>>(ProfVideosNotifier.new);

class ProfQuestionsNotifier extends AsyncNotifier<List<ProfessorQuestion>> {
  @override
  Future<List<ProfessorQuestion>> build() async {
    final user = ref.watch(authProvider).value;
    if (user == null) return [];
    try {
      final questions = await ref.read(apiServiceProvider).getProfessorQuestions(user.id);
      if (questions.isNotEmpty) return questions;
    } catch (_) {}

    return const [
      ProfessorQuestion(
        id: 'q_1',
        studentId: 'usr_student_sliit_1',
        studentName: 'Kusal Perera (SLIIT)',
        studentAvatar: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
        question: 'Which open-source vector database provides the lowest latency for embeddings in mobile production deployments?',
        answer: 'pgvector on PostgreSQL is great for hybrid relational data, while Qdrant or Milvus excel for million-scale standalone collections.',
        answeredAt: '2 days ago',
        createdAt: '3 days ago',
      ),
      ProfessorQuestion(
        id: 'q_2',
        studentId: 'usr_uom_3',
        studentName: 'Chamath Perera (UoM)',
        studentAvatar: 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=150',
        question: 'Are there recommended evaluation benchmarks for Sri Lankan Sinhala/Tamil NLP LLM fine-tuning?',
        answer: null,
        createdAt: 'Yesterday',
      ),
      ProfessorQuestion(
        id: 'q_3',
        studentId: 'usr_uoc_2',
        studentName: 'Amara Weerasinghe (Colombo)',
        studentAvatar: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
        question: 'Could we request GPU server access for our medical image segmentation cross-validation benchmarks?',
        answer: 'Yes, please book a 15-minute slot on Wednesday so we can assign an internal compute cluster key.',
        answeredAt: '4 days ago',
        createdAt: '5 days ago',
      ),
    ];
  }

  Future<void> answerQuestion(String questionId, String answerText) async {
    final user = ref.read(authProvider).value;
    final current = state.value ?? [];
    state = AsyncData(current.map((q) {
      if (q.id == questionId) {
        return ProfessorQuestion(
          id: q.id,
          studentId: q.studentId,
          studentName: q.studentName,
          studentAvatar: q.studentAvatar,
          question: q.question,
          answer: answerText,
          answeredAt: 'Just now',
          createdAt: q.createdAt,
        );
      }
      return q;
    }).toList());

    if (user != null) {
      try {
        await ref.read(apiServiceProvider).answerProfessorQuestion(user.id, questionId, answerText);
      } catch (_) {}
    }
  }

  Future<void> updateAnswer(String questionId, String answerText) async {
    final user = ref.read(authProvider).value;
    final current = state.value ?? [];
    state = AsyncData(current.map((q) {
      if (q.id == questionId) {
        return ProfessorQuestion(
          id: q.id,
          studentId: q.studentId,
          studentName: q.studentName,
          studentAvatar: q.studentAvatar,
          question: q.question,
          answer: answerText,
          answeredAt: 'Updated just now',
          createdAt: q.createdAt,
        );
      }
      return q;
    }).toList());

    if (user != null) {
      try {
        await ref.read(apiServiceProvider).updateProfessorAnswer(user.id, questionId, answerText);
      } catch (_) {}
    }
  }

  Future<void> deleteAnswer(String questionId) async {
    final user = ref.read(authProvider).value;
    final current = state.value ?? [];
    state = AsyncData(current.map((q) {
      if (q.id == questionId) {
        return ProfessorQuestion(
          id: q.id,
          studentId: q.studentId,
          studentName: q.studentName,
          studentAvatar: q.studentAvatar,
          question: q.question,
          answer: null,
          answeredAt: null,
          createdAt: q.createdAt,
        );
      }
      return q;
    }).toList());

    if (user != null) {
      try {
        await ref.read(apiServiceProvider).deleteProfessorAnswer(user.id, questionId);
      } catch (_) {}
    }
  }

  Future<void> deleteQuestion(String questionId) async {
    final user = ref.read(authProvider).value;
    state = AsyncData((state.value ?? []).where((q) => q.id != questionId).toList());
    if (user != null) {
      try {
        await ref.read(apiServiceProvider).deleteProfessorQuestion(user.id, questionId);
      } catch (_) {}
    }
  }
}

final profQuestionsProvider = AsyncNotifierProvider<ProfQuestionsNotifier, List<ProfessorQuestion>>(ProfQuestionsNotifier.new);

class ProfAdvisedNotifier extends AsyncNotifier<List<ProjectModel>> {
  @override
  Future<List<ProjectModel>> build() async {
    final user = ref.watch(authProvider).value;
    if (user == null) return [];
    try {
      final projects = await ref.read(apiServiceProvider).getAdvisedProjects(user.id);
      if (projects.isNotEmpty) return projects;
    } catch (_) {}

    return const [
      ProjectModel(
        id: 'proj_1',
        ownerId: 'usr_student_sliit_1',
        ownerName: 'Kusal Pathirana',
        title: 'AgriSense LK — IoT Crop Monitoring',
        description: 'Smart sensor networks deployed across Central Province tea estates to predict leaf disease and soil humidity variations.',
        skillsNeeded: ['IoT', 'Flutter', 'TensorFlow Lite', 'Python'],
        seekingInvestment: true,
        tractionScore: 88,
        visibility: 'public',
        openToUniversities: 'all',
        createdAt: '2026-03-15',
        isAdvisor: true,
        members: [
          ProjectMember(id: 'usr_student_sliit_1', name: 'Kusal Pathirana', role: 'student', university: 'SLIIT'),
        ],
        tasks: [],
        meetings: [],
        repositories: [],
        documents: [],
        chatMessages: [],
        activity: ['Supervision accepted by Prof. Rohan Abeyaratne'],
      ),
      ProjectModel(
        id: 'proj_2',
        ownerId: 'usr_uoc_2',
        ownerName: 'Amara Weerasinghe',
        title: 'MediSync LK — FHIR Health Records',
        description: 'Unified electronic health records compliant with FHIR HL7 standards for Sri Lankan government teaching hospitals.',
        skillsNeeded: ['Go', 'PostgreSQL', 'Docker', 'FHIR'],
        seekingInvestment: false,
        tractionScore: 74,
        visibility: 'public',
        openToUniversities: 'all',
        createdAt: '2026-03-20',
        isAdvisor: true,
        members: [
          ProjectMember(id: 'usr_uoc_2', name: 'Amara Weerasinghe', role: 'student', university: 'University of Colombo'),
        ],
        tasks: [],
        meetings: [],
        repositories: [],
        documents: [],
        chatMessages: [],
        activity: ['Clinical review session scheduled'],
      ),
    ];
  }

  Future<void> refresh() async {
    final user = ref.read(authProvider).value;
    if (user == null) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(apiServiceProvider).getAdvisedProjects(user.id));
  }
}

final profAdvisedProvider = AsyncNotifierProvider<ProfAdvisedNotifier, List<ProjectModel>>(ProfAdvisedNotifier.new);

class ProfAdvisorRequestsNotifier extends AsyncNotifier<List<AdvisorRequest>> {
  @override
  Future<List<AdvisorRequest>> build() async {
    final user = ref.watch(authProvider).value;
    if (user == null) return [];
    try {
      final reqs = await ref.read(apiServiceProvider).getAdvisorRequests(user.id);
      if (reqs.isNotEmpty) {
        return reqs.map((r) => AdvisorRequest.fromJson(r as Map<String, dynamic>)).toList();
      }
    } catch (_) {}

    return const [
      AdvisorRequest(
        id: 'req_1',
        projectId: 'proj_3',
        projectTitle: 'CeylonGrid: Decentralized Micro-Hydro Telemetry',
        ownerName: 'Chamath Perera (UoM)',
        ownerAvatar: 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=150',
        pitch: 'We request your guidance for our grid-tie inverter synchronization algorithms and research paper submission to IEEE PES.',
        createdAt: '1 day ago',
      ),
    ];
  }

  Future<void> respondAdvisor(String projectId, String status) async {
    final user = ref.read(authProvider).value;
    state = AsyncData((state.value ?? []).where((r) => r.projectId != projectId).toList());

    if (user != null) {
      try {
        await ref.read(apiServiceProvider).respondAdvisor(projectId, user.id, status);
        if (status == 'Active') {
          ref.read(profAdvisedProvider.notifier).refresh();
        }
      } catch (_) {}
    }
  }
}

final profAdvisorRequestsProvider = AsyncNotifierProvider<ProfAdvisorRequestsNotifier, List<AdvisorRequest>>(ProfAdvisorRequestsNotifier.new);

class ProfReviewsNotifier extends AsyncNotifier<List<ProfessorReview>> {
  @override
  Future<List<ProfessorReview>> build() async {
    final user = ref.watch(authProvider).value;
    if (user == null) return [];
    try {
      final revs = await ref.read(apiServiceProvider).getProfessorReviews(user.id);
      if (revs.isNotEmpty) return revs;
    } catch (_) {}

    return const [
      ProfessorReview(
        id: 'rev_1',
        studentId: 'usr_student_sliit_1',
        studentName: 'Kusal Perera (SLIIT)',
        rating: 5.0,
        comment: 'Incredible thesis advisor. Helped shape our research methodology and patent application. Extremely supportive and knowledgeable.',
        createdAt: '3 days ago',
      ),
      ProfessorReview(
        id: 'rev_2',
        studentId: 'usr_uoc_2',
        studentName: 'Amara Weerasinghe (Colombo)',
        rating: 5.0,
        comment: 'Very supportive during office hours. Great guidance on neural network architectures and loss function convergence.',
        createdAt: '1 week ago',
      ),
      ProfessorReview(
        id: 'rev_3',
        studentId: 'usr_uom_3',
        studentName: 'Chamath Perera (UoM)',
        rating: 4.8,
        comment: 'Provides deep real-world insights into distributed systems and cloud orchestration.',
        createdAt: '2 weeks ago',
      ),
    ];
  }

  Future<void> submitComplaint(String targetType, String targetId, String reason) async {
    final user = ref.read(authProvider).value;
    if (user == null) return;
    await ref.read(apiServiceProvider).submitComplaint({
      'reporterId': user.id,
      'targetType': targetType,
      'targetId': targetId,
      'reason': reason,
    });
  }
}

final profReviewsProvider = AsyncNotifierProvider<ProfReviewsNotifier, List<ProfessorReview>>(ProfReviewsNotifier.new);