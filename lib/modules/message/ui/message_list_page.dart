// message_view.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../data/messages_service.dart';
import '../models/thread_models.dart';
import '../../../core/controller/auth_controller.dart';
import 'create_thread_dialog.dart';
import 'thread_detail_page.dart';

const kPrimaryBlue = Color(0xFF1976D2);
const kBG = Color(0xFFF6F7FB);
const kCard = Colors.white;
const kBorder = Color(0xFFE6E8EE);

class MessageView extends StatelessWidget {
  const MessageView({super.key});

  @override
  Widget build(BuildContext context) {
    final service = MessagesService();
    final auth = AuthController();

    return Scaffold(
      backgroundColor: kBG,
      body: SafeArea(
        child: StreamBuilder<List<Thread>>(
          stream: service.watchThreads(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final threads = snap.data ?? const <Thread>[];
            if (threads.isEmpty) return const _EmptyState();

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
              itemCount: threads.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) => _ThreadCard(thread: threads[i]),
            );
          },
        ),
      ),

      // Admin-only FAB → opens “Create New Chat” modal
      floatingActionButton: StreamBuilder<String?>(
        stream: auth.currentUserRoleStream(),
        builder: (context, snap) {
          final isAdmin = (snap.data == 'admin');
          if (!isAdmin) return const SizedBox.shrink();
          return FloatingActionButton(
            backgroundColor: kPrimaryBlue,
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                barrierDismissible: false,
                builder: (_) => const CreateThreadDialog(),
              );
              if (ok == true && context.mounted) {
                // Cloud Function will fan out push notifications on new thread
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Chat created')),
                );
              }
            },
            child: const Icon(Icons.add, color: Colors.white),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('No messages yet.', style: TextStyle(color: Colors.black54)),
    );
  }
}

/// Rounded white card with title + one-line preview
class _ThreadCard extends StatelessWidget {
  const _ThreadCard({required this.thread});
  final Thread thread;

  @override
  Widget build(BuildContext context) {
    final service = MessagesService();

    final latestMsgStream = FirebaseFirestore.instance
        .collection('threads')
        .doc(thread.id)
        .collection('messages')
        .where('active', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots();

    return StreamBuilder<DateTime?>(
      stream: service.watchLastReadAt(thread.id),
      builder: (context, readSnap) {
        final lastRead = readSnap.data;
        final lastMsgAt = thread.lastMessageAt;
        final hasUnread =
        (lastMsgAt != null && (lastRead == null || lastMsgAt.isAfter(lastRead)));

        return InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ThreadDetailPage(thread: thread)),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: kPrimaryBlue.withOpacity(.12),
                    child: const Icon(Icons.campaign, size: 16, color: kPrimaryBlue),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: latestMsgStream,
                      builder: (context, snap) {
                        final latest = (snap.data?.docs.isNotEmpty ?? false)
                            ? Message.fromDoc(snap.data!.docs.first)
                            : null;
                        final preview = latest == null
                            ? ''
                            : [
                          if ((latest.title ?? '').trim().isNotEmpty)
                            latest.title!.trim(),
                          (latest.content).trim(),
                        ]
                            .where((t) => t.isNotEmpty)
                            .join(' – ');

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              thread.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight:
                                hasUnread ? FontWeight.w800 : FontWeight.w600,
                                fontSize: 15.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              preview,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.black54, fontSize: 13),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (hasUnread)
                    const CircleAvatar(radius: 5, backgroundColor: kPrimaryBlue),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}