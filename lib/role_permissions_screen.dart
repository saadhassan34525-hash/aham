import 'package:flutter/material.dart';

class RolePermissionsScreen extends StatelessWidget {
  const RolePermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Role Permissions')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildRoleCard('Admin', ['Full system access', 'Manage users', 'Configure settings']),
          _buildRoleCard('Teacher', ['View students', 'Create lessons', 'Grade assignments']),
          _buildRoleCard('Therapist', ['View student records', 'Create therapy plans']),
          _buildRoleCard('Parent', ['View child progress', 'Receive notifications']),
        ],
      ),
    );
  }

  Widget _buildRoleCard(String role, List<String> permissions) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(role, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: permissions.map((p) => Text('• $p')).toList(),
            ),
          ],
        ),
      ),
    );
  }
}