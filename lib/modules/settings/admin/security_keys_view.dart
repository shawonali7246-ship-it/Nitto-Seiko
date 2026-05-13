// security_keys_view.dart  (UPDATED: now shows company keys, not per-user keys)
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SecurityKeysView extends StatelessWidget {
  const SecurityKeysView({super.key});

  Future<void> _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Key copied')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final stream = FirebaseFirestore.instance.collection('companies').orderBy('name').snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Company Security Keys'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }

          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No companies yet.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, i) {
              final docSnap = docs[i];
              final d = docSnap.data();

              final companyName = (d['name'] ?? '').toString().trim();
              final companyActive = d['active'] == true;

              final key = (d['securityKey'] ?? '').toString().trim();
              final keyStatus = (d['securityKeyStatus'] ?? 'active').toString().trim().toLowerCase();

              return ListTile(
                title: Text(companyName.isEmpty ? docSnap.id : companyName),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Company active: $companyActive • Key status: $keyStatus'),
                    const SizedBox(height: 6),
                    Text(
                      key.isEmpty ? '(no key set)' : key,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.copy),
                  tooltip: 'Copy key',
                  onPressed: key.isEmpty ? null : () => _copy(context, key),
                ),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}