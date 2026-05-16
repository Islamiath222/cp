import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/supabase_service.dart';
import '../../core/services/providers.dart';
import '../../models/user_model.dart';
import '../../models/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/loading_button.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;
  late TextEditingController _locationController;
  late TextEditingController _craftController;
  late TextEditingController _specializationController;
  late TextEditingController _hourlyRateController;

  File? _selectedImage;
  LocationData? _selectedLocation;
  bool _isLoading = false;
  bool _isLocating = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _bioController = TextEditingController();
    _locationController = TextEditingController();
    _craftController = TextEditingController();
    _specializationController = TextEditingController();
    _hourlyRateController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider).asData?.value;
      if (user == null) return;
      setState(() {
        _nameController.text = user.name;
       _phoneController.text = '';
       _bioController.text = '';
        _craftController.text = '';
_specializationController.text = '';
_hourlyRateController.text = '';
       _locationController.text = user.locationName ?? '';
        _initialized = true;
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _craftController.dispose();
    _specializationController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final result = await showModalBottomSheet<XFile?>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () async {
                final img = await picker.pickImage(source: ImageSource.camera);
                if (ctx.mounted) Navigator.pop(ctx, img);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                final img = await picker.pickImage(source: ImageSource.gallery);
                if (ctx.mounted) Navigator.pop(ctx, img);
              },
            ),
          ],
        ),
      ),
    );
    if (result != null && !kIsWeb) {
      setState(() => _selectedImage = File(result.path));
    }
  }

  Future<void> _detectLocation() async {
    setState(() => _isLocating = true);
    try {
      final position =
          await ref.read(locationServiceProvider).getCurrentPosition();
      if (mounted) {
        setState(() {
          _selectedLocation = LocationData(
            latitude: position.latitude,
            longitude: position.longitude,
            address: '${position.latitude}, ${position.longitude}',
            city: '',
            country: '',
          );
          _locationController.text = _selectedLocation!.address;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to get location: $e'),
              backgroundColor: AppColors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final uid = supabase.auth.currentUser?.id;
      if (uid == null) return;

      String? newImageUrl;
      if (_selectedImage != null && !kIsWeb) {
        final path = 'profiles/$uid.jpg';
        final bytes = await _selectedImage!.readAsBytes();
        await supabase.storage.from('avatars').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
        );
        newImageUrl = supabase.storage.from('avatars').getPublicUrl(path);
      }

      final updates = <String, dynamic>{
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'bio': _bioController.text.trim(),
        'photo_url': ?newImageUrl,
        if (_craftController.text.isNotEmpty)
          'craft_type': _craftController.text.trim(),
        if (_specializationController.text.isNotEmpty)
          'specialization': _specializationController.text.trim(),
        if (_hourlyRateController.text.isNotEmpty)
          'hourly_rate': double.tryParse(_hourlyRateController.text),
      };

      await ref.read(firestoreServiceProvider).updateUser(uid, updates);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Profile updated!'),
            backgroundColor: AppColors.green),
      );
      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed: $e'),
              backgroundColor: AppColors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.asData?.value;

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        title: const Text('Edit Profile',
            style: TextStyle(color: AppColors.textPrimary)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.pink),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveProfile,
            child: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.pink))
                : const Text('Save',
                    style: TextStyle(
                        color: AppColors.pink, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: !_initialized
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.pink))
          : SafeArea(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile photo
                      Center(
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 50,
                                backgroundColor:
                                    AppColors.pink.withValues(alpha: 0.1),
                                backgroundImage: _selectedImage != null &&
                                        !kIsWeb
                                    ? FileImage(_selectedImage!)
                                        as ImageProvider
                                    : (user?.photoUrl != null &&
                                            user!.photoUrl!.isNotEmpty)
                                        ? NetworkImage(user.photoUrl!)
                                        : null,
                                child: (_selectedImage == null &&
                                        (user?.photoUrl == null ||
                                            user!.photoUrl!.isEmpty))
                                    ? Text(
                                        (user?.name.isNotEmpty == true
                                                ? user!.name[0]
                                                : '?')
                                            .toUpperCase(),
                                        style: const TextStyle(
                                            fontSize: 36,
                                            color: AppColors.pink,
                                            fontWeight: FontWeight.bold),
                                      )
                                    : null,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                      color: AppColors.pink,
                                      shape: BoxShape.circle),
                                  child: const Icon(Icons.camera_alt,
                                      size: 16, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      _SectionLabel('Basic Information'),
                      const SizedBox(height: 12),

                      CustomTextField(
                        controller: _nameController,
                        label: 'Full Name',
                        hint: 'Your full name',
                        prefixIcon: Icons.person_outlined,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Name is required' : null,
                      ),
                      const SizedBox(height: 12),

                      CustomTextField(
                        controller: _phoneController,
                        label: 'Phone Number',
                        hint: '+233 20 000 0000',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 12),

                      CustomTextField(
                        controller: _bioController,
                        label: 'Bio',
                        hint: 'Tell customers about yourself...',
                        prefixIcon: Icons.info_outlined,
                        maxLines: 3,
                      ),

                      const SizedBox(height: 20),
                      _SectionLabel('Location'),
                      const SizedBox(height: 8),
                      const Text(
                        'Your location determines which customers can see your posts.',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12),
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _locationController,
                              label: 'Location',
                              hint: 'e.g. Accra, Kumasi...',
                              prefixIcon: Icons.location_on_outlined,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: _isLocating ? null : _detectLocation,
                            icon: _isLocating
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.pink))
                                : const Icon(Icons.my_location,
                                    color: AppColors.pink),
                            tooltip: 'Use GPS',
                          ),
                        ],
                      ),

                      if (_selectedLocation != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle,
                                  size: 16, color: AppColors.green),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Location set: ${_selectedLocation!.city.isNotEmpty ? _selectedLocation!.city : _selectedLocation!.address}',
                                  style: const TextStyle(
                                      color: AppColors.green, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      if (user?.role == UserRole.craftsman) ...[
                        const SizedBox(height: 20),
                        _SectionLabel('Professional Details'),
                        const SizedBox(height: 12),

                        CustomTextField(
                          controller: _craftController,
                          label: 'Craft / Trade',
                          hint: 'e.g. Carpenter, Electrician',
                          prefixIcon: Icons.build_outlined,
                        ),
                        const SizedBox(height: 12),

                        CustomTextField(
                          controller: _specializationController,
                          label: 'Specialization',
                          hint: 'e.g. Kitchen cabinets, Wiring',
                          prefixIcon: Icons.star_outline,
                        ),
                        const SizedBox(height: 12),

                        CustomTextField(
                          controller: _hourlyRateController,
                          label: 'Hourly Rate (GHS)',
                          hint: 'e.g. 80',
                          prefixIcon: Icons.attach_money,
                          keyboardType: TextInputType.number,
                        ),
                      ],

                      const SizedBox(height: 32),
                      LoadingButton(
                        onPressed: _saveProfile,
                        isLoading: _isLoading,
                        text: 'Save Profile',
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      );
}