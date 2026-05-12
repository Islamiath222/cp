import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/shared_widgets.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  final String bookingId;
  final String serviceTitle;
  final String craftsmanName;

  const PaymentScreen({
    super.key,
    required this.bookingId,
    required this.serviceTitle,
    required this.craftsmanName,
  });

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  final _amountCtrl = TextEditingController();
  final _updateCtrl = TextEditingController();
  PaymentMethod _selectedMethod = PaymentMethod.mobileMoney;
  PaymentStatus _status = PaymentStatus.pending;
  bool _confirming = false;

  double get _amount => double.tryParse(_amountCtrl.text) ?? 0.0;
  double get _fee => (_amount * 0.05 * 100).roundToDouble() / 100;
  double get _total => (_amount + _fee * 100).roundToDouble() / 100;

  final List<_UpdateEntry> _updates = [
    _UpdateEntry(
        by: 'James Osei',
        time: 'Apr 5 · 10:22 AM',
        msg: 'Arrived on site. Replaced faulty breaker and rewired bedroom sockets. All circuits tested.'),
    _UpdateEntry(
        by: 'James Osei',
        time: 'Apr 5 · 2:45 PM',
        msg: 'Living room pending — needs additional conduit. Will return tomorrow.'),
  ];

  void _sendUpdate() {
    final text = _updateCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _updates.insert(0, _UpdateEntry(by: 'You', time: 'Just now', msg: text));
      _updateCtrl.clear();
    });
  }

  Future<void> _confirm() async {
    if (_amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter an amount'),
            backgroundColor: AppColors.red),
      );
      return;
    }
    setState(() => _confirming = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _confirming = false;
      _status = PaymentStatus.completed;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Payment of GH₵ ${_total.toStringAsFixed(2)} confirmed!'),
          backgroundColor: AppColors.green,
        ),
      );
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _updateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textSecondary),
          onPressed: () => context.pop(),
        ),
        title: Text('Payment',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(children: [
              const Icon(Icons.security_outlined,
                  color: AppColors.pink, size: 14),
              const SizedBox(width: 5),
              Text('Secure',
                  style: GoogleFonts.dmSans(
                      color: AppColors.textSecondary, fontSize: 12)),
            ]),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service info
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface1,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.pinkSoft,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(Icons.bolt, color: AppColors.pink, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.serviceTitle,
                          style: GoogleFonts.dmSans(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500)),
                      if (widget.craftsmanName.isNotEmpty)
                        Text(widget.craftsmanName,
                            style: GoogleFonts.dmSans(
                                color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                _StatusBadgeWidget(status: _status),
              ]),
            ),
            const SizedBox(height: 20),

            // Amount input
            Text('Enter Amount',
                style: GoogleFonts.syne(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                    color: AppColors.pink.withValues(alpha: 0.3), width: 1),
              ),
              child: Column(children: [
                Text('GH₵ — Ghanaian Cedi',
                    style: GoogleFonts.dmSans(
                        color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 8),
                TextField(
                  controller: _amountCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textAlign: TextAlign.center,
                  onChanged: (_) => setState(() {}),
                  style: GoogleFonts.syne(
                      color: AppColors.pink,
                      fontSize: 36,
                      fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    hintText: '0.00',
                    hintStyle: GoogleFonts.syne(
                        color: AppColors.pink.withValues(alpha: 0.3),
                        fontSize: 36,
                        fontWeight: FontWeight.w700),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 16),

            // Breakdown
            if (_amount > 0) ...[
              AppCard(
                child: Column(children: [
                  _PayRow(
                      label: 'Service amount',
                      value: 'GH₵ ${_amount.toStringAsFixed(2)}'),
                  const SizedBox(height: 4),
                  _PayRow(
                      label: 'Platform fee (5%)',
                      value: 'GH₵ ${_fee.toStringAsFixed(2)}'),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Divider(color: AppColors.border, height: 0),
                  ),
                  _PayRow(
                      label: 'Total',
                      value: 'GH₵ ${_total.toStringAsFixed(2)}',
                      isTotal: true),
                ]),
              ),
              const SizedBox(height: 20),
            ],

            // Payment methods
            SectionHeader(title: 'Payment Method'),
            PaymentMethodTile(
              icon: Icons.phone_android,
              title: 'Mobile Money',
              subtitle: 'MTN, Vodafone, AirtelTigo',
              selected: _selectedMethod == PaymentMethod.mobileMoney,
              onTap: () =>
                  setState(() => _selectedMethod = PaymentMethod.mobileMoney),
            ),
            const SizedBox(height: 8),
            PaymentMethodTile(
              icon: Icons.credit_card,
              title: 'Card Payment',
              subtitle: 'Visa, Mastercard',
              selected: _selectedMethod == PaymentMethod.card,
              onTap: () =>
                  setState(() => _selectedMethod = PaymentMethod.card),
            ),
            const SizedBox(height: 8),
            PaymentMethodTile(
              icon: Icons.account_balance,
              title: 'Bank Transfer',
              subtitle: 'Direct deposit',
              selected: _selectedMethod == PaymentMethod.bankTransfer,
              onTap: () =>
                  setState(() => _selectedMethod = PaymentMethod.bankTransfer),
            ),
            const SizedBox(height: 24),

            // Work update
            SectionHeader(title: 'Work Updates'),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface1,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: const BoxDecoration(
                      color: AppColors.surface2,
                      borderRadius: BorderRadius.vertical(
                          top: Radius.circular(AppRadius.lg)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.edit_outlined,
                          color: AppColors.pink, size: 14),
                      const SizedBox(width: 8),
                      Text('Describe work completed or progress',
                          style: GoogleFonts.dmSans(
                              color: AppColors.textSecondary, fontSize: 12)),
                    ]),
                  ),
                  TextField(
                    controller: _updateCtrl,
                    maxLines: 3,
                    style: GoogleFonts.dmSans(
                        color: AppColors.textPrimary, fontSize: 13),
                    decoration: InputDecoration(
                      hintText:
                          'e.g. Completed wiring in bedroom 1. Living room pending...',
                      hintStyle: GoogleFonts.dmSans(
                          color: AppColors.textTertiary, fontSize: 12),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.all(14),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 0, 12, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: _sendUpdate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 9),
                            decoration: BoxDecoration(
                              color: AppColors.pink,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                            ),
                            child: Row(children: [
                              const Icon(Icons.send_outlined,
                                  color: Colors.white, size: 14),
                              const SizedBox(width: 6),
                              Text('Send Update',
                                  style: GoogleFonts.dmSans(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            ..._updates.map((u) => _UpdateCard(entry: u)),
            const SizedBox(height: 24),

            PinkButton(
              label: _amount > 0
                  ? 'Confirm Payment — GH₵ ${_total.toStringAsFixed(2)}'
                  : 'Confirm Payment',
              icon: Icons.lock_outline,
              loading: _confirming,
              onPressed: _status == PaymentStatus.completed ? null : _confirm,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _PayRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  const _PayRow(
      {required this.label, required this.value, this.isTotal = false});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.dmSans(
                  color: isTotal
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontSize: isTotal ? 14 : 13,
                  fontWeight:
                      isTotal ? FontWeight.w500 : FontWeight.normal)),
          Text(value,
              style: GoogleFonts.dmSans(
                  color: isTotal ? AppColors.pink : AppColors.textPrimary,
                  fontSize: isTotal ? 16 : 13,
                  fontWeight:
                      isTotal ? FontWeight.w600 : FontWeight.normal)),
        ],
      );
}

class _UpdateCard extends StatelessWidget {
  final _UpdateEntry entry;
  const _UpdateCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface1,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  const Icon(Icons.handyman_outlined,
                      color: AppColors.pink, size: 12),
                  const SizedBox(width: 5),
                  Text(entry.by,
                      style: GoogleFonts.dmSans(
                          color: AppColors.pink,
                          fontSize: 11,
                          fontWeight: FontWeight.w500)),
                ]),
                Text(entry.time,
                    style: GoogleFonts.dmSans(
                        color: AppColors.textTertiary, fontSize: 10)),
              ],
            ),
            const SizedBox(height: 6),
            Text(entry.msg,
                style: GoogleFonts.dmSans(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.5)),
          ],
        ),
      );
}

class _StatusBadgeWidget extends StatelessWidget {
  final PaymentStatus status;
  const _StatusBadgeWidget({required this.status});

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;
    Color bg;
    switch (status) {
      case PaymentStatus.pending:
        label = 'Pending';
        color = AppColors.amber;
        bg = AppColors.amberDim;
        break;
      case PaymentStatus.completed:
        label = 'Paid';
        color = AppColors.green;
        bg = AppColors.greenDim;
        break;
      case PaymentStatus.failed:
        label = 'Failed';
        color = AppColors.red;
        bg = AppColors.redDim;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Text(label,
          style: GoogleFonts.dmSans(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

class _UpdateEntry {
  final String by;
  final String time;
  final String msg;
  _UpdateEntry({required this.by, required this.time, required this.msg});
}