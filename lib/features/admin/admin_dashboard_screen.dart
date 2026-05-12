import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/message_model.dart';
import '../../models/user_model.dart';
import '../../core/theme/app_theme.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings, size: 22, color: AppColors.pink),
            SizedBox(width: 8),
            Text('Admin Panel', style: TextStyle(color: AppColors.textPrimary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.textPrimary),
            onPressed: () => context.go('/auth/login'),
            tooltip: 'Exit Admin',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.pink,
          labelColor: AppColors.pink,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard), text: 'Overview'),
            Tab(icon: Icon(Icons.payment), text: 'Transactions'),
            Tab(icon: Icon(Icons.people), text: 'Users'),
            Tab(icon: Icon(Icons.report), text: 'Reports'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _OverviewTab(db: _db),
          _TransactionsTab(db: _db),
          _UsersTab(db: _db),
          _ReportsTab(db: _db),
        ],
      ),
    );
  }
}

// ─── Overview Tab ────────────────────────────────────────────────────────────

class _OverviewTab extends StatelessWidget {
  final FirebaseFirestore db;
  const _OverviewTab({required this.db});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _StreamStatCard(
                icon: Icons.people,
                color: AppColors.pink,
                label: 'Total Users',
                stream: db.collection('users').snapshots().map((s) => s.size),
              ),
              _StreamStatCard(
                icon: Icons.handyman,
                color: AppColors.amber,
                label: 'Craftsmen',
                stream: db
                    .collection('users')
                    .where('role', isEqualTo: 'craftsman')
                    .snapshots()
                    .map((s) => s.size),
              ),
              _StreamStatCard(
                icon: Icons.post_add,
                color: AppColors.blue,
                label: 'Active Posts',
                stream: db
                    .collection('posts')
                    .snapshots()
                    .map((s) => s.size),
              ),
              _StreamStatCard(
                icon: Icons.payment,
                color: AppColors.green,
                label: 'Transactions',
                stream: db
                    .collection('transactions')
                    .snapshots()
                    .map((s) => s.size),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Card(
            color: AppColors.surface1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  StreamBuilder<QuerySnapshot>(
                    stream: db
                        .collection('transactions')
                        .orderBy('createdAt', descending: true)
                        .limit(5)
                        .snapshots(),
                    builder: (context, snapshot) {
                      final docs = snapshot.data?.docs ?? [];
                      if (docs.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('No transactions yet',
                                style: TextStyle(color: AppColors.textSecondary)),
                          ),
                        );
                      }
                      return Column(
                        children: docs.map((d) {
                          final tx = TransactionModel.fromMap(
                              d.data() as Map<String, dynamic>, d.id);
                          return ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: _txColor(tx.status)
                                  .withValues(alpha: 0.15),
                              child: Icon(
                                _txIcon(tx.status),
                                size: 14,
                                color: _txColor(tx.status),
                              ),
                            ),
                            title: Text(
                              '${tx.customerName} → ${tx.craftsmanName}',
                              style: const TextStyle(
                                  fontSize: 13, color: AppColors.textPrimary),
                            ),
                            subtitle: Text(tx.description,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary)),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'GHS ${tx.amount.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: _txColor(tx.status),
                                  ),
                                ),
                                Text(
                                  tx.status.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: _txColor(tx.status),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _txColor(String status) {
    switch (status) {
      case 'completed': return AppColors.green;
      case 'disputed': return AppColors.red;
      case 'refunded': return Colors.orange;
      default: return AppColors.textSecondary;
    }
  }

  IconData _txIcon(String status) {
    switch (status) {
      case 'completed': return Icons.check_circle;
      case 'disputed': return Icons.warning;
      case 'refunded': return Icons.undo;
      default: return Icons.pending;
    }
  }
}

// ─── Transactions Tab ────────────────────────────────────────────────────────

class _TransactionsTab extends StatefulWidget {
  final FirebaseFirestore db;
  const _TransactionsTab({required this.db});

  @override
  State<_TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends State<_TransactionsTab> {
  String _filterStatus = 'all';

  @override
  Widget build(BuildContext context) {
    Query query = widget.db
        .collection('transactions')
        .orderBy('createdAt', descending: true);

    if (_filterStatus != 'all') {
      query = query.where('status', isEqualTo: _filterStatus);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['all', 'pending', 'completed', 'disputed', 'refunded']
                  .map((s) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(s[0].toUpperCase() + s.substring(1)),
                          selected: _filterStatus == s,
                          onSelected: (_) => setState(() => _filterStatus = s),
                          selectedColor: AppColors.pink.withValues(alpha: 0.15),
                          checkmarkColor: AppColors.pink,
                          labelStyle: TextStyle(
                            color: _filterStatus == s
                                ? AppColors.pink
                                : AppColors.textSecondary,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: query.snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator(color: AppColors.pink));
              }
              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return const Center(
                  child: Text('No transactions found',
                      style: TextStyle(color: AppColors.textSecondary)),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final tx = TransactionModel.fromMap(
                    docs[index].data() as Map<String, dynamic>,
                    docs[index].id,
                  );
                  return _TransactionCard(
                    transaction: tx,
                    onAction: (action) => _handleTransactionAction(tx, action),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _handleTransactionAction(
      TransactionModel tx, String action) async {
    String newStatus;
    switch (action) {
      case 'approve': newStatus = 'completed'; break;
      case 'dispute': newStatus = 'disputed'; break;
      case 'refund': newStatus = 'refunded'; break;
      default: return;
    }

    final note = await _getAdminNote(action);

    await widget.db.collection('transactions').doc(tx.id).update({
      'status': newStatus,
      'adminNote': note,
      'adminReviewed': true,
      'completedAt': action == 'approve' ? Timestamp.now() : null,
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Transaction ${action}d successfully'),
          backgroundColor: AppColors.green,
        ),
      );
    }
  }

  Future<String?> _getAdminNote(String action) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface1,
        title: Text('Admin Note for $action',
            style: const TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(hintText: 'Optional note...'),
          maxLines: 2,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Skip')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.pink),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  final void Function(String) onAction;

  const _TransactionCard({required this.transaction, required this.onAction});

  @override
  Widget build(BuildContext context) {
    final tx = transaction;
    final statusColor = tx.status == 'completed'
        ? AppColors.green
        : tx.status == 'disputed'
            ? AppColors.red
            : tx.status == 'refunded'
                ? Colors.orange
                : AppColors.textSecondary;

    return Card(
      color: AppColors.surface1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tx.description,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Text('${tx.customerName} → ${tx.craftsmanName}',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('GHS ${tx.amount.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppColors.textPrimary)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(tx.status.toUpperCase(),
                          style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ],
            ),

            if (tx.adminNote != null && tx.adminNote!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('Admin note: ${tx.adminNote}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary)),
              ),
            ],

            if (tx.status == 'pending') ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => onAction('approve'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.green,
                        side: const BorderSide(color: AppColors.green),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text('Approve',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => onAction('dispute'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.red,
                        side: const BorderSide(color: AppColors.red),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text('Dispute',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => onAction('refund'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orange,
                        side: const BorderSide(color: Colors.orange),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text('Refund',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Users Tab ───────────────────────────────────────────────────────────────

class _UsersTab extends StatefulWidget {
  final FirebaseFirestore db;
  const _UsersTab({required this.db});

  @override
  State<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<_UsersTab> {
  String _roleFilter = 'all';

  @override
  Widget build(BuildContext context) {
    Query query = widget.db.collection('users');
    if (_roleFilter != 'all') {
      query = query.where('role', isEqualTo: _roleFilter);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: ['all', 'customer', 'craftsman'].map((r) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(r[0].toUpperCase() + r.substring(1)),
                selected: _roleFilter == r,
                onSelected: (_) => setState(() => _roleFilter = r),
                selectedColor: AppColors.pink.withValues(alpha: 0.15),
                checkmarkColor: AppColors.pink,
              ),
            )).toList(),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: query.snapshots(),
            builder: (context, snapshot) {
              final docs = snapshot.data?.docs ?? [];
              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: docs.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: AppColors.border),
                itemBuilder: (context, index) {
                  final user = UserModel.fromMap(
                      docs[index].data() as Map<String, dynamic>);
                  return ListTile(
                    tileColor: AppColors.surface1,
                    leading: CircleAvatar(
                      backgroundColor: user.role == 'craftsman'
                          ? AppColors.amber.withValues(alpha: 0.15)
                          : AppColors.pink.withValues(alpha: 0.15),
                      backgroundImage:
                          (user.photoUrl != null && user.photoUrl!.isNotEmpty)
                              ? NetworkImage(user.photoUrl!)
                              : null,
                      child: user.photoUrl == null || user.photoUrl!.isEmpty
                          ? Text(
                              user.name.substring(0, 1).toUpperCase(),
                              style: TextStyle(
                                color: user.role == 'craftsman'
                                    ? AppColors.amber
                                    : AppColors.pink,
                              ),
                            )
                          : null,
                    ),
                    title: Text(user.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                    subtitle: Text(
                      '${user.email} • ${user.location?.city ?? 'No location'}',
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: AppColors.textSecondary),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: (user.role == 'craftsman'
                                    ? AppColors.amber
                                    : AppColors.pink)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            user.role.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: user.role == 'craftsman'
                                  ? AppColors.amber
                                  : AppColors.pink,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          color: AppColors.surface2,
                          onSelected: (v) => _handleUserAction(user, v),
                          itemBuilder: (ctx) => [
                            const PopupMenuItem(
                                value: 'verify',
                                child: Text('Verify User',
                                    style: TextStyle(
                                        color: AppColors.textPrimary))),
                            const PopupMenuItem(
                                value: 'suspend',
                                child: Text('Suspend User',
                                    style: TextStyle(
                                        color: AppColors.textPrimary))),
                            const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete User',
                                    style: TextStyle(color: Colors.red))),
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
    );
  }

  Future<void> _handleUserAction(UserModel user, String action) async {
    switch (action) {
      case 'verify':
        await widget.db
            .collection('users')
            .doc(user.uid)
            .update({'isVerified': true});
        break;
      case 'suspend':
        await widget.db
            .collection('users')
            .doc(user.uid)
            .update({'isActive': false});
        break;
      case 'delete':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.surface1,
            title: const Text('Delete User',
                style: TextStyle(color: AppColors.textPrimary)),
            content: Text('Delete ${user.name}? This cannot be undone.',
                style: const TextStyle(color: AppColors.textSecondary)),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style:
                    ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (confirm == true) {
          await widget.db.collection('users').doc(user.uid).delete();
        }
        break;
    }
  }
}

// ─── Reports Tab ─────────────────────────────────────────────────────────────

class _ReportsTab extends StatelessWidget {
  final FirebaseFirestore db;
  const _ReportsTab({required this.db});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: db
          .collection('reports')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline,
                    size: 64, color: AppColors.green),
                SizedBox(height: 12),
                Text('No Reports',
                    style: TextStyle(
                        fontSize: 18, color: AppColors.textPrimary)),
                Text('All clear!',
                    style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return Card(
              color: AppColors.surface1,
              child: ListTile(
                leading:
                    const Icon(Icons.flag, color: Colors.red),
                title: Text(data['reason'] ?? 'Report',
                    style:
                        const TextStyle(color: AppColors.textPrimary)),
                subtitle: Text(data['description'] ?? '',
                    style:
                        const TextStyle(color: AppColors.textSecondary)),
                trailing: ElevatedButton(
                  onPressed: () => _resolveReport(context, docs[index].id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    minimumSize: const Size(80, 32),
                  ),
                  child: const Text('Resolve',
                      style: TextStyle(fontSize: 12)),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _resolveReport(BuildContext context, String id) async {
    await db.collection('reports').doc(id).update({'resolved': true});
    await db.collection('reports').doc(id).delete();
  }
}

// ─── Helper widgets ──────────────────────────────────────────────────────────

class _StreamStatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final Stream<int> stream;

  const _StreamStatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.stream,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            StreamBuilder<int>(
              stream: stream,
              builder: (context, snap) => Text(
                '${snap.data ?? 0}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}