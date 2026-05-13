import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/thread_models.dart';

class MessagesService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// Threads list (not archived), newest first
  Stream<List<Thread>> watchThreads() {
    return _db
        .collection('threads')
        .where('isArchived', isEqualTo: false)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((q) => q.docs.map((d) => Thread.fromDoc(d)).toList());
  }

  /// Last read timestamp for current user in a given thread
  Stream<DateTime?> watchLastReadAt(String threadId) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    final docId = '${threadId}_$uid';
    return _db
        .collection('threadReads')
        .doc(docId)
        .snapshots()
        .map((d) => (d.data()?['lastReadAt'] as Timestamp?)?.toDate());
  }

  /// Mark a thread as read (now)
  Future<void> markThreadRead(String threadId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final docId = '${threadId}_$uid';
    await _db.collection('threadReads').doc(docId).set({
      'threadId': threadId,
      'userId': uid,
      'lastReadAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Create a new thread AND its first message atomically.
  Future<String> createThreadAndFirstMessage({
    required String threadTitle,
    String? messageTitle,
    required String messageContent,
    String? imageUrl,
    String? linkUrl,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Not signed in');

    final threadsRef = _db.collection('threads');
    final threadDoc = threadsRef.doc();

    final batch = _db.batch();

    batch.set(threadDoc, {
      'title': threadTitle,
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessageAt': FieldValue.serverTimestamp(),
      'isArchived': false,
    });

    final msgRef = threadDoc.collection('messages').doc();
    batch.set(msgRef, {
      if (messageTitle != null && messageTitle.trim().isNotEmpty) 'title': messageTitle.trim(),
      'content': messageContent.trim(),
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
      if (imageUrl != null && imageUrl.trim().isNotEmpty) 'imageUrl': imageUrl.trim(),
      if (linkUrl != null && linkUrl.trim().isNotEmpty) 'linkUrl': linkUrl.trim(),
      'active': true,
    });

    await batch.commit();
    return threadDoc.id;
  }

  /// Post a message into an existing thread
  Future<void> postMessage({
    required String threadId,
    String? title,
    required String content,
    String? imageUrl,
    String? linkUrl,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Not signed in');

    final threadRef = _db.collection('threads').doc(threadId);
    final msgRef = threadRef.collection('messages').doc();

    final batch = _db.batch();
    batch.set(msgRef, {
      if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
      'content': content.trim(),
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
      if (imageUrl != null && imageUrl.trim().isNotEmpty) 'imageUrl': imageUrl.trim(),
      if (linkUrl != null && linkUrl.trim().isNotEmpty) 'linkUrl': linkUrl.trim(),
      'active': true,
    });
    batch.set(threadRef, {'lastMessageAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    await batch.commit();
  }

  /// Watch messages in a thread (active only), oldest first
  Stream<List<Message>> watchMessages(String threadId) {
    return _db
        .collection('threads')
        .doc(threadId)
        .collection('messages')
        .where('active', isEqualTo: true)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((q) => q.docs.map((d) => Message.fromDoc(d)).toList());
  }
}
