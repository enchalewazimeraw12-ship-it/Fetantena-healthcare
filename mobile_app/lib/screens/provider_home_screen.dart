import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';

class ProviderHomeScreen extends StatelessWidget {
  const ProviderHomeScreen({super.key, required this.session});

  final AuthSession session;

  Future<void> _logout(BuildContext context) async {
    await AuthService().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final professional = session.professional;
    final status = professional?['verification_status']?.toString() ?? '';
    final verified = status.toLowerCase() == 'verified';
    final role = session.user['role']?.toString() ?? 'provider';
    final roleLabel = role[0].toUpperCase() + role.substring(1);

    return Scaffold(
      appBar: AppBar(
        title: Text('$roleLabel Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: verified
                      ? const Color(0xFFCCFBF1)
                      : const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(
                      verified
                          ? Icons.verified_rounded
                          : Icons.hourglass_top_rounded,
                      color: verified
                          ? const Color(0xFF0D9488)
                          : const Color(0xFFC2410C),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        verified
                            ? 'Verified Account'
                            : 'Pending Admin Verification',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CircleAvatar(
                        radius: 30,
                        backgroundColor: Color(0xFFCCFBF1),
                        child: Icon(
                          Icons.person_outline,
                          size: 34,
                          color: Color(0xFF0D9488),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _ProfileRow(
                        label: 'Full name',
                        value: session.user['full_name']?.toString() ?? '-',
                      ),
                      _ProfileRow(
                        label: 'Specialty',
                        value: professional?['specialty']?.toString() ?? '-',
                      ),
                      _ProfileRow(
                        label: 'License number',
                        value:
                            professional?['license_number']?.toString() ?? '-',
                      ),
                      _ProfileRow(
                        label: 'Sub-city',
                        value: session.user['sub_city']?.toString() ?? '-',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
