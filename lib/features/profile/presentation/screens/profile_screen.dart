
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../../features/cart/providers/cart_provider.dart';
import '../../../../features/guest/presentation/screens/guest_home_screen.dart';
import '../../../../features/notifications/providers/notification_provider.dart';
import '../../providers/profile_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.showAppBar = true,
  });

  final bool showAppBar;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileProvider>().loadProfile();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleEditProfile() async {
    final provider = context.read<ProfileProvider>();
    final currentName = provider.profile?['full_name'] as String? ?? '';

    _nameController.text = currentName;

    final formKey = GlobalKey<FormState>();

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Nama Lengkap'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: _nameController,
            autofocus: true,
            maxLength: 100,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama Lengkap',
              hintText: 'Masukkan nama lengkap',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final name = value?.trim() ?? '';

              if (name.isEmpty) {
                return 'Nama wajib diisi.';
              }

              if (name.length < 3) {
                return 'Nama minimal 3 karakter.';
              }

              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) {
                return;
              }

              Navigator.pop(
                dialogContext,
                _nameController.text.trim(),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (newName == null || !mounted) return;

    final success = await provider.updateName(newName);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Nama profil berhasil diperbarui.'
              : provider.errorMessage ?? 'Gagal memperbarui profil.',
        ),
      ),
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Apakah kamu yakin ingin logout dari Lapakin?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    // Simpan referensi Provider sebelum proses async
    final authProvider = context.read<AuthProvider>();
    final profileProvider = context.read<ProfileProvider>();
    final notificationProvider = context.read<NotificationProvider>();
    final cartProvider = context.read<CartProvider>();

    final success = await authProvider.logout();

    if (!mounted) return;

    if (success) {
      profileProvider.clearProfile();

      await notificationProvider.stopListening();

      if (!mounted) return;

      notificationProvider.clear();

      await cartProvider.loadGuestCart();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Berhasil logout.'),
        ),
      );

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const GuestHomeScreen(),
        ),
        (route) => false,
      );
    } else {
      final message = authProvider.errorMessage ?? 'Gagal logout.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
    }
  }

  // ============================================================
  // INFO CARD
  // ============================================================

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.background,
          child: Icon(
            icon,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();

    final body = SafeArea(
      child: RefreshIndicator(
        onRefresh: provider.loadProfile,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 16),

            const CircleAvatar(
              radius: 42,
              backgroundColor: AppColors.background,
              child: Icon(
                Icons.person_rounded,
                size: 48,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'Informasi Akun',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 24),

            if (provider.isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (provider.errorMessage != null)
              Column(
                children: [
                  Text(
                    provider.errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: provider.loadProfile,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              )
            else if (provider.profile != null) ...[
              _buildInfoCard(
                icon: Icons.person_outline,
                label: 'Nama Lengkap',
                value: provider.profile!['full_name'] as String,
              ),

              _buildInfoCard(
                icon: Icons.email_outlined,
                label: 'Email',
                value: provider.email ?? '-',
              ),

              _buildInfoCard(
                icon: Icons.badge_outlined,
                label: 'Jenis Akun',
                value: provider.profile!['role'] == 'seller'
                    ? 'Seller - Pemilik Warung'
                    : 'Buyer - Pembeli',
              ),

              const SizedBox(height: 8),

              FilledButton.icon(
                onPressed: _handleEditProfile,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Profil'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],

            const SizedBox(height: 24),

            OutlinedButton.icon(
              onPressed: _handleLogout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.cancelled,
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );

    if (!widget.showAppBar) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
      ),
      body: body,
    );
  }
}
