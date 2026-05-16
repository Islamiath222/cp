import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/message_model.dart';
import '../../models/user_model.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/app_theme.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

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
        children: const [
          _OverviewTab(),
          _TransactionsTab(),
          _UsersTab(),
          _ReportsTab(),
        ],
      ),
    );
  }
}

// ─── Overview Tab ────────────────────────────────────────────────────────────

class _OverviewTab extends StatefulWidget {
  const _OverviewTab();

  @override
  State<_OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<_OverviewTab> {
  Map<String, int> _counts = {};
  List<TransactionModel> _recentTx = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      supabase.from('users').select('id').then((r) => r.length),
      supabase.from('users').select('id').eq('role', 'craftsman').then((r) => r.length),
      supabase.from('posts').select('id').then((r) => r.length),
      supabase.from('transactions').select('id').then((r) => r.length),
      supabase
          .from('transactions')
          .select()
          .order('created_at', ascending: false)
          .limit(5)
          .then((r) => r),
    ]);
    if (mounted) {
      setState(() {
        _counts = {
          'Total Users': results[0] as int,
          'Craftsmen': results[1] as int,
          'Active Posts': results[2] as int,
          'Transactions': results[3] as int,
        };
        final txRows = results[4] as List<dynamic>;
        _recentTx = txRows
            .map((r) => TransactionModel.fromMap(r as Map<String, dynamic>, r['id'].toString()))
            .toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.pink));
    }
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
              _StatCard(icon: Icons.people, color: AppColors.pink, label: 'Total Users', value: _counts['Total Users'] ?? 0),
              _StatCard(icon: Icons.handyman, color: AppColors.amber, label: 'Craftsmen', value: _counts['Craftsmen'] ?? 0),
              _StatCard(icon: Icons.post_add, color: AppColors.blue, label: 'Active Posts', value: _counts['Active Posts'] ?? 0),
              _StatCard(icon: Icons.payment, color: AppColors.green, label: 'Transactions', value: _counts['Transactions'] ?? 0),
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
                  const Text('Recent Transactions',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary)),
                  const SizedBox(height: 12),
                  if (_recentTx.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('No transactions yet',
                            style: TextStyle(color: AppColors.textSecondary)),
                      ),
                    )
                  else
                    ...(_recentTx.map((tx) => ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            radius: 16,
                            backgroundColor: _txColor(tx.status).withValues(alpha: 0.15),
                            child: Icon(_txIcon(tx.status), size: 14, color: _txColor(tx.status)),
                          ),
                          title: Text('${tx.customerName} → ${tx.craftsmanName}',
                              style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                          subtitle: Text(tx.description,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('GHS ${tx.amount.toStringAsFixed(0)}',
                                  style: TextStyle(fontWeight: FontWeight.w600, color: _txColor(tx.status))),
                              Text(tx.status.toUpperCase(),
                                  style: TextStyle(fontSize: 9, color: _txColor(tx.status))),
                            ],
                          ),
                        ))),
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
  const _TransactionsTab();

  @override
  State<_TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends State<_TransactionsTab> {
  String _filterStatus = 'all';
  List<TransactionModel> _txs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    var query = supabase.from('transactions').select().order('created_at', ascending: false);
    final rows = await query;
    if (mounted) {
      setState(() {
        _txs = rows
            .map((r) => TransactionModel.fromMap(r, r['id'].toString()))
            .where((t) => _filterStatus == 'all' || t.status == _filterStatus)
            .toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filterStatus == 'all'
        ? _txs
        : _txs.where((t) => t.status == _filterStatus).toList();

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
                              color: _filterStatus == s ? AppColors.pink : AppColors.textSecondary),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.pink))
              : filtered.isEmpty
                  ? const Center(
                      child: Text('No transactions found',
                          style: TextStyle(color: AppColors.textSecondary)))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: filtered.length,
                      separatorBuilder: (_, i) => const SizedBox(height: 8),
                      itemBuilder: (context, index) => _TransactionCard(
                        transaction: filtered[index],
                        onAction: (action) =>
                            _handleTransactionAction(filtered[index], action),
                      ),
                    ),
        ),
      ],
    );
  }

  Future<void> _handleTransactionAction(TransactionModel tx, String action) async {
    String newStatus;
    switch (action) {
      case 'approve': newStatus = 'completed'; break;
      case 'dispute': newStatus = 'disputed'; break;
      case 'refund': newStatus = 'refunded'; break;
      default: return;
    }

    await supabase.from('transactions').update({
      'status': newStatus,
      'admin_reviewed': true,
      'completed_at': action == 'approve' ? DateTime.now().toIso8601String() : null,
    }).eq('id', tx.id);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Transaction ${action}d'), backgroundColor: AppColors.green),
      );
      _load();
    }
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
                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('${tx.customerName} → ${tx.craftsmanName}',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('GHS ${tx.amount.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(tx.status.toUpperCase(),
                          style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ],
            ),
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
                          padding: const EdgeInsets.symmetric(vertical: 8)),
                      child: const Text('Approve', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => onAction('dispute'),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.red,
                          side: const BorderSide(color: AppColors.red),
                          padding: const EdgeInsets.symmetric(vertical: 8)),
                      child: const Text('Dispute', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => onAction('refund'),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.orange,
                          side: const BorderSide(color: Colors.orange),
                          padding: const EdgeInsets.symmetric(vertical: 8)),
                      child: const Text('Refund', style: TextStyle(fontSize: 12)),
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
  const _UsersTab();

  @override
  State<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<_UsersTab> {
  String _roleFilter = 'all';
  List<UserModel> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final rows = await supabase.from('users').select();
    if (mounted) {
      setState(() {
        _users = rows.map((r) => UserModel.fromMap(r)).toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _roleFilter == 'all'
        ? _users
        : _users.where((u) => u.role == _roleFilter).toList();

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
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.pink))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: filtered.length,
                  separatorBuilder: (_, i) =>
                      const Divider(height: 1, color: AppColors.border),
                  itemBuilder: (context, index) {
                    final user = filtered[index];
                    return ListTile(
                      tileColor: AppColors.surface1,
                      leading: CircleAvatar(
                        backgroundColor: user.role == 'craftsman'
                            ? AppColors.amber.withValues(alpha: 0.15)
                            : AppColors.pink.withValues(alpha: 0.15),
                        backgroundImage: (user.photoUrl != null && user.photoUrl!.isNotEmpty)
                            ? NetworkImage(user.photoUrl!)
                            : null,
                        child: user.photoUrl == null || user.photoUrl!.isEmpty
                            ? Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                                style: TextStyle(
                                    color: user.role == 'craftsman' ? AppColors.amber : AppColors.pink))
                            : null,
                      ),
                      title: Text(user.name,
                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      subtitle: Text(user.email,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.textSecondary)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: (user.role == 'craftsman' ? AppColors.amber : AppColors.pink)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(user.role.toUpperCase(),
                                style: TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.w600,
                                    color: user.role == 'craftsman' ? AppColors.amber : AppColors.pink)),
                          ),
                          PopupMenuButton<String>(
                            color: AppColors.surface2,
                            onSelected: (v) => _handleUserAction(user, v),
                            itemBuilder: (ctx) => const [
                              PopupMenuItem(value: 'verify',
                                  child: Text('Verify User', style: TextStyle(color: AppColors.textPrimary))),
                              PopupMenuItem(value: 'suspend',
                                  child: Text('Suspend User', style: TextStyle(color: AppColors.textPrimary))),
                              PopupMenuItem(value: 'delete',
                                  child: Text('Delete User', style: TextStyle(color: Colors.red))),
                            ],
                          ),
                        ],
                      ),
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
        await supabase.from('users').update({'is_verified': true}).eq('id', user.uid);
        break;
      case 'suspend':
        await supabase.from('users').update({'is_active': false}).eq('id', user.uid);
        break;
      case 'delete':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.surface1,
            title: const Text('Delete User', style: TextStyle(color: AppColors.textPrimary)),
            content: Text('Delete ${user.name}? This cannot be undone.',
                style: const TextStyle(color: AppColors.textSecondary)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (confirm == true) {
          await supabase.from('users').delete().eq('id', user.uid);
        }
        break;
    }
    if (mounted) _load();
  }
}

// ─── Reports Tab ─────────────────────────────────────────────────────────────

class _ReportsTab extends StatefulWidget {
  const _ReportsTab();

  @override
  State<_ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<_ReportsTab> {
  List<Map<String, dynamic>> _reports = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await supabase
        .from('reports')
        .select()
        .order('created_at', ascending: false);
    if (mounted) {
      setState(() {
        _reports = List<Map<String, dynamic>>.from(rows);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.pink));
    }
    if (_reports.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 64, color: AppColors.green),
            SizedBox(height: 12),
            Text('No Reports', style: TextStyle(fontSize: 18, color: AppColors.textPrimary)),
            Text('All clear!', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: _reports.length,
      separatorBuilder: (_, i) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final data = _reports[index];
        return Card(
          color: AppColors.surface1,
          child: ListTile(
            leading: const Icon(Icons.flag, color: Colors.red),
            title: Text(data['reason'] as String? ?? 'Report',
                style: const TextStyle(color: AppColors.textPrimary)),
            subtitle: Text(data['description'] as String? ?? '',
                style: const TextStyle(color: AppColors.textSecondary)),
            trailing: ElevatedButton(
              onPressed: () => _resolveReport(data['id'].toString()),
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green, minimumSize: const Size(80, 32)),
              child: const Text('Resolve', style: TextStyle(fontSize: 12)),
            ),
          ),
        );
      },
    );
  }

  Future<void> _resolveReport(String id) async {
    await supabase.from('reports').delete().eq('id', id);
    _load();
  }
}

// ─── Helper widgets ──────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final int value;
  const _StatCard({required this.icon, required this.color, required this.label, required this.value});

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
            Text('$value',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
            Text(label,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
