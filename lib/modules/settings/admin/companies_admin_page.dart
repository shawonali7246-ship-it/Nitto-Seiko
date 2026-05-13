import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CompaniesAdminPage extends StatelessWidget {
  const CompaniesAdminPage({super.key});

  String _generateCompanyKey({int length = 24}) {
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rand = Random.secure();
    return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  Future<void> _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Copied')),
      );
    }
  }

  Future<void> _createCompany(BuildContext context, String name) async {
    final key = _generateCompanyKey();

    await FirebaseFirestore.instance.collection('companies').add({
      'name': name.trim(),
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),

      // one key per company
      'securityKey': key,
      'securityKeyStatus': 'active', // active | inactive
      'securityKeyCreatedAt': FieldValue.serverTimestamp(),
      'securityKeyRotatedAt': null,
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Company created (key generated)')),
      );
    }
  }

  Future<void> _generateKeyIfMissing(BuildContext context, String companyId) async {
    final newKey = _generateCompanyKey();

    await FirebaseFirestore.instance.collection('companies').doc(companyId).set({
      'securityKey': newKey,
      'securityKeyStatus': 'active',
      'securityKeyCreatedAt': FieldValue.serverTimestamp(),
      'securityKeyRotatedAt': null,
    }, SetOptions(merge: true));

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Key generated')),
      );
    }
  }

  Future<void> _rotateCompanyKey(BuildContext context, String companyId) async {
    final newKey = _generateCompanyKey();

    await FirebaseFirestore.instance.collection('companies').doc(companyId).set({
      'securityKey': newKey,
      'securityKeyStatus': 'active',
      'securityKeyRotatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Key regenerated')),
      );
    }
  }

  Future<void> _setKeyStatus(BuildContext context, String companyId, String status) async {
    await FirebaseFirestore.instance.collection('companies').doc(companyId).set({
      'securityKeyStatus': status, // active | inactive
    }, SetOptions(merge: true));

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Key status set to $status')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final nameCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Companies (Admin)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(children: [
              Expanded(
                child: TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'New company name',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) return;
                  await _createCompany(context, name);
                  nameCtrl.clear();
                },
                child: const Text('Add'),
              ),
            ]),
            const SizedBox(height: 16),

            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('companies')
                    .orderBy('name')
                    .snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snap.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(child: Text('No companies yet.'));
                  }

                  return ListView.separated(
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final d = docs[i];
                      final data = d.data();

                      final companyName = (data['name'] ?? '').toString();
                      final active = data['active'] == true;

                      final key = (data['securityKey'] ?? '').toString().trim();
                      final keyStatus = (data['securityKeyStatus'] ?? 'active')
                          .toString()
                          .trim()
                          .toLowerCase();

                      final hasKey = key.isNotEmpty;
                      final isKeyActive = keyStatus == 'active';

                      return ListTile(
                        title: Text(companyName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Company active: $active'),
                            const SizedBox(height: 4),
                            Text('Key status: $keyStatus'),
                            const SizedBox(height: 6),
                            Text(
                              hasKey ? key : '(no key yet)',
                              style: const TextStyle(fontFamily: 'monospace'),
                            ),
                          ],
                        ),
                        isThreeLine: true,
                        trailing: Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Switch(
                              value: active,
                              onChanged: (val) {
                                FirebaseFirestore.instance
                                    .collection('companies')
                                    .doc(d.id)
                                    .set({'active': val}, SetOptions(merge: true));
                              },
                            ),

                            // Copy only if key exists
                            IconButton(
                              tooltip: 'Copy key',
                              icon: const Icon(Icons.copy),
                              onPressed: hasKey ? () => _copy(context, key) : null,
                            ),

                            // Key actions
                            PopupMenuButton<String>(
                              tooltip: 'Key actions',
                              onSelected: (v) async {
                                if (v == 'generate') {
                                  await _generateKeyIfMissing(context, d.id);
                                } else if (v == 'rotate') {
                                  await _rotateCompanyKey(context, d.id);
                                } else if (v == 'deactivate') {
                                  await _setKeyStatus(context, d.id, 'inactive');
                                } else if (v == 'activate') {
                                  await _setKeyStatus(context, d.id, 'active');
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'generate',
                                  enabled: !hasKey,
                                  child: const Text('Generate key'),
                                ),
                                PopupMenuItem(
                                  value: 'rotate',
                                  enabled: hasKey,
                                  child: const Text('Regenerate key'),
                                ),
                                PopupMenuItem(
                                  value: isKeyActive ? 'deactivate' : 'activate',
                                  enabled: hasKey,
                                  child: Text(isKeyActive ? 'Deactivate key' : 'Activate key'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}