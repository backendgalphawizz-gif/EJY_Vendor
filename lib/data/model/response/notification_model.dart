class NotificationModel {
  final int? totalSize;
  final String? limit;
  final String? offset;
  final List<NotificationItem> notifications;

  NotificationModel({
    required this.totalSize,
    required this.limit,
    required this.offset,
    required this.notifications,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final items = <NotificationItem>[];
    final raw = json['notifications'] ?? json['data'];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          items.add(
            NotificationItem.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return NotificationModel(
      totalSize: _parseInt(json['total_size']),
      limit: json['limit']?.toString(),
      offset: json['offset']?.toString(),
      notifications: items,
    );
  }
}

class NotificationCountModel {
  final int count;

  NotificationCountModel({required this.count});

  factory NotificationCountModel.fromJson(dynamic json) {
    if (json is num) {
      return NotificationCountModel(count: json.toInt());
    }
    if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      if (map['data'] is Map) {
        return NotificationCountModel.fromJson(map['data']);
      }
      return NotificationCountModel(
        count: _parseInt(map['count'] ??
                map['notification_count'] ??
                map['unread_count'] ??
                map['total']) ??
            0,
      );
    }
    return NotificationCountModel(count: 0);
  }
}

class NotificationItem {
  final int? id;
  final String? title;
  final String? description;
  final String? image;
  final String? createdAt;
  final int? isSeen;
  final String? sentBy;

  NotificationItem({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.createdAt,
    required this.isSeen,
    required this.sentBy,
  });

  bool get isUnread => isSeen == null || isSeen == 0;

  String get plainDescription {
    final text = description?.trim() ?? '';
    if (text.isEmpty) return '';
    return text
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  NotificationItem copyWith({int? isSeen}) {
    return NotificationItem(
      id: id,
      title: title,
      description: description,
      image: image,
      createdAt: createdAt,
      isSeen: isSeen ?? this.isSeen,
      sentBy: sentBy,
    );
  }

  String? resolveImageUrl(String? notificationImageBase) {
    final path = image?.trim();
    if (path == null || path.isEmpty || path == 'null') return null;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    if (notificationImageBase == null || notificationImageBase.isEmpty) {
      return path;
    }
    final cleanBase = notificationImageBase.endsWith('/')
        ? notificationImageBase.substring(0, notificationImageBase.length - 1)
        : notificationImageBase;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$cleanBase/$cleanPath';
  }

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final seenRaw = json['is_seen'] ?? json['seen'];
    final status = _parseInt(json['status']);
    final notificationCount = _parseInt(json['notification_count']);

    int? isSeen;
    if (seenRaw != null) {
      isSeen = _parseInt(seenRaw);
    } else if (status != null) {
      isSeen = status == 1 ? 1 : 0;
    } else if (notificationCount != null) {
      isSeen = notificationCount > 0 ? 0 : 1;
    }

    return NotificationItem(
      id: _parseInt(json['id']),
      title: _parseString(json['title']),
      description: _parseString(json['description'] ?? json['body']),
      image: _parseString(json['image']),
      createdAt: _parseString(json['created_at']),
      isSeen: isSeen,
      sentBy: _parseString(json['sent_by']),
    );
  }
}

int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.round();
  return int.tryParse(value.toString().split('.').first);
}

String? _parseString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  if (text.isEmpty || text == 'null') return null;
  return text;
}
