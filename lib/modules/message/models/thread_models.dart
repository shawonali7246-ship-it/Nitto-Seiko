import 'package:cloud_firestore/cloud_firestore.dart';

/// -----------------------------
/// Thread model
/// /threads/{threadId}
/// -----------------------------
class Thread {
  final String id;                 // doc id
  final String title;              // required
  final String createdBy;          // uid
  final DateTime? createdAt;       // server timestamp at creation
  final DateTime? lastMessageAt;   // server timestamp of last message
  final bool isArchived;           // default false

  const Thread({
    required this.id,
    required this.title,
    required this.createdBy,
    this.createdAt,
    this.lastMessageAt,
    this.isArchived = false,
  });

  /// Factory from raw Firestore map
  factory Thread.fromMap(String id, Map<String, dynamic> d) {
    return Thread(
      id: id,
      title: (d['title'] ?? '').toString(),
      createdBy: (d['createdBy'] ?? '').toString(),
      createdAt: (d['createdAt'] is Timestamp) ? (d['createdAt'] as Timestamp).toDate() : null,
      lastMessageAt: (d['lastMessageAt'] is Timestamp) ? (d['lastMessageAt'] as Timestamp).toDate() : null,
      isArchived: d['isArchived'] == true,
    );
  }

  /// Factory from DocumentSnapshot
  factory Thread.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    return Thread.fromMap(doc.id, d);
  }

  /// Serialization for writes
  Map<String, dynamic> toMap() => {
    'title': title,
    'createdBy': createdBy,
    'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
    'lastMessageAt': lastMessageAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(lastMessageAt!),
    'isArchived': isArchived,
  };

  Thread copyWith({
    String? id,
    String? title,
    String? createdBy,
    DateTime? createdAt,
    DateTime? lastMessageAt,
    bool? isArchived,
  }) {
    return Thread(
      id: id ?? this.id,
      title: title ?? this.title,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  @override
  String toString() => 'Thread(id: $id, title: $title, archived: $isArchived)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Thread &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              title == other.title &&
              createdBy == other.createdBy &&
              isArchived == other.isArchived &&
              createdAt == other.createdAt &&
              lastMessageAt == other.lastMessageAt;

  @override
  int get hashCode =>
      id.hashCode ^ title.hashCode ^ createdBy.hashCode ^ isArchived.hashCode ^ createdAt.hashCode ^ lastMessageAt.hashCode;

  /// Optional: strongly typed collection reference with converter
  static CollectionReference<Thread> ref(FirebaseFirestore db) {
    return db
        .collection('threads')
        .withConverter<Thread>(
      fromFirestore: (snap, _) => Thread.fromDoc(snap),
      toFirestore: (thread, _) => thread.toMap(),
    );
  }
}

/// -----------------------------
/// Message model
/// /threads/{threadId}/messages/{messageId}
/// -----------------------------
class Message {
  final String id;             // doc id
  final String? title;         // optional subtitle
  final String content;        // required
  final String createdBy;      // uid
  final DateTime? createdAt;   // server timestamp at creation
  final String? imageUrl;      // optional
  final String? linkUrl;       // optional
  final bool active;           // default true
  const Message({
    required this.id,
    this.title,
    required this.content,
    required this.createdBy,
    this.createdAt,
    this.imageUrl,
    this.linkUrl,
    this.active = true,
  });

  factory Message.fromMap(String id, Map<String, dynamic> d) {
    return Message(
      id: id,
      title: d['title'] as String?,
      content: (d['content'] ?? '').toString(),
      createdBy: (d['createdBy'] ?? '').toString(),
      createdAt: (d['createdAt'] is Timestamp) ? (d['createdAt'] as Timestamp).toDate() : null,
      imageUrl: d['imageUrl'] as String?,
      linkUrl: d['linkUrl'] as String?,
      active: d['active'] != false,
    );
  }

  factory Message.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    return Message.fromMap(doc.id, d);
  }

  Map<String, dynamic> toMap() => {
    if (title != null) 'title': title,
    'content': content,
    'createdBy': createdBy,
    'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
    if (imageUrl != null) 'imageUrl': imageUrl,
    if (linkUrl != null) 'linkUrl': linkUrl,
    'active': active,
  };

  Message copyWith({
    String? id,
    String? title,
    String? content,
    String? createdBy,
    DateTime? createdAt,
    String? imageUrl,
    String? linkUrl,
    bool? active,
  }) {
    return Message(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      imageUrl: imageUrl ?? this.imageUrl,
      linkUrl: linkUrl ?? this.linkUrl,
      active: active ?? this.active,
    );
  }

  @override
  String toString() => 'Message(id: $id, active: $active)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Message &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              title == other.title &&
              content == other.content &&
              createdBy == other.createdBy &&
              createdAt == other.createdAt &&
              imageUrl == other.imageUrl &&
              linkUrl == other.linkUrl &&
              active == other.active;

  @override
  int get hashCode =>
      id.hashCode ^ (title ?? '').hashCode ^ content.hashCode ^ createdBy.hashCode ^ createdAt.hashCode ^ (imageUrl ?? '').hashCode ^ (linkUrl ?? '').hashCode ^ active.hashCode;

  /// Optional: strongly typed subcollection reference with converter
  static CollectionReference<Message> refForThread(
      FirebaseFirestore db,
      String threadId,
      ) {
    return db
        .collection('threads')
        .doc(threadId)
        .collection('messages')
        .withConverter<Message>(
      fromFirestore: (snap, _) => Message.fromDoc(snap),
      toFirestore: (msg, _) => msg.toMap(),
    );
  }
}
