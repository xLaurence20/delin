import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TechnicianDashboard extends StatelessWidget {
  const TechnicianDashboard({super.key});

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
          'Technician Dashboard',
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
      body: const RequestList(),
    );
  }
}

class RequestList extends StatelessWidget {
  const RequestList({super.key});

  static const Color primaryAmber = Color(0xFFFFB300);
  static const Color darkText = Color(0xFF212529);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('service_requests')
          .orderBy('requestedAt', descending: true)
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
              'No service requests.',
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
            final status = data['status'] ?? 'pending';
            final equipmentName = data['equipmentName'] ?? 'Unknown';
            final issue = data['issue'] ?? 'No description';

            // Determine status color and label
            Color statusColor;
            String statusLabel;
            switch (status) {
              case 'pending':
                statusColor = Colors.orange;
                statusLabel = 'PENDING';
                break;
              case 'accepted':
                statusColor = Colors.blue;
                statusLabel = 'ACCEPTED';
                break;
              case 'rejected':
                statusColor = Colors.red;
                statusLabel = 'REJECTED';
                break;
              case 'done':
                statusColor = Colors.green;
                statusLabel = 'DONE';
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
                  equipmentName,
                  style: const TextStyle(
                    color: darkText,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      'Issue: $issue',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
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
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (status == 'pending') ...[
                      IconButton(
                        icon: const Icon(Icons.check_circle, color: Colors.green),
                        tooltip: 'Accept Request',
                        onPressed: () async {
                          await doc.reference.update({'status': 'accepted'});
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Request accepted successfully'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.cancel, color: Colors.red),
                        tooltip: 'Reject Request',
                        onPressed: () async {
                          await doc.reference.update({'status': 'rejected'});
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Request rejected'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                    if (status == 'accepted')
                      IconButton(
                        icon: const Icon(Icons.done_all, color: Colors.blue),
                        tooltip: 'Mark as Done',
                        onPressed: () async {
                          await doc.reference.update({'status': 'done'});
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Repair marked as done'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                      ),
                    if (status == 'done' || status == 'rejected')
                      const Icon(Icons.lock, color: Colors.grey, size: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}