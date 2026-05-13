import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/controller/auth_controller.dart';
import '../data/messages_service.dart';
import '../models/thread_models.dart';

const kPrimaryBlue = Color(0xFF1976D2);
const kBG = Color(0xFFF6F7FB);
const kHeaderBar = Color(0xFF0B0B1C);   // dark title bar
const kPanel = Colors.white;            // image panel
const kBorder = Color(0xFFE6E8EE);

class ThreadDetailPage extends StatefulWidget {
  final Thread thread;
  const ThreadDetailPage({super.key, required this.thread});

  @override
  State<ThreadDetailPage> createState() => _ThreadDetailPageState();
}

class _ThreadDetailPageState extends State<ThreadDetailPage> {
  final _service = MessagesService();
  final _auth = AuthController();

  final _msgCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _service.markThreadRead(widget.thread.id);
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final threadId = widget.thread.id;

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: false, // left align
        title: Text(
          widget.thread.title,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Message>>(
              stream: _service.watchMessages(threadId),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snap.data!;
                if (items.isNotEmpty) _service.markThreadRead(threadId);

                if (items.isEmpty) {
                  return const Center(child: Text('No messages yet.'));
                }

                return StreamBuilder<String?>(
                  stream: _auth.currentUserRoleStream(),
                  builder: (context, roleSnap) {
                    final isAdmin = (roleSnap.data == 'admin');
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
                      itemCount: items.length,
                      itemBuilder: (_, i) => _MessageRow(
                        child: _AnnouncementBubble(
                          threadId: threadId,
                          m: items[i],
                          isAdmin: isAdmin,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Admin composer
          StreamBuilder<String?>(
            stream: _auth.currentUserRoleStream(),
            builder: (context, roleSnap) {
              final isAdmin = (roleSnap.data == 'admin');
              if (!isAdmin) return const SizedBox.shrink();

              return _Composer(
                imageCtrl: _imageCtrl,
                messageCtrl: _msgCtrl,
                onSend: () async {
                  final text = _msgCtrl.text.trim();
                  final image = _imageCtrl.text.trim();
                  if (text.isEmpty && image.isEmpty) return; // nothing to send
                  await _service.postMessage(
                    threadId: threadId,
                    content: text,
                    imageUrl: image.isEmpty ? null : image,
                  );
                  // Cloud Function will notify all users
                  _msgCtrl.clear();
                  _imageCtrl.clear();
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Layout row with avatar on the left
class _MessageRow extends StatelessWidget {
  final Widget child;
  const _MessageRow({required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFFE0E3EA),
            child: Icon(Icons.person, color: Colors.black45),
          ),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Bubble with conditional text/image + aligned edit/delete (no 3-dots)
class _AnnouncementBubble extends StatelessWidget {
  final String threadId;
  final Message m;
  final bool isAdmin;
  const _AnnouncementBubble({
    required this.threadId,
    required this.m,
    required this.isAdmin,
  });

  bool get _hasImage => (m.imageUrl ?? '').trim().isNotEmpty;
  // Removed title usage; we only care about content visibility
  bool get _hasContent => (m.content).trim().isNotEmpty;
  String get _headerText => m.content.trim();

  @override
  Widget build(BuildContext context) {
    final hasImage = _hasImage;
    final hasText = _hasContent;
    if (!hasImage && !hasText) return const SizedBox.shrink();

    return Column(
      children: [
        Stack(
          children: [
            // Content
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasText)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: kBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Text(
                      _headerText,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),

                if (hasText && hasImage) const SizedBox(height: 6),
                if (hasImage)
                  Container(
                    decoration: BoxDecoration(
                      color: kPanel,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(14),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          m.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _imgError(),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // Aligned action icons (top-right)
            if (isAdmin)
              Positioned(
                top: 6,
                right: 6,
                child: Row(
                  children: [
                    _ActionIcon(
                      icon: Icons.edit_outlined,
                      onTap: () async {
                        final result = await showDialog<_EditResult>(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => EditMessageDialog(
                            initialContent: m.content,
                            initialImageUrl: m.imageUrl ?? '',
                          ),
                        );
                        if (result != null) {
                          final updates = _buildUpdateMap(
                            content: result.content,
                            imageUrl: result.imageUrl,
                          );
                          await FirebaseFirestore.instance
                              .collection('threads')
                              .doc(threadId)
                              .collection('messages')
                              .doc(m.id)
                              .update(updates);
                        }
                      },
                    ),
                    const SizedBox(width: 6),
                    _ActionIcon(
                      icon: Icons.delete_outline,
                      onTap: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => const ConfirmDeleteDialog(),
                        );
                        if (ok == true) {
                          await FirebaseFirestore.instance
                              .collection('threads')
                              .doc(threadId)
                              .collection('messages')
                              .doc(m.id)
                              .update({
                            'active': false,
                            'deletedAt': FieldValue.serverTimestamp(),
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.center,
          child: Text(
            _fmt(m.createdAt),
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Map<String, dynamic> _buildUpdateMap({
    required String content,
    required String imageUrl,
  }) {
    // Only content + optional image; title is removed.
    final map = <String, dynamic>{
      'content': content, // may be empty if image-only is intended
      'updatedAt': FieldValue.serverTimestamp(),
      'title': FieldValue.delete(), // always remove title if it exists
    };
    if (imageUrl.trim().isEmpty) {
      map['imageUrl'] = FieldValue.delete();
    } else {
      map['imageUrl'] = imageUrl.trim();
    }
    return map;
  }

  Widget _imgError() => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xFFECEEF3),
      borderRadius: BorderRadius.circular(8),
    ),
    child: const Center(
      child: Icon(Icons.broken_image, size: 36, color: Colors.black38),
    ),
  );

  String _fmt(DateTime? dt) {
    if (dt == null) return '';
    final y = dt.year.toString().padLeft(4, '0');
    final m2 = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$m2/$d/$y at $hh:$mm';
  }
}

/// Small square icon with subtle bg for top-right actions
class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _ActionIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.18),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 36,
          height: 32,
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  final TextEditingController imageCtrl;
  final TextEditingController messageCtrl;
  final VoidCallback onSend;

  const _Composer({
    required this.imageCtrl,
    required this.messageCtrl,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kBG,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image URL
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Text('Image URL (Optional)',
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: Colors.black54)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: kBorder),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: imageCtrl,
                decoration: const InputDecoration(
                  hintText: 'https://example.com/image.jpg',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),

          // Message + send
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: kBorder),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: messageCtrl,
                      minLines: 1,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Type your message...',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 44,
                  width: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: kPrimaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: onSend,
                    child: const Icon(Icons.send, size: 20, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 0, 0, 12),
            child: Text(
              'Paste links directly in your message',
              style: TextStyle(color: Colors.black45, fontSize: 12),
            ),
          )
        ],
      ),
    );
  }
}

/// ===== Custom dialogs (match your CreateThreadDialog style) =====

class EditMessageDialog extends StatefulWidget {
  final String initialContent;
  final String initialImageUrl;
  const EditMessageDialog({
    super.key,
    required this.initialContent,
    required this.initialImageUrl,
  });

  @override
  State<EditMessageDialog> createState() => _EditMessageDialogState();
}

class _EditMessageDialogState extends State<EditMessageDialog> {
  late final TextEditingController _content =
  TextEditingController(text: widget.initialContent);
  late final TextEditingController _image =
  TextEditingController(text: widget.initialImageUrl);
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header (left title + close)
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Edit Message',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: _busy ? null : () => Navigator.pop(context, null),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              _label('Message'),
              _box(TextField(
                controller: _content,
                minLines: 2,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'Type your announcement...',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              )),
              const SizedBox(height: 10),

              _label('Image URL (Optional)'),
              _box(TextField(
                controller: _image,
                decoration: const InputDecoration(
                  hintText: 'https://example.com/image.jpg',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              )),

              const SizedBox(height: 14),
              Row(
                children: [
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: kPrimaryBlue,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _busy
                        ? null
                        : () async {
                      final c = _content.text.trim();
                      final i = _image.text.trim();

                      // allow text-only, image-only, or both; but not empty-everything
                      if (c.isEmpty && i.isEmpty) return;

                      setState(() => _busy = true);
                      final result = _EditResult(content: c, imageUrl: i);
                      setState(() => _busy = false);
                      if (context.mounted) Navigator.pop(context, result);
                    },
                    child: _busy
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                        : const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    ),
  );

  Widget _box(Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: kBorder),
      borderRadius: BorderRadius.circular(8),
    ),
    child: child,
  );
}

class ConfirmDeleteDialog extends StatefulWidget {
  const ConfirmDeleteDialog({super.key});

  @override
  State<ConfirmDeleteDialog> createState() => _ConfirmDeleteDialogState();
}

class _ConfirmDeleteDialogState extends State<ConfirmDeleteDialog> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Delete Message',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: _busy ? null : () => Navigator.pop(context, false),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('This will hide the message for everyone.'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  TextButton(
                    onPressed: _busy ? null : () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _busy
                        ? null
                        : () async {
                      setState(() => _busy = true);
                      setState(() => _busy = false);
                      if (context.mounted) Navigator.pop(context, true);
                    },
                    child: _busy
                        ? const SizedBox(
                      height: 18, width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                        : const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Value object returned from Edit dialog
class _EditResult {
  final String content;
  final String imageUrl;
  _EditResult({required this.content, required this.imageUrl});
}