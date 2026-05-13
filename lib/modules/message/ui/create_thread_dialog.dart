import 'package:flutter/material.dart';
import '../data/messages_service.dart';

const kPrimaryBlue = Color(0xFF1976D2);
const kBorder = Color(0xFFE6E8EE);

class CreateThreadDialog extends StatefulWidget {
  const CreateThreadDialog({super.key});

  @override
  State<CreateThreadDialog> createState() => _CreateThreadDialogState();
}

class _CreateThreadDialogState extends State<CreateThreadDialog> {
  final _title = TextEditingController();
  final _first = TextEditingController();
  final _image = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _first.dispose();
    _image.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Create New Chat',
                      textAlign: TextAlign.start, // was center
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: _busy ? null : () => Navigator.pop(context, false),
                  ),
                ],
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  _label('Chat Title'),
                  _box(
                    TextField(
                      controller: _title,
                      decoration: const InputDecoration(
                        hintText: 'Enter chat title...',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              _label('First Message', hint: 'Paste links and image URLs directly'),
              _box(TextField(
                controller: _first,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText:
                  'Type your first message here. You can paste image URLs and links directly...',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              )),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  _label('Image URL (Optional)'),
                  _box(
                    TextField(
                      controller: _image,
                      decoration: const InputDecoration(
                        hintText: 'https://example.com/image.jpg',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: _busy
                      ? null
                      : () async {
                    final t = _title.text.trim();
                    final c = _first.text.trim();
                    if (t.isEmpty || c.isEmpty) return;
                    setState(() => _busy = true);
                    try {
                      await MessagesService().createThreadAndFirstMessage(
                        threadTitle: t,
                        messageTitle: null,
                        messageContent: c,
                        imageUrl:
                        _image.text.trim().isEmpty ? null : _image.text.trim(),
                        linkUrl: null,
                      );
                      if (!mounted) return;
                      Navigator.pop(context, true);
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  },
                  child: _busy
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                      : const Text('Create Chat'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String t, {String? hint}) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t,
            style:
            const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
        if (hint != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.link, size: 14, color: Colors.black45),
              const SizedBox(width: 6),
              Text(hint,
                  style:
                  const TextStyle(color: Colors.black45, fontSize: 12)),
            ],
          ),
        ]
      ],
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