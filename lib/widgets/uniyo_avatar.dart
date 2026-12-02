// lib/widgets/uniyo_avatar.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class UniYoAvatar extends StatelessWidget {
  final String? avatarUrl;
  final String name;
  final double radius;
  final bool showOnlineIndicator;

  const UniYoAvatar({
    super.key,
    this.avatarUrl,
    required this.name,
    this.radius = 20,
    this.showOnlineIndicator = false,
  });

  Uint8List? _tryDecodeBase64(String raw) {
    try {
      if (raw.contains('base64,')) {
        final b64 = raw.split('base64,').last.trim();
        return base64Decode(b64);
      }
      if (!raw.startsWith('http') && !raw.startsWith('<svg') && raw.length > 50) {
        return base64Decode(raw);
      }
    } catch (_) {}
    return null;
  }

  String _getInitials(String str) {
    final parts = str.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Color _getGradientColor(String str) {
    final colors = [
      const Color(0xFF0A66C2),
      const Color(0xFF2563EB),
      const Color(0xFF4F46E5),
      const Color(0xFF7C3AED),
      const Color(0xFF0D9488),
      const Color(0xFF0284C7),
    ];
    final hash = str.codeUnits.fold(0, (prev, elem) => prev + elem);
    return colors[hash % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final double diameter = radius * 2;
    final base64Bytes = avatarUrl != null ? _tryDecodeBase64(avatarUrl!) : null;
    final isNetwork = avatarUrl != null && avatarUrl!.startsWith('http');

    Widget imageContent;

    if (base64Bytes != null) {
      imageContent = Image.memory(
        base64Bytes,
        fit: BoxFit.cover,
        width: diameter,
        height: diameter,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    } else if (isNetwork) {
      imageContent = Image.network(
        avatarUrl!,
        fit: BoxFit.cover,
        width: diameter,
        height: diameter,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    } else {
      imageContent = _fallback();
    }

    final avatarCircle = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          shape: BoxShape.circle,
        ),
        child: imageContent,
      ),
    );

    if (!showOnlineIndicator) return avatarCircle;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatarCircle,
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            width: radius * 0.55,
            height: radius * 0.55,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _fallback() {
    final color = _getGradientColor(name);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          _getInitials(name),
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: radius * 0.75,
          ),
        ),
      ),
    );
  }
}
