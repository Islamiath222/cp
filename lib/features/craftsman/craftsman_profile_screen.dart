import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/services/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';

class CraftsmanProfileScreen extends ConsumerWidget {
  const CraftsmanProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.asData?.value;

    if (user == null) {
      return const Scaffold(
          backgroundColor: AppColors.black,
          body: Center(child: CircularProgressIndicator(color: AppColors.pink)));
    }

    return Scaffold(
      backgroundColor: AppColors.black,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.surface1,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeader(user),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit, color: AppColors.pink),
                onPressed: () => context.push('/edit-profile'),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StatsRow(user: user),
                  const SizedBox(height: 16),

                  _Card(
                    title: 'Professional Details',
                    child: Column(
                      children: [
                        _InfoRow(
                            icon: Icons.location_on_outlined,
                            label: 'Location',
                            value: user.locationName ?? 'Not set'),
                        _InfoRow(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: user.email),
                        _InfoRow(
                            icon: Icons.star_outline,
                            label: 'Rating',
                            value: user.ratingAverage.toStringAsFixed(1)),
                        _InfoRow(
                            icon: Icons.reviews_outlined,
                            label: 'Reviews',
                            value: '${user.ratingCount}'),
                      ],
                    ),
                  ),

                  if (user.services.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _Card(
                      title: 'Services',
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: user.services
                            .map((s) => Chip(
                                  label: Text(s,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.pink)),
                                  backgroundColor:
                                      AppColors.pink.withValues(alpha: 0.1),
                                  side: BorderSide.none,
                                ))
                            .toList(),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => context.go('/craftsman/portfolio'),
                          icon: const Icon(Icons.work_rounded, size: 18),
                          label: const Text('Portfolio'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.surface1,
                            foregroundColor: AppColors.pink,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(color: AppColors.pink)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => context.push('/edit-profile'),
                          icon: const Icon(Icons.edit_rounded, size: 18),
                          label: const Text('Edit Profile'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.pink,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: AppColors.surface1,
                            title: const Text('Sign Out',
                                style:
                                    TextStyle(color: AppColors.textPrimary)),
                            content: const Text(
                                'Are you sure you want to sign out?',
                                style:
                                    TextStyle(color: AppColors.textSecondary)),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel')),
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Sign Out',
                                      style: TextStyle(color: Colors.red))),
                            ],
                          ),
                        );
                        if (confirm == true && context.mounted) {
                          await ref.read(authServiceProvider).signOut();
                          if (context.mounted) context.go('/auth/login');
                        }
                      },
                      icon: const Icon(Icons.logout, color: Colors.red),
                      label: const Text('Sign Out',
                          style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppUser user) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface1, AppColors.surface2],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          CircleAvatar(
            radius: 45,
            backgroundColor: AppColors.pinkSoft,
            backgroundImage: user.photoUrl != null && user.photoUrl!.isNotEmpty
                ? CachedNetworkImageProvider(user.photoUrl!)
                : null,
            child: user.photoUrl == null || user.photoUrl!.isEmpty
                ? Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'C',
                    style: const TextStyle(
                        fontSize: 36,
                        color: AppColors.pink,
                        fontWeight: FontWeight.bold),
                  )
                : null,
          ),
          const SizedBox(height: 10),
          Text(user.name,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          if (user.locationName != null)
            Text(user.locationName!,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 4),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.green.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('● Available',
                style: TextStyle(color: AppColors.green, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final AppUser user;
  const _StatsRow({required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(
          value: user.ratingAverage.toStringAsFixed(1),
          label: 'Rating',
          icon: Icons.star_rounded,
          color: Colors.amber,
        ),
        const SizedBox(width: 12),
        _StatCard(
          value: '${user.ratingCount}',
          label: 'Reviews',
          icon: Icons.reviews_rounded,
          color: AppColors.pink,
        ),
        const SizedBox(width: 12),
        _StatCard(
          value: '${user.services.length}',
          label: 'Services',
          icon: Icons.handyman_rounded,
          color: AppColors.green,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.value,
      required this.label,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface1,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.textPrimary)),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final Widget child;
  const _Card({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.pink)),
          const Divider(height: 20, color: AppColors.border),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.pink),
          const SizedBox(width: 12),
          Text('$label: ',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14)),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: AppColors.textPrimary))),
        ],
      ),
    );
  }
}