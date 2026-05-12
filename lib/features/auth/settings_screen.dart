import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/shared_widgets.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _name = 'Kwame Asante';
  String _email = 'kwame@example.com';
  String _selectedLang = 'en';
  String? _photoPath;
  bool _editingName = false;
  bool _editingEmail = false;
  bool _editingAreas = false;
  bool _editingLang = false;
  List<String> _serviceAreas = ['Accra Central', 'Osu', 'Tema'];
  bool _showAreaDropdown = false;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = _name;
    _emailCtrl.text = _email;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery);
    if (img != null) setState(() => _photoPath = img.path);
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface1,
        title: Text('Sign Out',
            style: GoogleFonts.syne(color: AppColors.textPrimary)),
        content: Text('Are you sure you want to sign out?',
            style: GoogleFonts.dmSans(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel',
                  style: GoogleFonts.dmSans(color: AppColors.textSecondary))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Sign Out',
                  style: GoogleFonts.dmSans(color: AppColors.red))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(authServiceProvider).signOut();
      if (mounted) context.go('/role');
    }
  }

  String _langName(String code) =>
      supportedLanguages.firstWhere(
          (l) => l['code'] == code,
          orElse: () => {'name': 'English'})['name']!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface1,
              padding: EdgeInsets.fromLTRB(
                  16, MediaQuery.of(context).padding.top + 12, 16, 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Icon(Icons.arrow_back,
                        color: AppColors.textSecondary, size: 20),
                  ),
                  const SizedBox(width: 16),
                  Text('Settings',
                      style: GoogleFonts.syne(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),

          // Profile header
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface1,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _pickPhoto,
                    child: Stack(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: AppColors.pinkSoft,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: AppColors.pink.withValues(alpha: 0.3),
                                width: 2),
                          ),
                          child: const Icon(Icons.person,
                              color: AppColors.pink, size: 32),
                        ),
                        Positioned(
                          bottom: -2,
                          right: -2,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                                color: AppColors.pink, shape: BoxShape.circle),
                            child: const Icon(Icons.camera_alt,
                                color: Colors.white, size: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_name,
                          style: GoogleFonts.syne(
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Row(children: [
                        const Icon(Icons.handyman_outlined,
                            color: AppColors.pink, size: 11),
                        const SizedBox(width: 5),
                        Text('Craftsman · Accra Central',
                            style: GoogleFonts.dmSans(
                                color: AppColors.textSecondary, fontSize: 12)),
                      ]),
                      const SizedBox(height: 3),
                      Row(children: [
                        const Icon(Icons.language_outlined,
                            color: AppColors.pink, size: 11),
                        const SizedBox(width: 5),
                        Text(_langName(_selectedLang),
                            style: GoogleFonts.dmSans(
                                color: AppColors.textSecondary, fontSize: 12)),
                      ]),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _SectionLabel(icon: Icons.person_outline, label: 'Profile'),

                _SettingsRow(
                  icon: Icons.edit_outlined,
                  title: 'Edit Name',
                  subtitle: _name,
                  onTap: () => setState(() {
                    _editingName = !_editingName;
                    _editingEmail = false;
                    _editingAreas = false;
                    _editingLang = false;
                  }),
                ),
                if (_editingName) ...[
                  _EditPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Full name'),
                        TextField(
                          controller: _nameCtrl,
                          style: GoogleFonts.dmSans(
                              color: AppColors.textPrimary, fontSize: 14),
                          decoration: const InputDecoration(),
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => setState(() {
                            _name = _nameCtrl.text;
                            _editingName = false;
                          }),
                          child: _SaveButton(label: 'Save Name'),
                        ),
                      ],
                    ),
                  ),
                ],

                _SettingsRow(
                  icon: Icons.camera_alt_outlined,
                  title: 'Change Profile Photo',
                  subtitle: 'Tap to upload a new picture',
                  onTap: _pickPhoto,
                ),

                _SettingsRow(
                  icon: Icons.email_outlined,
                  title: 'Email Address',
                  subtitle: _email,
                  onTap: () => setState(() {
                    _editingEmail = !_editingEmail;
                    _editingName = false;
                    _editingAreas = false;
                    _editingLang = false;
                  }),
                ),
                if (_editingEmail) ...[
                  _EditPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Email'),
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          style: GoogleFonts.dmSans(
                              color: AppColors.textPrimary, fontSize: 14),
                          decoration: const InputDecoration(),
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => setState(() {
                            _email = _emailCtrl.text;
                            _editingEmail = false;
                          }),
                          child: _SaveButton(label: 'Save Email'),
                        ),
                      ],
                    ),
                  ),
                ],

                _SettingsRow(
                  icon: Icons.location_on_outlined,
                  title: 'Location & Service Areas',
                  subtitle: _serviceAreas.join(' · '),
                  onTap: () => setState(() {
                    _editingAreas = !_editingAreas;
                    _editingName = false;
                    _editingEmail = false;
                    _editingLang = false;
                    _showAreaDropdown = false;
                  }),
                ),
                if (_editingAreas) ...[
                  _EditPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Service areas'),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ..._serviceAreas.map((a) => AreaTag(
                                  label: a,
                                  onRemove: () =>
                                      setState(() => _serviceAreas.remove(a)),
                                )),
                            GestureDetector(
                              onTap: () => setState(
                                  () => _showAreaDropdown = !_showAreaDropdown),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppColors.pink),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.full),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.add,
                                        color: AppColors.pink, size: 12),
                                    const SizedBox(width: 5),
                                    Text('Add',
                                        style: GoogleFonts.dmSans(
                                            color: AppColors.pink,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_showAreaDropdown) ...[
                          const SizedBox(height: 8),
                          Container(
                            height: 200,
                            decoration: BoxDecoration(
                              color: AppColors.surface1,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.lg),
                              border: Border.all(color: AppColors.border2),
                            ),
                            child: ListView(
                              padding: EdgeInsets.zero,
                              children: accraAreas
                                  .where((a) => !_serviceAreas.contains(a))
                                  .map((a) => InkWell(
                                        onTap: () => setState(() {
                                          _serviceAreas.add(a);
                                          _showAreaDropdown = false;
                                        }),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 14, vertical: 10),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                  Icons.location_on_outlined,
                                                  color: AppColors.pink,
                                                  size: 12),
                                              const SizedBox(width: 10),
                                              Text(a,
                                                  style: GoogleFonts.dmSans(
                                                      color:
                                                          AppColors.textPrimary,
                                                      fontSize: 13)),
                                            ],
                                          ),
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () =>
                              setState(() => _editingAreas = false),
                          child: _SaveButton(label: 'Save Areas'),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),
                _SectionLabel(
                    icon: Icons.language_outlined, label: 'Language'),

                _SettingsRow(
                  icon: Icons.translate_outlined,
                  title: 'App Language',
                  subtitle: 'For tourists & international users',
                  trailingText: _langName(_selectedLang),
                  onTap: () => setState(() {
                    _editingLang = !_editingLang;
                    _editingName = false;
                    _editingEmail = false;
                    _editingAreas = false;
                  }),
                ),
                if (_editingLang) ...[
                  _EditPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Choose language'),
                        const SizedBox(height: 8),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: 2.8),
                          itemCount: supportedLanguages.length,
                          itemBuilder: (_, i) {
                            final lang = supportedLanguages[i];
                            final sel = _selectedLang == lang['code'];
                            return GestureDetector(
                              onTap: () => setState(
                                  () => _selectedLang = lang['code']!),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: sel
                                      ? AppColors.pinkSoft
                                      : AppColors.surface1,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                  border: Border.all(
                                      color: sel
                                          ? AppColors.pink
                                          : AppColors.border,
                                      width: sel ? 1.5 : 0.5),
                                ),
                                child: Row(
                                  children: [
                                    Text(lang['flag']!,
                                        style: const TextStyle(fontSize: 18)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(lang['name']!,
                                              style: GoogleFonts.dmSans(
                                                  color: AppColors.textPrimary,
                                                  fontSize: 12,
                                                  fontWeight:
                                                      FontWeight.w500)),
                                          Text(lang['native']!,
                                              style: GoogleFonts.dmSans(
                                                  color:
                                                      AppColors.textSecondary,
                                                  fontSize: 10)),
                                        ],
                                      ),
                                    ),
                                    if (sel)
                                      const Icon(Icons.check,
                                          color: AppColors.pink, size: 12),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () {
                            ref
                                .read(selectedLanguageProvider.notifier)
                                .state = _selectedLang;
                            setState(() => _editingLang = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Language changed to ${_langName(_selectedLang)}'),
                                backgroundColor: AppColors.green,
                              ),
                            );
                          },
                          child: _SaveButton(label: 'Apply Language'),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),
                _SectionLabel(
                    icon: Icons.security_outlined, label: 'Account'),

                _SettingsRow(
                  icon: Icons.lock_outline,
                  title: 'Change Password',
                  subtitle: 'Update your security credentials',
                  onTap: () {},
                ),
                _SettingsRow(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Manage push alerts',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _SettingsRow(
                  icon: Icons.logout_outlined,
                  title: 'Sign Out',
                  subtitle: 'Log out of CraftPro',
                  isDanger: true,
                  onTap: _signOut,
                ),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionLabel({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 4),
        child: Row(
          children: [
            Icon(icon, color: AppColors.pink, size: 12),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.dmSans(
                    color: AppColors.textTertiary,
                    fontSize: 10,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      );
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailingText;
  final bool isDanger;
  final VoidCallback onTap;

  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailingText,
    this.isDanger = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface1,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
                color: isDanger
                    ? AppColors.red.withValues(alpha: 0.2)
                    : AppColors.border,
                width: 0.5),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isDanger
                      ? AppColors.red.withValues(alpha: 0.08)
                      : AppColors.surface2,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon,
                    color: isDanger ? AppColors.red : AppColors.pink,
                    size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: GoogleFonts.dmSans(
                            color: isDanger
                                ? AppColors.red
                                : AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500)),
                    Text(subtitle,
                        style: GoogleFonts.dmSans(
                            color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
              if (trailingText != null)
                Text(trailingText!,
                    style: GoogleFonts.dmSans(
                        color: AppColors.pink,
                        fontSize: 12,
                        fontWeight: FontWeight.w500)),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right,
                  color: AppColors.textTertiary, size: 16),
            ],
          ),
        ),
      );
}

class _EditPanel extends StatelessWidget {
  final Widget child;
  const _EditPanel({required this.child});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
              color: AppColors.pink.withValues(alpha: 0.2), width: 1),
        ),
        child: child,
      );
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text,
            style: GoogleFonts.dmSans(
                color: AppColors.textTertiary,
                fontSize: 11,
                letterSpacing: 0.8)),
      );
}

class _SaveButton extends StatelessWidget {
  final String label;
  const _SaveButton({required this.label});

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.pink,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check, color: Colors.white, size: 13),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.syne(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      );
}