// lib/models/models.dart
// Dart data classes matching exact JSON shapes returned by the backend.

// ─── RAG / AI ────────────────────────────────────────────────────────────────

/// One ranked document from pgvector similarity search.
/// JSON: { "type": "student_profile", "id": "usr_...", "similarity": 0.9123 }
class RagSource {
  final String type;
  final String id;
  final double similarity;

  const RagSource({required this.type, required this.id, required this.similarity});

  factory RagSource.fromJson(Map<String, dynamic> j) => RagSource(
        type: j['type'] as String? ?? '',
        id: j['id'] as String? ?? '',
        similarity: (j['similarity'] as num?)?.toDouble() ?? 0.0,
      );
}

/// POST /api/ai/chat response.
/// JSON: { "response": "...", "sources": [...] }
class AiChatResponse {
  final String response;
  final List<RagSource> sources;

  const AiChatResponse({required this.response, required this.sources});

  factory AiChatResponse.fromJson(Map<String, dynamic> j) => AiChatResponse(
        response: j['response'] as String? ?? '',
        sources: (j['sources'] as List<dynamic>? ?? [])
            .map((s) => RagSource.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

// ─── Chat (local state, not persisted on server) ──────────────────────────────

enum MessageSender { user, assistant }

class ChatMessage {
  final String id;
  final MessageSender sender;
  final String text;
  final List<RagSource> sources;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.sources,
    required this.timestamp,
  });

  bool get isUser => sender == MessageSender.user;
}

// ─── User ─────────────────────────────────────────────────────────────────────

class UserStats {
  final int connections;
  final int projects;
  final int posts;
  final int advisedProjects;

  const UserStats({
    required this.connections,
    required this.projects,
    required this.posts,
    required this.advisedProjects,
  });

  factory UserStats.fromJson(Map<String, dynamic> j) => UserStats(
        connections: (j['connections'] as num?)?.toInt() ?? 0,
        projects: (j['projects'] as num?)?.toInt() ?? 0,
        posts: (j['posts'] as num?)?.toInt() ?? 0,
        advisedProjects: (j['advisedProjects'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'connections': connections,
        'projects': projects,
        'posts': posts,
        'advisedProjects': advisedProjects,
      };
}

/// Full user object from POST /api/auth/login or GET /api/users/:id
class UserModel {
  final String id;
  final String role;
  final String name;
  final String email;
  final String? studentId;
  final String? university;
  final String? faculty;
  final String? degree;
  final String? company;
  final String? industry;
  final String? title;
  final String? bio;
  final String? avatar;
  final List<String> skills;
  final bool verified;
  final String? verificationStatus;
  final String? verificationReason;
  final UserStats? stats;
  final Map<String, dynamic>? enterpriseProfile;

  String? get brn => enterpriseProfile?['brn']?.toString();
  String? get tinVat => enterpriseProfile?['tinVat']?.toString() ?? enterpriseProfile?['tin_vat']?.toString();

  const UserModel({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    this.studentId,
    this.university,
    this.faculty,
    this.degree,
    this.company,
    this.industry,
    this.title,
    this.bio,
    this.avatar,
    required this.skills,
    required this.verified,
    this.verificationStatus,
    this.verificationReason,
    this.stats,
    this.enterpriseProfile,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id']?.toString() ?? '',
        role: j['role']?.toString() ?? 'student',
        name: j['name']?.toString() ?? '',
        email: j['email']?.toString() ?? '',
        studentId: (j['studentId'] ?? j['student_id'])?.toString(),
        university: (j['university'] ?? j['university_name'])?.toString(),
        faculty: j['faculty']?.toString(),
        degree: j['degree']?.toString(),
        company: j['company']?.toString(),
        industry: j['industry']?.toString(),
        title: j['title']?.toString(),
        bio: j['bio']?.toString(),
        avatar: (j['avatar'] ?? j['avatar_base64'] ?? j['avatarBase64'])?.toString(),
        skills: (j['skills'] is List)
            ? (j['skills'] as List<dynamic>).map((s) => s.toString()).toList()
            : (j['skills'] is String && (j['skills'] as String).isNotEmpty)
                ? (j['skills'] as String).split(',').map((s) => s.trim()).toList()
                : <String>[],
        verified: j['verified'] == true || (j['verificationStatus'] ?? j['verification_status']) == 'verified',
        verificationStatus: (j['verificationStatus'] ?? j['verification_status'])?.toString(),
        verificationReason: (j['verificationReason'] ?? j['verification_reason'])?.toString(),
        stats: j['stats'] != null && j['stats'] is Map<String, dynamic>
            ? UserStats.fromJson(j['stats'] as Map<String, dynamic>)
            : null,
        enterpriseProfile: j['enterpriseProfile'] is Map<String, dynamic>
            ? (j['enterpriseProfile'] as Map<String, dynamic>)
            : (j['enterprise_profile'] is Map<String, dynamic>
                ? (j['enterprise_profile'] as Map<String, dynamic>)
                : null),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'name': name,
        'email': email,
        if (studentId != null) 'studentId': studentId,
        if (university != null) 'university': university,
        if (faculty != null) 'faculty': faculty,
        if (degree != null) 'degree': degree,
        if (company != null) 'company': company,
        if (industry != null) 'industry': industry,
        if (title != null) 'title': title,
        if (bio != null) 'bio': bio,
        if (avatar != null) 'avatar': avatar,
        'skills': skills,
        'verified': verified,
        if (verificationStatus != null) 'verificationStatus': verificationStatus,
        if (verificationReason != null) 'verificationReason': verificationReason,
        if (stats != null) 'stats': stats!.toJson(),
      };
}

/// POST /api/auth/login response: { "success": true, "user": {...} }
class AuthResponse {
  final bool success;
  final UserModel user;

  const AuthResponse({required this.success, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> j) => AuthResponse(
        success: j['success'] as bool? ?? false,
        user: UserModel.fromJson(j['user'] as Map<String, dynamic>),
      );
}

// ─── Posts & Comments ─────────────────────────────────────────────────────────

class PostAuthor {
  final String id;
  final String name;
  final String university;
  final String? avatar;
  final String? role;

  const PostAuthor({
    required this.id,
    required this.name,
    required this.university,
    this.avatar,
    this.role,
  });

  factory PostAuthor.fromJson(Map<String, dynamic> j) => PostAuthor(
        id: j['id']?.toString() ?? '',
        name: j['name']?.toString() ?? 'UniYO Member',
        university: (j['university'] ?? j['university_name'])?.toString() ?? 'Sri Lanka',
        avatar: (j['avatar'] ?? j['avatarBase64'] ?? j['avatar_base64'])?.toString(),
        role: j['role']?.toString(),
      );
}

class PostComment {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String text;
  final String createdAt;

  const PostComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.text,
    required this.createdAt,
  });

  factory PostComment.fromJson(Map<String, dynamic> j) => PostComment(
        id: j['id']?.toString() ?? '',
        authorId: (j['authorId'] ?? j['author_id'] ?? (j['author'] is Map ? j['author']['id'] : null))?.toString() ?? '',
        authorName: (j['authorName'] ?? j['author_name'] ?? (j['author'] is Map ? j['author']['name'] : null))?.toString() ?? 'Member',
        authorAvatar: (j['authorAvatar'] ?? j['author_avatar'] ?? (j['author'] is Map ? j['author']['avatar'] : null))?.toString(),
        text: (j['text'] ?? j['content'] ?? '')?.toString() ?? '',
        createdAt: (j['createdAt'] ?? j['created_at'] ?? '')?.toString() ?? '',
      );
}

class PostModel {
  final String id;
  final PostAuthor author;
  final String content;
  final String? image;
  final List<String> tags;
  final int likesCount;
  final bool isLiked;
  final int commentsCount;
  final List<PostComment> comments;
  final String createdAt;

  const PostModel({
    required this.id,
    required this.author,
    required this.content,
    this.image,
    required this.tags,
    required this.likesCount,
    required this.isLiked,
    required this.commentsCount,
    required this.comments,
    required this.createdAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> j) {
    PostAuthor parsedAuthor;
    if (j['author'] is Map<String, dynamic>) {
      parsedAuthor = PostAuthor.fromJson(j['author'] as Map<String, dynamic>);
    } else {
      parsedAuthor = PostAuthor(
        id: (j['authorId'] ?? j['author_id'])?.toString() ?? '',
        name: (j['authorName'] ?? j['author_name'])?.toString() ?? 'Member',
        university: (j['university'] ?? '')?.toString() ?? '',
        avatar: (j['avatar'] ?? '')?.toString(),
      );
    }

    final rawLikes = j['likes'];
    int count = 0;
    bool liked = j['isLiked'] == true;
    if (rawLikes is List) {
      count = rawLikes.length;
    } else if (rawLikes is num) {
      count = rawLikes.toInt();
    }

    final rawComments = j['comments'];
    final List<PostComment> commentList = [];
    if (rawComments is List) {
      for (final c in rawComments) {
        if (c is Map<String, dynamic>) {
          commentList.add(PostComment.fromJson(c));
        }
      }
    }

    final rawTags = j['tags'];
    List<String> tagsList = [];
    if (rawTags is List) {
      tagsList = rawTags.map((t) => t.toString()).toList();
    } else if (rawTags is String && rawTags.isNotEmpty) {
      tagsList = rawTags.split(',').map((t) => t.trim()).toList();
    }

    return PostModel(
      id: j['id']?.toString() ?? '',
      author: parsedAuthor,
      content: (j['content'] ?? j['text'])?.toString() ?? '',
      image: (j['image'] ?? j['imageBase64'] ?? j['image_base64'])?.toString(),
      tags: tagsList,
      likesCount: count,
      isLiked: liked,
      commentsCount: (j['commentsCount'] as num?)?.toInt() ?? commentList.length,
      comments: commentList,
      createdAt: (j['createdAt'] ?? j['created_at'] ?? j['timestamp'])?.toString() ?? '',
    );
  }

  PostModel copyWith({
    int? likesCount,
    bool? isLiked,
    List<PostComment>? comments,
    int? commentsCount,
  }) =>
      PostModel(
        id: id,
        author: author,
        content: content,
        image: image,
        tags: tags,
        likesCount: likesCount ?? this.likesCount,
        isLiked: isLiked ?? this.isLiked,
        commentsCount: commentsCount ?? this.commentsCount,
        comments: comments ?? this.comments,
        createdAt: createdAt,
      );
}

// ─── Projects & Workspace ─────────────────────────────────────────────────────

class ProjectMember {
  final String id;
  final String name;
  final String? university;
  final String? avatar;
  final String role;

  const ProjectMember({
    required this.id,
    required this.name,
    this.university,
    this.avatar,
    this.role = 'Member',
  });

  factory ProjectMember.fromJson(Map<String, dynamic> j) => ProjectMember(
        id: (j['id'] ?? j['userId'] ?? j['user_id'])?.toString() ?? '',
        name: (j['name'] ?? j['userName'] ?? 'Member')?.toString() ?? 'Member',
        university: (j['university'] ?? j['university_name'])?.toString(),
        avatar: (j['avatar'] ?? j['avatarBase64'])?.toString(),
        role: (j['role'] ?? 'Member')?.toString() ?? 'Member',
      );
}

class ProjectAdvisor {
  final String id;
  final String name;
  final String? university;
  final String? avatar;
  final String? title;
  final String status;

  const ProjectAdvisor({
    required this.id,
    required this.name,
    this.university,
    this.avatar,
    this.title,
    this.status = 'approved',
  });

  factory ProjectAdvisor.fromJson(Map<String, dynamic> j) => ProjectAdvisor(
        id: (j['id'] ?? j['profId'] ?? j['prof_id'])?.toString() ?? '',
        name: (j['name'] ?? 'Professor')?.toString() ?? 'Professor',
        university: (j['university'] ?? j['university_name'])?.toString(),
        avatar: (j['avatar'] ?? j['avatarBase64'])?.toString(),
        title: j['title']?.toString(),
        status: (j['status'] ?? 'approved')?.toString() ?? 'approved',
      );
}

class ProjectTask {
  final String id;
  final String title;
  final String status; // 'todo' | 'in_progress' | 'done'
  final String? assigneeName;
  final String? dueDate;

  const ProjectTask({
    required this.id,
    required this.title,
    this.status = 'todo',
    this.assigneeName,
    this.dueDate,
  });

  factory ProjectTask.fromJson(Map<String, dynamic> j) => ProjectTask(
        id: j['id']?.toString() ?? '',
        title: (j['title'] ?? j['name'] ?? 'Task')?.toString() ?? 'Task',
        status: (j['status'] ?? 'todo')?.toString() ?? 'todo',
        assigneeName: (j['assigneeName'] ?? j['assignee'])?.toString(),
        dueDate: (j['dueDate'] ?? j['due_date'])?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'status': status,
        if (assigneeName != null) 'assigneeName': assigneeName,
        if (dueDate != null) 'dueDate': dueDate,
      };
}

class ProjectMeeting {
  final String id;
  final String title;
  final String date;
  final String time;
  final String? link;

  const ProjectMeeting({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    this.link,
  });

  factory ProjectMeeting.fromJson(Map<String, dynamic> j) => ProjectMeeting(
        id: j['id']?.toString() ?? '',
        title: (j['title'] ?? 'Meeting')?.toString() ?? 'Meeting',
        date: (j['date'] ?? '')?.toString() ?? '',
        time: (j['time'] ?? '')?.toString() ?? '',
        link: j['link']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date,
        'time': time,
        if (link != null) 'link': link,
      };
}

class ProjectRepo {
  final String id;
  final String name;
  final String url;

  const ProjectRepo({required this.id, required this.name, required this.url});

  factory ProjectRepo.fromJson(Map<String, dynamic> j) => ProjectRepo(
        id: j['id']?.toString() ?? '',
        name: (j['name'] ?? 'Repository')?.toString() ?? 'Repository',
        url: (j['url'] ?? '')?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'url': url};
}

class ProjectDoc {
  final String id;
  final String title;
  final String url;

  const ProjectDoc({required this.id, required this.title, required this.url});

  factory ProjectDoc.fromJson(Map<String, dynamic> j) => ProjectDoc(
        id: j['id']?.toString() ?? '',
        title: (j['title'] ?? 'Document')?.toString() ?? 'Document',
        url: (j['url'] ?? '')?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'url': url};
}

class ProjectChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String? senderAvatar;
  final String text;
  final String timestamp;

  const ProjectChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    this.senderAvatar,
    required this.text,
    required this.timestamp,
  });

  factory ProjectChatMessage.fromJson(Map<String, dynamic> j) => ProjectChatMessage(
        id: j['id']?.toString() ?? '',
        senderId: (j['senderId'] ?? j['sender_id'])?.toString() ?? '',
        senderName: (j['senderName'] ?? j['sender_name'] ?? 'Teammate')?.toString() ?? 'Teammate',
        senderAvatar: (j['senderAvatar'] ?? j['sender_avatar'])?.toString(),
        text: (j['text'] ?? j['message'] ?? '')?.toString() ?? '',
        timestamp: (j['timestamp'] ?? j['createdAt'] ?? '')?.toString() ?? '',
      );
}

class ProjectModel {
  final String id;
  final String ownerId;
  final String ownerName;
  final String? ownerAvatar;
  final String title;
  final String description;
  final String? banner;
  final List<String> skillsNeeded;
  final bool seekingInvestment;
  final String? investmentGoal;
  final int tractionScore;
  final String visibility; // 'Public' | 'Private'
  final String openToUniversities; // 'all' | 'custom'
  final String createdAt;
  final bool isMember;
  final bool isOwner;
  final bool isAdvisor;
  final List<ProjectMember> members;
  final ProjectAdvisor? advisor;
  final List<ProjectTask> tasks;
  final List<ProjectMeeting> meetings;
  final List<ProjectRepo> repositories;
  final List<ProjectDoc> documents;
  final List<ProjectChatMessage> chatMessages;
  final List<String> activity;

  const ProjectModel({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    this.ownerAvatar,
    required this.title,
    required this.description,
    this.banner,
    required this.skillsNeeded,
    required this.seekingInvestment,
    this.investmentGoal,
    required this.tractionScore,
    required this.visibility,
    required this.openToUniversities,
    required this.createdAt,
    this.isMember = false,
    this.isOwner = false,
    this.isAdvisor = false,
    required this.members,
    this.advisor,
    required this.tasks,
    required this.meetings,
    required this.repositories,
    required this.documents,
    required this.chatMessages,
    required this.activity,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> j) {
    String ownerName = 'Project Lead';
    String? ownerAvatar;
    if (j['owner'] is Map<String, dynamic>) {
      ownerName = (j['owner']['name'] ?? 'Project Lead').toString();
      ownerAvatar = j['owner']['avatar']?.toString();
    } else if (j['ownerName'] != null) {
      ownerName = j['ownerName'].toString();
    }

    List<String> parseList(dynamic val) {
      if (val is List) return val.map((e) => e.toString()).toList();
      if (val is String && val.isNotEmpty) {
        return val.split(',').map((e) => e.trim()).toList();
      }
      return [];
    }

    final rawMembers = j['members'];
    final List<ProjectMember> memberList = [];
    if (rawMembers is List) {
      for (final m in rawMembers) {
        if (m is Map<String, dynamic>) memberList.add(ProjectMember.fromJson(m));
      }
    }

    ProjectAdvisor? parsedAdvisor;
    if (j['advisor'] != null && j['advisor'] is Map<String, dynamic>) {
      parsedAdvisor = ProjectAdvisor.fromJson(j['advisor'] as Map<String, dynamic>);
    }

    final rawTasks = j['tasks'];
    final List<ProjectTask> taskList = [];
    if (rawTasks is List) {
      for (final t in rawTasks) {
        if (t is Map<String, dynamic>) taskList.add(ProjectTask.fromJson(t));
      }
    }

    final rawMeetings = j['meetings'];
    final List<ProjectMeeting> meetingList = [];
    if (rawMeetings is List) {
      for (final m in rawMeetings) {
        if (m is Map<String, dynamic>) meetingList.add(ProjectMeeting.fromJson(m));
      }
    }

    final rawRepos = j['repositories'] ?? j['repos'];
    final List<ProjectRepo> repoList = [];
    if (rawRepos is List) {
      for (final r in rawRepos) {
        if (r is Map<String, dynamic>) repoList.add(ProjectRepo.fromJson(r));
      }
    }

    final rawDocs = j['documents'] ?? j['docs'];
    final List<ProjectDoc> docList = [];
    if (rawDocs is List) {
      for (final d in rawDocs) {
        if (d is Map<String, dynamic>) docList.add(ProjectDoc.fromJson(d));
      }
    }

    final rawChat = j['chatMessages'] ?? j['messages'];
    final List<ProjectChatMessage> chatList = [];
    if (rawChat is List) {
      for (final c in rawChat) {
        if (c is Map<String, dynamic>) chatList.add(ProjectChatMessage.fromJson(c));
      }
    }

    final rawActivity = j['activity'];
    List<String> actList = [];
    if (rawActivity is List) {
      actList = rawActivity.map((a) => a is Map ? (a['text'] ?? a['action'] ?? '').toString() : a.toString()).toList();
    }

    return ProjectModel(
      id: j['id']?.toString() ?? '',
      ownerId: (j['ownerId'] ?? j['owner_id'])?.toString() ?? '',
      ownerName: ownerName,
      ownerAvatar: ownerAvatar,
      title: (j['title'] ?? 'Untitled Project')?.toString() ?? 'Untitled Project',
      description: (j['description'] ?? '')?.toString() ?? '',
      banner: j['banner']?.toString(),
      skillsNeeded: parseList(j['skillsNeeded'] ?? j['skills_needed']),
      seekingInvestment: j['seekingInvestment'] == true || j['seeking_investment'] == true,
      investmentGoal: (j['investmentGoal'] ?? j['investment_goal'] ?? j['targetAmount'])?.toString(),
      tractionScore: (j['tractionScore'] ?? j['traction_score'] as num?)?.toInt() ?? 80,
      visibility: (j['visibility'] ?? 'Public')?.toString() ?? 'Public',
      openToUniversities: (j['openToUniversities'] ?? j['open_universities'] ?? 'all')?.toString() ?? 'all',
      createdAt: (j['createdAt'] ?? j['created_at'])?.toString() ?? '',
      isMember: j['isMember'] == true,
      isOwner: j['isOwner'] == true,
      isAdvisor: j['isAdvisor'] == true,
      members: memberList,
      advisor: parsedAdvisor,
      tasks: taskList,
      meetings: meetingList,
      repositories: repoList,
      documents: docList,
      chatMessages: chatList,
      activity: actList,
    );
  }
}

// ─── Professors & Learning ────────────────────────────────────────────────────

class VideoImpression {
  final String id;
  final String studentId;
  final String studentName;
  final double? rating;
  final String? comment;
  final String? videoTitle;

  const VideoImpression({
    required this.id,
    required this.studentId,
    required this.studentName,
    this.rating,
    this.comment,
    this.videoTitle,
  });

  factory VideoImpression.fromJson(Map<String, dynamic> j) => VideoImpression(
        id: j['id']?.toString() ?? '',
        studentId: (j['studentId'] ?? j['student_id'])?.toString() ?? '',
        studentName: (j['studentName'] ?? j['student_name'] ?? 'Student')?.toString() ?? 'Student',
        rating: (j['rating'] as num?)?.toDouble(),
        comment: (j['comment'] ?? j['text'])?.toString(),
        videoTitle: (j['videoTitle'] ?? j['video_title'])?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        if (rating != null) 'rating': rating,
        if (comment != null) 'comment': comment,
        if (videoTitle != null) 'videoTitle': videoTitle,
      };
}

class ProfessorVideo {
  final String id;
  final String title;
  final String? description;
  final String duration;
  final int? durationMinutes;
  final String price; // e.g. "Free" or "LKR 1500"
  final String? url;
  final String? videoUrl;
  final String? thumbnail;
  final String? thumbnailUrl;
  final List<String> tags;
  final int views;
  final double avgRating;
  final List<VideoImpression> impressions;
  final int enrolledCount;
  final bool isEnrolled;

  const ProfessorVideo({
    required this.id,
    required this.title,
    this.description,
    required this.duration,
    this.durationMinutes,
    required this.price,
    this.url,
    this.videoUrl,
    this.thumbnail,
    this.thumbnailUrl,
    this.tags = const [],
    this.views = 0,
    this.avgRating = 0.0,
    this.impressions = const [],
    this.enrolledCount = 0,
    this.isEnrolled = false,
  });

  factory ProfessorVideo.fromJson(Map<String, dynamic> j) {
    final vUrl = (j['videoUrl'] ?? j['video_url'] ?? j['url'])?.toString();
    final tUrl = (j['thumbnailUrl'] ?? j['thumbnail_url'] ?? j['thumbnail'])?.toString();
    final dMin = (j['durationMinutes'] ?? j['duration_minutes'] as num?)?.toInt();
    final dur = (j['duration'] != null)
        ? j['duration'].toString()
        : (dMin != null ? '$dMin min' : '30 min');

    List<String> tagsList = [];
    if (j['tags'] is List) {
      tagsList = (j['tags'] as List).map((e) => e.toString()).toList();
    } else if (j['tags'] is String && (j['tags'] as String).isNotEmpty) {
      tagsList = (j['tags'] as String).split(',').map((e) => e.trim()).toList();
    }

    List<VideoImpression> impList = [];
    if (j['impressions'] is List) {
      for (final imp in j['impressions']) {
        if (imp is Map<String, dynamic>) {
          impList.add(VideoImpression.fromJson(imp));
        }
      }
    }

    String priceStr = 'Free';
    if (j['price'] is num) {
      final pNum = (j['price'] as num).toInt();
      priceStr = pNum == 0 ? 'Free' : 'LKR $pNum';
    } else if (j['price'] != null) {
      priceStr = j['price'].toString();
    }

    return ProfessorVideo(
      id: j['id']?.toString() ?? '',
      title: (j['title'] ?? 'Lecture Video')?.toString() ?? 'Lecture Video',
      description: j['description']?.toString(),
      duration: dur,
      durationMinutes: dMin,
      price: priceStr,
      url: vUrl,
      videoUrl: vUrl,
      thumbnail: tUrl,
      thumbnailUrl: tUrl,
      tags: tagsList,
      views: (j['views'] as num?)?.toInt() ?? 0,
      avgRating: (j['avgRating'] ?? j['avg_rating'] as num?)?.toDouble() ?? 0.0,
      impressions: impList,
      enrolledCount: (j['enrolledCount'] ?? j['enrolled_count'] as num?)?.toInt() ?? 0,
      isEnrolled: j['isEnrolled'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        if (description != null) 'description': description,
        'duration': duration,
        if (durationMinutes != null) 'durationMinutes': durationMinutes,
        'price': price,
        if (videoUrl != null) 'videoUrl': videoUrl,
        if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl,
        'tags': tags,
        'views': views,
        'avgRating': avgRating,
        'impressions': impressions.map((i) => i.toJson()).toList(),
      };
}

class ProfessorReview {
  final String id;
  final String? studentId;
  final String studentName;
  final double rating;
  final String comment;
  final String? sessionId;
  final String createdAt;

  const ProfessorReview({
    required this.id,
    this.studentId,
    required this.studentName,
    required this.rating,
    required this.comment,
    this.sessionId,
    required this.createdAt,
  });

  factory ProfessorReview.fromJson(Map<String, dynamic> j) => ProfessorReview(
        id: j['id']?.toString() ?? '',
        studentId: (j['studentId'] ?? j['student_id'])?.toString(),
        studentName: (j['studentName'] ?? j['student_name'] ?? 'Student')?.toString() ?? 'Student',
        rating: (j['rating'] as num?)?.toDouble() ?? 5.0,
        comment: (j['comment'] ?? j['review'] ?? '')?.toString() ?? '',
        sessionId: (j['sessionId'] ?? j['session_id'])?.toString(),
        createdAt: (j['createdAt'] ?? j['created_at'] ?? '')?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        if (studentId != null) 'studentId': studentId,
        'studentName': studentName,
        'rating': rating,
        'comment': comment,
        if (sessionId != null) 'sessionId': sessionId,
        'createdAt': createdAt,
      };
}

class ProfessorQuestion {
  final String id;
  final String studentId;
  final String studentName;
  final String? studentAvatar;
  final String question;
  final String? answer;
  final String? answeredAt;
  final String createdAt;

  const ProfessorQuestion({
    required this.id,
    required this.studentId,
    required this.studentName,
    this.studentAvatar,
    required this.question,
    this.answer,
    this.answeredAt,
    required this.createdAt,
  });

  factory ProfessorQuestion.fromJson(Map<String, dynamic> j) => ProfessorQuestion(
        id: j['id']?.toString() ?? '',
        studentId: (j['studentId'] ?? j['student_id'])?.toString() ?? '',
        studentName: (j['studentName'] ?? j['student_name'] ?? 'Student')?.toString() ?? 'Student',
        studentAvatar: (j['studentAvatar'] ?? j['student_avatar'] ?? j['avatar'])?.toString(),
        question: (j['question'] ?? '')?.toString() ?? '',
        answer: j['answer']?.toString(),
        answeredAt: (j['answeredAt'] ?? j['answered_at'])?.toString(),
        createdAt: (j['createdAt'] ?? j['created_at'] ?? '')?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        if (studentAvatar != null) 'studentAvatar': studentAvatar,
        'question': question,
        if (answer != null) 'answer': answer,
        if (answeredAt != null) 'answeredAt': answeredAt,
        'createdAt': createdAt,
      };
}

class OfficeHourSession {
  final String id;
  final String profId;
  final String profName;
  final String studentId;
  final String studentName;
  final String type;
  final String university;
  final String date;
  final String time;
  final String topic;
  final String status; // 'Pending' | 'Approved' | 'Rejected' | 'confirmed'
  final String? meetingLink;
  final String? responseMessage;
  final String? rejectionReason;
  final double? rating;
  final String? ratingComment;

  const OfficeHourSession({
    required this.id,
    required this.profId,
    required this.profName,
    required this.studentId,
    required this.studentName,
    this.type = 'Research Advisory',
    this.university = 'Sri Lankan University',
    required this.date,
    required this.time,
    required this.topic,
    this.status = 'Pending',
    this.meetingLink,
    this.responseMessage,
    this.rejectionReason,
    this.rating,
    this.ratingComment,
  });

  factory OfficeHourSession.fromJson(Map<String, dynamic> j) => OfficeHourSession(
        id: j['id']?.toString() ?? '',
        profId: (j['profId'] ?? j['prof_id'])?.toString() ?? '',
        profName: (j['profName'] ?? j['prof_name'] ?? 'Professor')?.toString() ?? 'Professor',
        studentId: (j['studentId'] ?? j['student_id'])?.toString() ?? '',
        studentName: (j['studentName'] ?? j['student_name'] ?? 'Student')?.toString() ?? 'Student',
        type: (j['type'] ?? 'Research Advisory')?.toString() ?? 'Research Advisory',
        university: (j['university'] ?? j['university_name'] ?? 'Sri Lankan University')?.toString() ?? 'Sri Lankan University',
        date: (j['date'] ?? '')?.toString() ?? '',
        time: (j['time'] ?? '')?.toString() ?? '',
        topic: (j['topic'] ?? 'Research Advisory')?.toString() ?? 'Research Advisory',
        status: (j['status'] ?? 'Pending')?.toString() ?? 'Pending',
        meetingLink: (j['meetingLink'] ?? j['meeting_link'])?.toString(),
        responseMessage: (j['responseMessage'] ?? j['response_message'] ?? j['reply'])?.toString(),
        rejectionReason: (j['rejectionReason'] ?? j['rejection_reason'] ?? j['reason'])?.toString(),
        rating: (j['rating'] as num?)?.toDouble(),
        ratingComment: (j['ratingComment'] ?? j['rating_comment'])?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'profId': profId,
        'profName': profName,
        'studentId': studentId,
        'studentName': studentName,
        'type': type,
        'university': university,
        'date': date,
        'time': time,
        'topic': topic,
        'status': status,
        if (meetingLink != null) 'meetingLink': meetingLink,
        if (responseMessage != null) 'responseMessage': responseMessage,
        if (rejectionReason != null) 'rejectionReason': rejectionReason,
        if (rating != null) 'rating': rating,
        if (ratingComment != null) 'ratingComment': ratingComment,
      };
}

class AvailabilitySlot {
  final String id;
  final String day;
  final String time;

  const AvailabilitySlot({
    required this.id,
    required this.day,
    required this.time,
  });

  String get startTime => time.split('-').first.trim();
  String get endTime => time.contains('-') ? time.split('-').last.trim() : time;

  factory AvailabilitySlot.fromJson(Map<String, dynamic> j) {
    String t = (j['time'] ?? '').toString();
    if (t.isEmpty) {
      final s = (j['startTime'] ?? j['start_time'])?.toString() ?? '10:00 AM';
      final e = (j['endTime'] ?? j['end_time'])?.toString() ?? '11:00 AM';
      t = '$s - $e';
    }
    return AvailabilitySlot(
      id: j['id']?.toString() ?? '',
      day: (j['day'] ?? 'Monday')?.toString() ?? 'Monday',
      time: t,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'day': day,
        'time': time,
      };
}

class AdvisorRequest {
  final String id;
  final String projectId;
  final String projectTitle;
  final String ownerName;
  final String? ownerAvatar;
  final String? pitch;
  final String status;
  final String? createdAt;

  const AdvisorRequest({
    required this.id,
    required this.projectId,
    required this.projectTitle,
    required this.ownerName,
    this.ownerAvatar,
    this.pitch,
    this.status = 'Pending',
    this.createdAt,
  });

  String get studentName => ownerName;
  String? get note => pitch;

  factory AdvisorRequest.fromJson(Map<String, dynamic> j) => AdvisorRequest(
        id: j['id']?.toString() ?? j['projectId']?.toString() ?? '',
        projectId: (j['projectId'] ?? j['project_id'])?.toString() ?? '',
        projectTitle: (j['projectTitle'] ?? j['project_title'] ?? j['title'])?.toString() ?? 'Project',
        ownerName: (j['ownerName'] ?? j['owner_name'] ?? 'Student')?.toString() ?? 'Student',
        ownerAvatar: (j['ownerAvatar'] ?? j['owner_avatar'])?.toString(),
        pitch: (j['pitch'] ?? j['note'] ?? j['description'])?.toString(),
        status: (j['status'] ?? 'Pending')?.toString() ?? 'Pending',
        createdAt: (j['createdAt'] ?? j['created_at'])?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'projectTitle': projectTitle,
        'ownerName': ownerName,
        if (ownerAvatar != null) 'ownerAvatar': ownerAvatar,
        if (pitch != null) 'pitch': pitch,
        'status': status,
        if (createdAt != null) 'createdAt': createdAt,
      };
}

class ProfessorModel {
  final String id;
  final String name;
  final String email;
  final String university;
  final String? faculty;
  final String title;
  final String bio;
  final String? avatar;
  final List<String> skills;
  final bool verified;
  final double rating;
  final int videoCount;
  final List<ProfessorVideo> videos;
  final List<ProfessorReview> reviews;
  final List<ProfessorQuestion> questions;

  const ProfessorModel({
    required this.id,
    required this.name,
    required this.email,
    required this.university,
    this.faculty,
    required this.title,
    required this.bio,
    this.avatar,
    required this.skills,
    required this.verified,
    this.rating = 5.0,
    this.videoCount = 0,
    this.videos = const [],
    this.reviews = const [],
    this.questions = const [],
  });

  factory ProfessorModel.fromJson(Map<String, dynamic> j) {
    final rawVideos = j['videos'];
    final List<ProfessorVideo> videoList = [];
    if (rawVideos is List) {
      for (final v in rawVideos) {
        if (v is Map<String, dynamic>) videoList.add(ProfessorVideo.fromJson(v));
      }
    }

    final rawReviews = j['reviews'];
    final List<ProfessorReview> reviewList = [];
    if (rawReviews is List) {
      for (final r in rawReviews) {
        if (r is Map<String, dynamic>) reviewList.add(ProfessorReview.fromJson(r));
      }
    }

    final rawQuestions = j['questions'];
    final List<ProfessorQuestion> questionList = [];
    if (rawQuestions is List) {
      for (final q in rawQuestions) {
        if (q is Map<String, dynamic>) questionList.add(ProfessorQuestion.fromJson(q));
      }
    }

    List<String> skillsList = [];
    if (j['skills'] is List) {
      skillsList = (j['skills'] as List<dynamic>).map((s) => s.toString()).toList();
    } else if (j['skills'] is String && (j['skills'] as String).isNotEmpty) {
      skillsList = (j['skills'] as String).split(',').map((s) => s.trim()).toList();
    }

    return ProfessorModel(
      id: j['id']?.toString() ?? '',
      name: (j['name'] ?? 'Professor')?.toString() ?? 'Professor',
      email: (j['email'] ?? '')?.toString() ?? '',
      university: (j['university'] ?? j['university_name'] ?? 'Sri Lankan University')?.toString() ?? 'Sri Lankan University',
      faculty: j['faculty']?.toString(),
      title: (j['title'] ?? 'Senior Lecturer')?.toString() ?? 'Senior Lecturer',
      bio: (j['bio'] ?? 'Lecturer and researcher on UniYO.')?.toString() ?? 'Lecturer and researcher on UniYO.',
      avatar: (j['avatar'] ?? j['avatar_base64'] ?? j['avatarBase64'])?.toString(),
      skills: skillsList,
      verified: j['verified'] == true,
      rating: (j['rating'] as num?)?.toDouble() ?? 5.0,
      videoCount: (j['videoCount'] as num?)?.toInt() ?? videoList.length,
      videos: videoList,
      reviews: reviewList,
      questions: questionList,
    );
  }
}

// ─── Jobs & Internships ───────────────────────────────────────────────────────

class JobApplicant {
  final String id;
  final String studentId;
  final String fullName;
  final String email;
  final String phone;
  final String university;
  final String degree;
  final String? faculty;
  final String? gpa;
  final String experience;
  final String? cvUrl;
  final String status; // 'pending' | 'shortlisted' | 'interview' | 'accepted' | 'rejected'
  final String createdAt;

  const JobApplicant({
    required this.id,
    required this.studentId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.university,
    required this.degree,
    this.faculty,
    this.gpa,
    required this.experience,
    this.cvUrl,
    this.status = 'pending',
    required this.createdAt,
  });

  factory JobApplicant.fromJson(Map<String, dynamic> j) => JobApplicant(
        id: j['id']?.toString() ?? '',
        studentId: (j['studentId'] ?? j['student_id'] ?? j['userId'])?.toString() ?? '',
        fullName: (j['fullName'] ?? j['full_name'] ?? j['name'] ?? 'Applicant')?.toString() ?? 'Applicant',
        email: (j['email'] ?? '')?.toString() ?? '',
        phone: (j['phone'] ?? '')?.toString() ?? '',
        university: (j['university'] ?? j['university_name'] ?? '')?.toString() ?? '',
        degree: (j['degree'] ?? '')?.toString() ?? '',
        faculty: j['faculty']?.toString(),
        gpa: j['gpa']?.toString(),
        experience: (j['experience'] ?? '')?.toString() ?? '',
        cvUrl: (j['cvUrl'] ?? j['cv_url'] ?? j['cvBase64'])?.toString(),
        status: (j['status'] ?? 'pending')?.toString() ?? 'pending',
        createdAt: (j['createdAt'] ?? j['created_at'] ?? '')?.toString() ?? '',
      );
}

class InternshipModel {
  final String id;
  final String ownerId;
  final String title;
  final String company;
  final String location;
  final String stipend;
  final String type; // 'Full-time' | 'Internship' | 'Part-time' | 'Contract'
  final String description;
  final String createdAt;
  final List<JobApplicant> applicants;

  const InternshipModel({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.company,
    required this.location,
    required this.stipend,
    required this.type,
    required this.description,
    required this.createdAt,
    this.applicants = const [],
  });

  factory InternshipModel.fromJson(Map<String, dynamic> j) {
    final rawApps = j['applicants'];
    final List<JobApplicant> appList = [];
    if (rawApps is List) {
      for (final a in rawApps) {
        if (a is Map<String, dynamic>) appList.add(JobApplicant.fromJson(a));
      }
    }

    return InternshipModel(
      id: j['id']?.toString() ?? '',
      ownerId: (j['ownerId'] ?? j['owner_id'])?.toString() ?? '',
      title: (j['title'] ?? 'Job Opening')?.toString() ?? 'Job Opening',
      company: (j['company'] ?? 'Verified Enterprise')?.toString() ?? 'Verified Enterprise',
      location: (j['location'] ?? 'Colombo')?.toString() ?? 'Colombo',
      stipend: (j['stipend'] ?? 'Negotiable')?.toString() ?? 'Negotiable',
      type: (j['type'] ?? 'Full-time')?.toString() ?? 'Full-time',
      description: (j['description'] ?? '')?.toString() ?? '',
      createdAt: (j['createdAt'] ?? j['created_at'] ?? '')?.toString() ?? '',
      applicants: appList,
    );
  }
}

// ─── Investments & Pitching ───────────────────────────────────────────────────

class InvestmentMeeting {
  final String id;
  final String date;
  final String time;
  final String? link;
  final String? notes;

  const InvestmentMeeting({
    required this.id,
    required this.date,
    required this.time,
    this.link,
    this.notes,
  });

  factory InvestmentMeeting.fromJson(Map<String, dynamic> j) => InvestmentMeeting(
        id: j['id']?.toString() ?? '',
        date: (j['date'] ?? '')?.toString() ?? '',
        time: (j['time'] ?? '')?.toString() ?? '',
        link: j['link']?.toString(),
        notes: j['notes']?.toString(),
      );
}

class InvestmentModel {
  final String id;
  final String projectId;
  final String projectTitle;
  final String studentLead;
  final String investorId;
  final String investorName;
  final String targetAmount;
  final String status; // 'pending' | 'approved' | 'rejected'
  final String? aiSummary;
  final String createdAt;
  final List<InvestmentMeeting> meetings;

  const InvestmentModel({
    required this.id,
    required this.projectId,
    required this.projectTitle,
    required this.studentLead,
    required this.investorId,
    required this.investorName,
    required this.targetAmount,
    required this.status,
    this.aiSummary,
    required this.createdAt,
    this.meetings = const [],
  });

  factory InvestmentModel.fromJson(Map<String, dynamic> j) {
    final rawMeetings = j['meetings'];
    final List<InvestmentMeeting> meetingList = [];
    if (rawMeetings is List) {
      for (final m in rawMeetings) {
        if (m is Map<String, dynamic>) meetingList.add(InvestmentMeeting.fromJson(m));
      }
    }

    return InvestmentModel(
      id: j['id']?.toString() ?? '',
      projectId: (j['projectId'] ?? j['project_id'])?.toString() ?? '',
      projectTitle: (j['projectTitle'] ?? j['project_title'] ?? 'Student Project')?.toString() ?? 'Student Project',
      studentLead: (j['studentLead'] ?? j['student_lead'] ?? 'Student Team')?.toString() ?? 'Student Team',
      investorId: (j['investorId'] ?? j['investor_id'])?.toString() ?? '',
      investorName: (j['investorName'] ?? j['investor_name'] ?? 'Investor')?.toString() ?? 'Investor',
      targetAmount: (j['targetAmount'] ?? j['target_amount'] ?? 'LKR 1,000,000')?.toString() ?? 'LKR 1,000,000',
      status: (j['status'] ?? 'pending')?.toString() ?? 'pending',
      aiSummary: (j['aiSummary'] ?? j['ai_summary'])?.toString(),
      createdAt: (j['createdAt'] ?? j['created_at'] ?? '')?.toString() ?? '',
      meetings: meetingList,
    );
  }

  String? get meetingSlot => meetings.isNotEmpty ? '${meetings.first.date} ${meetings.first.time}' : null;
}

// ─── Notifications ────────────────────────────────────────────────────────────

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String? type;
  final bool isRead;
  final String createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    this.type,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> j) => NotificationModel(
        id: j['id']?.toString() ?? '',
        title: (j['title'] ?? 'Notification')?.toString() ?? 'Notification',
        message: (j['message'] ?? j['body'] ?? '')?.toString() ?? '',
        type: j['type']?.toString(),
        isRead: j['isRead'] == true || j['read'] == true,
        createdAt: (j['createdAt'] ?? j['created_at'] ?? '')?.toString() ?? '',
      );
}

// ─── Admin Verification Queue ─────────────────────────────────────────────────

class VerificationQueueItem {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String? studentId;
  final String university;
  final String role;
  final String? faculty;
  final String? degree;
  final String? company;
  final String? bio;
  final String? avatarBase64;
  final String? status;

  const VerificationQueueItem({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    this.studentId,
    required this.university,
    required this.role,
    this.faculty,
    this.degree,
    this.company,
    this.bio,
    this.avatarBase64,
    this.status = 'pending',
  });

  factory VerificationQueueItem.fromJson(Map<String, dynamic> j) => VerificationQueueItem(
        id: j['id']?.toString() ?? '',
        userId: (j['userId'] ?? j['user_id'] ?? '')?.toString() ?? '',
        name: (j['name'] ?? 'User')?.toString() ?? 'User',
        email: (j['email'] ?? '')?.toString() ?? '',
        studentId: (j['studentId'] ?? j['student_id'])?.toString(),
        university: (j['university'] ?? j['university_name'] ?? 'Sri Lankan University')?.toString() ?? 'Sri Lankan University',
        role: (j['role'] ?? 'student')?.toString() ?? 'student',
        faculty: j['faculty']?.toString(),
        degree: j['degree']?.toString(),
        company: j['company']?.toString(),
        bio: j['bio']?.toString(),
        avatarBase64: (j['avatarBase64'] ?? j['avatar_base64'] ?? j['avatar'])?.toString(),
        status: (j['status'] ?? 'pending')?.toString() ?? 'pending',
      );
}