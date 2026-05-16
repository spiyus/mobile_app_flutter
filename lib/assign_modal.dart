import 'package:flutter/material.dart';
import 'api_service.dart';

class AssignModal extends StatefulWidget {
  final String complaintId;
  final VoidCallback onAssigned;

  const AssignModal({super.key, required this.complaintId, required this.onAssigned});

  @override
  State<AssignModal> createState() => _AssignModalState();
}

class _AssignModalState extends State<AssignModal> {
  List<dynamic> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    final users = await ApiService.getServiceUsers();
    if (mounted) {
      setState(() {
        _users = users;
        _isLoading = false;
      });
    }
  }

  Future<void> _assignUser(String userId) async {
    setState(() => _isLoading = true);
    final success = await ApiService.assignComplaint(widget.complaintId, userId);
    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        Navigator.pop(context);
        widget.onAssigned();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Complaint assigned successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to assign complaint')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Assign Complaint',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
          else if (_users.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('No Service Users found')))
          else
            Expanded(
              child: ListView.separated(
                itemCount: _users.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final user = _users[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFF1F5F9),
                      child: Text(
                        (user['name'] ?? 'U')[0].toString().toUpperCase(),
                        style: const TextStyle(color: Color(0xFF475569)),
                      ),
                    ),
                    title: Text(user['name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(user['mobile'] ?? user['email'] ?? ''),
                    trailing: OutlinedButton(
                      onPressed: () => _assignUser(user['_id']),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2563EB),
                        side: const BorderSide(color: Color(0xFF2563EB)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      child: const Text('Assign'),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
