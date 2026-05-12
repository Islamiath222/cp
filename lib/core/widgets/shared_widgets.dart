import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';

// ── Pink primary button ────────────────────────────────────────────────────
class PinkButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  const PinkButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.pink,
          disabledBackgroundColor: AppColors.pink..withValues(alpha: 0.5),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg)),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.white))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label,
                      style: GoogleFonts.syne(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    Icon(icon, size: 14),
                  ],
                ],
              ),
      ),
    );
  }
}

// ── Ghost / outline button ─────────────────────────────────────────────────
class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const GhostButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 52,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            side: const BorderSide(color: AppColors.border2),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg)),
          ),
          child: Text(label,
              style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w500, fontSize: 14)),
        ),
      );
}

// ── Surface card ───────────────────────────────────────────────────────────
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final Color? color;
  final double radius;
  final Border? border;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.radius = AppRadius.lg,
    this.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      decoration: BoxDecoration(
        color: color ?? AppColors.surface1,
        borderRadius: BorderRadius.circular(radius),
        border: border ??
            Border.all(color: AppColors.border, width: 0.5),
      ),
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      child: child,
    );
    if (onTap != null) {
      return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: card);
    }
    return card;
  }
}

// ── Icon button ────────────────────────────────────────────────────────────
class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? iconColor;
  final double size;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.iconColor,
    this.size = 14,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border, width: 0.5),
          ),
          child: Icon(icon,
              size: size, color: iconColor ?? AppColors.textSecondary),
        ),
      );
}

// ── Status badge ───────────────────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;

  const StatusBadge(
      {super.key,
      required this.label,
      required this.color,
      required this.bg});

  factory StatusBadge.pending() => StatusBadge(
      label: 'Pending',
      color: AppColors.amber,
      bg: AppColors.amberDim);

  factory StatusBadge.active() => StatusBadge(
      label: 'Active',
      color: AppColors.pink,
      bg: AppColors.pinkDim);

  factory StatusBadge.completed() => StatusBadge(
      label: 'Done',
      color: AppColors.green,
      bg: AppColors.greenDim);

  factory StatusBadge.failed() => StatusBadge(
      label: 'Failed', color: AppColors.red, bg: AppColors.redDim);

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(AppRadius.full)),
        child: Text(label,
            style: GoogleFonts.dmSans(
                color: color, fontSize: 11, fontWeight: FontWeight.w600)),
      );
}

// ── Star rating row ────────────────────────────────────────────────────────
class StarRating extends StatelessWidget {
  final double rating;
  final double size;

  const StarRating({super.key, required this.rating, this.size = 12});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < rating.floor();
        final half = !filled && i < rating;
        return Icon(
          filled
              ? Icons.star
              : half
                  ? Icons.star_half
                  : Icons.star_border,
          color: AppColors.amber,
          size: size,
        );
      }),
    );
  }
}

// ── Section header ─────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader(
      {super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style: GoogleFonts.syne(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700)),
            if (action != null)
              GestureDetector(
                onTap: onAction,
                child: Text(action!,
                    style: GoogleFonts.dmSans(
                        color: AppColors.pink, fontSize: 12)),
              ),
          ],
        ),
      );
}

// ── Search bar ─────────────────────────────────────────────────────────────
class AppSearchBar extends StatelessWidget {
  final String hint;
  final VoidCallback? onTap;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  const AppSearchBar({
    super.key,
    this.hint = 'Search...',
    this.onTap,
    this.controller,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        onTap: onTap,
        onChanged: onChanged,
        readOnly: onTap != null && controller == null,
        style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.dmSans(
              color: AppColors.textTertiary, fontSize: 13),
          prefixIcon: const Padding(
            padding: EdgeInsets.all(12),
            child: FaIcon(FontAwesomeIcons.magnifyingGlass,
                color: AppColors.pink, size: 16),
          ),
          filled: true,
          fillColor: AppColors.surface1,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            borderSide: const BorderSide(color: AppColors.pink),
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
        ),
      );
}

// ── Toggle switch ──────────────────────────────────────────────────────────
class AppToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const AppToggle({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 44,
          height: 24,
          decoration: BoxDecoration(
            color: value ? AppColors.pink : AppColors.surface4,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 200),
            alignment:
                value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.all(3),
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
            ),
          ),
        ),
      );
}

// ── Craftsman card (horizontal scroll) ────────────────────────────────────
class CraftsmanCard extends StatelessWidget {
  final String name;
  final String specialty;
  final double rating;
  final double distanceKm;
  final bool homeService;
  final String? photoUrl;
  final VoidCallback? onTap;

  const CraftsmanCard({
    super.key,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.distanceKm,
    required this.homeService,
    this.photoUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 150,
          decoration: BoxDecoration(
            color: AppColors.surface1,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border:
                Border.all(color: AppColors.border, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.surface2,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppRadius.xl)),
                    ),
                    child: Center(
                      child: photoUrl != null
                          ? ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(AppRadius.xl)),
                              child: Image.network(photoUrl!,
                                  fit: BoxFit.cover,
                                  width: double.infinity))
                          : const FaIcon(
                              FontAwesomeIcons.personDigging,
                              color: AppColors.textTertiary,
                              size: 28),
                    ),
                  ),
                  if (homeService)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.pink,
                          borderRadius:
                              BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text('Home',
                            style: GoogleFonts.dmSans(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black..withValues(alpha:0.75),
                        borderRadius:
                            BorderRadius.circular(AppRadius.full),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const FaIcon(
                              FontAwesomeIcons.locationDot,
                              color: AppColors.pink,
                              size: 9),
                          const SizedBox(width: 3),
                          Text('${distanceKm.toStringAsFixed(1)} km',
                              style: GoogleFonts.dmSans(
                                  color: Colors.white, fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: GoogleFonts.dmSans(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(specialty,
                        style: GoogleFonts.dmSans(
                            color: AppColors.textSecondary, fontSize: 11)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        StarRating(rating: rating),
                        const SizedBox(width: 4),
                        Text(rating.toStringAsFixed(1),
                            style: GoogleFonts.dmSans(
                                color: AppColors.amber, fontSize: 11)),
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

// ── Category grid item ──────────────────────────────────────────────────────
class CategoryItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  const CategoryItem(
      {super.key, required this.label, required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.surface1,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border, width: 0.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child:
                    Icon(icon, color: AppColors.pink, size: 18),
              ),
              const SizedBox(height: 8),
              Text(label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                      color: AppColors.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      );
}

// ── Order list item ────────────────────────────────────────────────────────
class OrderListItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final BookingStatusWidget status;
  final VoidCallback? onTap;

  const OrderListItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.status,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface1,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border, width: 0.5),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: AppColors.pink, size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: GoogleFonts.dmSans(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: GoogleFonts.dmSans(
                            color: AppColors.textSecondary,
                            fontSize: 11)),
                  ],
                ),
              ),
              status,
            ],
          ),
        ),
      );
}

// Simple typedef
typedef BookingStatusWidget = StatusBadge;

// ── Input field with icon ──────────────────────────────────────────────────
class IconTextField extends StatelessWidget {
  final IconData icon;
  final String hint;
  final bool obscure;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const IconTextField({
    super.key,
    required this.icon,
    required this.hint,
    this.obscure = false,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        validator: validator,
       style:
            GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Padding(
            padding: const EdgeInsets.all(13),
            child: Icon(icon, color: AppColors.textTertiary, size: 14),
          ),
        ),
      );
}

// ── Area tag chip ──────────────────────────────────────────────────────────
class AreaTag extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const AreaTag({super.key, required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border2),
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: GoogleFonts.dmSans(
                    color: AppColors.textPrimary, fontSize: 12)),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onRemove,
              child: const FaIcon(FontAwesomeIcons.xmark,
                  color: AppColors.pink, size: 10),
            ),
          ],
        ),
      );
}

// ── Payment method tile ────────────────────────────────────────────────────
class PaymentMethodTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const PaymentMethodTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? AppColors.pinkSoft : AppColors.surface1,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
                color: selected ? AppColors.pink : AppColors.border,
                width: selected ? 2 : 0.5),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.pinkDim
                      : AppColors.surface2,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon,
                    color: selected
                        ? AppColors.pink
                        : AppColors.textSecondary,
                    size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: GoogleFonts.dmSans(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500)),
                    Text(subtitle,
                        style: GoogleFonts.dmSans(
                            color: AppColors.textSecondary,
                            fontSize: 11)),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.pink : Colors.transparent,
                  border: Border.all(
                      color: selected ? AppColors.pink : AppColors.border2,
                      width: 2),
                ),
                child: selected
                    ? const Icon(Icons.check,
                        color: Colors.white, size: 12)
                    : null,
              ),
            ],
          ),
        ),
      );
}
