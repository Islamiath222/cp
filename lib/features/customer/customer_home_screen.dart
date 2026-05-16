import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/providers.dart';
import '../../models/post_model.dart';
import '../../models/user_model.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/post_card.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  LocationData? _userLocation;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
  final user = ref.read(currentUserProvider).asData?.value;
  if (user?.locationName != null) {
    setState(() => _userLocation = LocationData(
          latitude: 0.0,
          longitude: 0.0,
          address: user!.locationName ?? '',
          city: user.locationName ?? '',
          country: '',
        ));
  } else {
    try {
      final position = await ref
          .read(locationServiceProvider)
          .getCurrentPosition();
      if (mounted) {
        setState(() => _userLocation = LocationData(
              latitude: position.latitude,
              longitude: position.longitude,
              address: '',
              city: '',
              country: '',
            ));
      }
    } catch (e) {
      // location not available
    }
  }
}

String? _selectedCraft;

final List<String> _crafts = [
  'All',
  'Carpenter',
  'Electrician',
  'Plumber',
  'Painter',
  'Mason',
  'Welder',
  'Tiler',
  'AC Technician',
  'Mechanic',
  'Tailor',
  'Photographer',
  'Interior Designer',
  'Hairstylist',
  'Seamstress',
  'Other',
];


  @override
  Widget build(BuildContext context) {
    final postService = ref.read(postServiceProvider);
    final user = ref.watch(currentUserProvider).asData?.value;

    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              color: Colors.white,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${user?.name.split(' ').first ?? 'User'} 👋',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (_userLocation != null)
                              Row(
                                children: [
                                  const Icon(Icons.location_on,
                                      size: 14, color: AppColors.surface1),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      _userLocation!.city.isNotEmpty
                                          ? _userLocation!.city
                                          : _userLocation!.address,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.go('/customer/profile'),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.pink.withValues(alpha: 0.1),
                          backgroundImage: user?.photoUrl != null
                              ? CachedNetworkImageProvider(user!.photoUrl ?? "")
                              : null,
                          child: user?.photoUrl == null
                              ? Text(
                                  user?.name.substring(0, 1).toUpperCase() ?? 'U',
                                  style: const TextStyle(
                                    color: AppColors.pink,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Search bar
                  GestureDetector(
                    onTap: () {/* TODO: search */},
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.black.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Search for craftsmen...',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Craft filter chips
            SizedBox(
              height: 50,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _crafts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final craft = _crafts[index];
                  final isSelected = (craft == 'All' && _selectedCraft == null) ||
                      craft == _selectedCraft;
                  return GestureDetector(
                    onTap: () => setState(() =>
                        _selectedCraft = craft == 'All' ? null : craft),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.pink : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.pink
                              : AppColors.border,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          craft,
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Posts feed
            Expanded(
              child: StreamBuilder<List<PostModel>>(
                stream: postService.getPosts(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline,
                              size: 48, color: AppColors.surface1),
                          const SizedBox(height: 12),
                          Text('Error: ${snapshot.error}'),
                          TextButton(
                            onPressed: () => setState(() {}),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  final posts = snapshot.data ?? [];

                  if (posts.isEmpty) {
                    return _EmptyFeed(
                      location: _userLocation,
                      onLocationTap: _loadLocation,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: _loadLocation,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: posts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return PostCard(
                          post: posts[index],
                          currentUserId: user?.uid ?? '',
                          onCraftsmanTap: () =>
                              context.push('/craftsman/${posts[index].craftsmanId}'),
                          onMessageTap: () async {
                            final uid = user?.uid ?? '';
                            if (uid.isEmpty) return;
                            final post = posts[index];
                            final chatId = await ref
                                .read(chatServiceProvider)
                                .getOrCreateChat(
                                  currentUserId: uid,
                                  otherUserId: post.craftsmanId,
                                  otherUserName: post.craftsmanName,
                                );
                            if (!context.mounted) return;
                            context.push(
                              '/chat/$chatId?name=${Uri.encodeComponent(post.craftsmanName)}&recipientId=${post.craftsmanId}',
                            );
                          },
                        );
                      },
                    ),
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

class _EmptyFeed extends StatelessWidget {
  final LocationData? location;
  final VoidCallback onLocationTap;

  const _EmptyFeed({this.location, required this.onLocationTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.handyman_outlined, size: 72, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            const Text(
              'No craftsmen found nearby',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              location == null
                  ? 'Enable location to find craftsmen near you'
                  : 'No craftsmen have posted in your area yet',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.surface1),
            ),
            const SizedBox(height: 24),
            if (location == null)
              ElevatedButton.icon(
                onPressed: onLocationTap,
                icon: const Icon(Icons.my_location),
                label: const Text('Enable Location'),
              ),
          ],
        ),
      ),
    );
  }
}
