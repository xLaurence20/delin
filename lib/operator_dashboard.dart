import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class OperatorDashboard extends StatelessWidget {
  const OperatorDashboard({super.key});

  // Brand colors
  static const Color primaryAmber = Color(0xFFFFB300);
  static const Color darkText = Color(0xFF212529);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Operator Dashboard',
          style: TextStyle(
            color: darkText,
            fontSize: 24,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: darkText),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: const EquipmentListOperator(),
    );
  }
}

class EquipmentListOperator extends StatelessWidget {
  const EquipmentListOperator({super.key});

  static const Color primaryAmber = Color(0xFFFFB300);
  static const Color darkText = Color(0xFF212529);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('equipments')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Center(
            child: Text(
              'No equipment available.\nPlease check back later.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: docs.length,
          itemBuilder: (ctx, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final status = data['status'] ?? 'available';

            // Determine status color
            Color statusColor;
            String statusLabel;
            switch (status) {
              case 'available':
                statusColor = Colors.green;
                statusLabel = 'AVAILABLE';
                break;
              case 'in-use':
                statusColor = Colors.orange;
                statusLabel = 'IN USE';
                break;
              case 'broken':
              case 'under-repair':
                statusColor = Colors.red;
                statusLabel = status.toUpperCase();
                break;
              default:
                statusColor = Colors.grey;
                statusLabel = status.toUpperCase();
            }

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text(
                  data['name'] ?? 'Unnamed',
                  style: const TextStyle(
                    color: darkText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  data['description'] ?? '',
                  style: const TextStyle(color: Colors.grey),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Status chip
                    Chip(
                      label: Text(statusLabel),
                      backgroundColor: statusColor.withValues(alpha: 0.15),
                      labelStyle: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: statusColor, width: 1),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Borrow/Return button
                    IconButton(
                      icon: Icon(
                        status == 'available' ? Icons.play_arrow : Icons.stop,
                        color: status == 'available' ? Colors.green : Colors.orange,
                      ),
                      tooltip: status == 'available' ? 'Borrow' : 'Return',
                      onPressed: () async {
                        if (status == 'available') {
                          await doc.reference.update({'status': 'in-use'});
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Equipment borrowed successfully'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        } else if (status == 'in-use') {
                          await doc.reference.update({'status': 'available'});
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Equipment returned successfully'),
                                backgroundColor: Colors.orange,
                              ),
                            );
                          }
                        } else {
                          // broken or under-repair - cannot borrow
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Equipment not available for borrowing'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                    ),
                    // Request service button
                    IconButton(
                      icon: const Icon(Icons.report_problem, color: Colors.red),
                      tooltip: 'Request Service',
                      onPressed: () => _showRequestDialog(context, doc.id, data['name'] ?? ''),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showRequestDialog(BuildContext context, String equipmentId, String equipmentName) {
    final issueController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        title: const Text(
          'Request Service',
          style: TextStyle(color: darkText, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Equipment: $equipmentName',
              style: const TextStyle(color: darkText, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: issueController,
              style: const TextStyle(color: darkText),
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Issue Description',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: primaryAmber, width: 2),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(foregroundColor: Colors.grey),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final issue = issueController.text.trim();
              if (issue.isNotEmpty) {
                await FirebaseFirestore.instance.collection('service_requests').add({
                  'equipmentId': equipmentId,
                  'equipmentName': equipmentName,
                  'issue': issue,
                  'requestedBy': FirebaseAuth.instance.currentUser!.uid,
                  'requestedAt': FieldValue.serverTimestamp(),
                  'status': 'pending',
                });
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Service request submitted'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryAmber,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}