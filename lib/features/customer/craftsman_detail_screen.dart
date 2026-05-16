import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/services/providers.dart';
import '../../core/services/supabase_service.dart';
import '../../models/user_model.dart';

class CraftsmanDetailScreen extends ConsumerStatefulWidget {
  final String craftsmanId;
  const CraftsmanDetailScreen({super.key, required this.craftsmanId});

  @override
  ConsumerState<CraftsmanDetailScreen> createState() => _CraftsmanDetailScreenState();
}

class _CraftsmanDetailScreenState extends ConsumerState<CraftsmanDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  UserModel? _craftsman;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadCraftsman();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCraftsman() async {
    final row = await supabase
        .from('users')
        .select()
        .eq('id', widget.craftsmanId)
        .maybeSingle();
    if (mounted) {
      setState(() {
        _craftsman =
            row != null ? UserModel.fromMap(row) : null;
        _loading = false;
      });
    }
  }

  Future<void> _startChat() async {
    final currentUser = ref.read(authServiceProvider).currentUser;
    if (currentUser == null || _craftsman == null) return;

    final chatService = ref.read(chatServiceProvider);
    try {
      final chatId = await chatService.getOrCreateChat(
        currentUserId: currentUser.id,
        otherUserId: _craftsman!.uid,
        otherUserName: _craftsman!.name,
        otherUserPhoto: _craftsman!.photoUrl,
      );

      if (mounted) {
        context.push(
            '/chat/$chatId?name=${Uri.encodeComponent(_craftsman!.name)}&recipientId=${_craftsman!.uid}');

      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not start chat: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_craftsman == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Not Found')),
        body: const Center(child: Text('Craftsman not found.')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: const Color(0xFF1E3A5F),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeader(),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFFFF6B35),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              tabs: const [
                Tab(text: 'About'),
                Tab(text: 'Portfolio'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _AboutTab(craftsman: _craftsman!),
            _PortfolioTab(craftsmanId: widget.craftsmanId),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, -4))
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: _startChat,
          icon: const Icon(Icons.chat_rounded),
          label: Text('Message ${_craftsman!.name.split(' ').first}'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF6B35),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A5F), Color(0xFF2D5986)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 80, 20, 16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white24,
              backgroundImage: _craftsman!.photoUrl != null
                  ? CachedNetworkImageProvider(_craftsman!.photoUrl!)
                  : null,
              child: _craftsman!.photoUrl == null
                  ? Text(
                      _craftsman!.name.isNotEmpty
                          ? _craftsman!.name[0].toUpperCase()
                          : 'C',
                      style: const TextStyle(
                          fontSize: 30,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_craftsman!.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  if (_craftsman!.craftType != null)
                    Text(_craftsman!.craftType!,
                        style: const TextStyle(
                            color: Color(0xFFFF6B35),
                            fontSize: 14,
                            fontWeight: FontWeight.w500)),
                  if (_craftsman!.location != null)
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 14, color: Colors.white60),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _craftsman!.location!.address,
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _StatChip(
                        icon: Icons.star_rounded,
                        value: _craftsman!.rating?.toStringAsFixed(1) ?? '—',
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 8),
                      _StatChip(
                        icon: Icons.check_circle_rounded,
                        value: '${_craftsman!.completedJobs ?? 0} jobs',
                        color: const Color(0xFF4ECDC4),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;
  const _StatChip(
      {required this.icon, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(value,
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }
}

class _AboutTab extends StatelessWidget {
  final UserModel craftsman;
  const _AboutTab({required this.craftsman});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (craftsman.bio != null && craftsman.bio!.isNotEmpty) ...[
          _SectionCard(
            title: 'About',
            child: Text(craftsman.bio!,
                style: const TextStyle(height: 1.6, color: Colors.black87)),
          ),
          const SizedBox(height: 12),
        ],
        _SectionCard(
          title: 'Details',
          child: Column(
            children: [
              if (craftsman.craftType != null)
                _DetailRow(
                    icon: Icons.construction,
                    label: 'Craft',
                    value: craftsman.craftType!),
              if (craftsman.hourlyRate != null)
                _DetailRow(
                    icon: Icons.attach_money,
                    label: 'Rate',
                    value: 'GHS ${craftsman.hourlyRate!.toStringAsFixed(2)}/hr'),
              if (craftsman.location != null)
                _DetailRow(
                    icon: Icons.location_on,
                    label: 'Location',
                    value: craftsman.location!.address),
              _DetailRow(
                  icon: Icons.verified,
                  label: 'Status',
                  value:
                      craftsman.isAvailable == true ? 'Available' : 'Busy'),
            ],
          ),
        ),
        if (craftsman.skills != null && craftsman.skills!.isNotEmpty) ...[
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Skills',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: craftsman.skills!
                  .map((s) => Chip(
                        label: Text(s,
                            style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF1E3A5F))),
                        backgroundColor:
                            const Color(0xFF1E3A5F).withValues(alpha: 0.1),
                        side: BorderSide.none,
                        padding: EdgeInsets.zero,
                      ))
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF1E3A5F)),
          const SizedBox(width: 12),
          Text('$label: ',
              style:
                  const TextStyle(color: Colors.grey, fontSize: 14)),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 14))),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF1E3A5F))),
          const Divider(height: 20),
          child,
        ],
      ),
    );
  }
}

class _PortfolioTab extends StatefulWidget {
  final String craftsmanId;
  const _PortfolioTab({required this.craftsmanId});

  @override
  State<_PortfolioTab> createState() => _PortfolioTabState();
}

class _PortfolioTabState extends State<_PortfolioTab> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await supabase
        .from('portfolio')
        .select()
        .eq('craftsman_id', widget.craftsmanId)
        .order('created_at', ascending: false);
    if (mounted) setState(() { _items = List<Map<String, dynamic>>.from(rows); _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_items.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.photo_library_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text('No portfolio items yet',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: _items.length,
          itemBuilder: (context, index) {
            final data = _items[index];
            final isVideo = data['type'] == 'video';
            final url = data['url'] as String? ?? '';
            final title = data['title'] as String? ?? '';

            return GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => Dialog(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isVideo && url.isNotEmpty)
                          CachedNetworkImage(imageUrl: url),
                        if (title.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                      ],
                    ),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 2))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12)),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (!isVideo && url.isNotEmpty)
                              CachedNetworkImage(
                                imageUrl: url,
                                fit: BoxFit.cover,
                                placeholder: (_, _) => Container(
                                    color: Colors.grey[200],
                                    child: const Center(
                                        child:
                                            CircularProgressIndicator())),
                                errorWidget: (_, _, _) => Container(
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.broken_image,
                                        color: Colors.grey)),
                              )
                            else
                              Container(
                                color: Colors.grey[900],
                                child: const Center(
                                  child: Icon(Icons.play_circle_fill_rounded,
                                      size: 48, color: Colors.white),
                                ),
                              ),
                            if (isVideo)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Icon(Icons.videocam,
                                      size: 14, color: Colors.white),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (title.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 12),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
  }
}
