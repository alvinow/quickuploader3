class SessionInfo {
  final String id;
  final String userId;
  final String? userEmail;
  final String userAgent;
  final String ipAddress;
  final String? browser;
  final String? os;
  final String? device;
  final String? location;
  final bool isActive;
  final bool isRemembered;
  final DateTime lastActivity;
  final DateTime createdAt;

  SessionInfo({
    required this.id,
    required this.userId,
    this.userEmail,
    required this.userAgent,
    required this.ipAddress,
    this.browser,
    this.os,
    this.device,
    this.location,
    required this.isActive,
    required this.isRemembered,
    required this.lastActivity,
    required this.createdAt,
  });

  factory SessionInfo.fromJson(Map<String, dynamic> json) {
    return SessionInfo(
      id: json['_id'],
      userId: json['userId'],
      userEmail: json['userEmail'],
      userAgent: json['userAgent'],
      ipAddress: json['ipAddress'],
      browser: json['browser'],
      os: json['os'],
      device: json['device'],
      location: json['location'],
      isActive: json['isActive'],
      isRemembered: json['isRemembered'],
      lastActivity: DateTime.parse(json['lastActivity']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  String get deviceTypeIcon {
    switch (device?.toLowerCase()) {
      case 'mobile':
        return '📱';
      case 'tablet':
        return '📊';
      default:
        return '💻';
    }
  }

  String get browserIcon {
    switch (browser?.toLowerCase()) {
      case 'chrome':
        return '🌐';
      case 'firefox':
        return '🦊';
      case 'safari':
        return '🧭';
      case 'edge':
        return '🔷';
      default:
        return '🌍';
    }
  }

  String get lastActivityFormatted {
    final now = DateTime.now();
    final difference = now.difference(lastActivity);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  String get createdAtFormatted {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year} ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  String get displayName => userEmail ?? 'User $userId';
}