import 'dart:io'; // Required for File
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/image_service.dart'; // Import your image service
import '../../auth/services/auth_provider.dart';
import '../../user/models/ground_model.dart';
import '../services/owner_ground_service.dart';

class AddGroundScreen extends StatefulWidget {
  const AddGroundScreen({super.key});

  @override
  State<AddGroundScreen> createState() => _AddGroundScreenState();
}

class _AddGroundScreenState extends State<AddGroundScreen> {
  final _formKey = GlobalKey<FormState>();
  final OwnerGroundService _ownerService = OwnerGroundService();

  // Form controllers
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _cityController = TextEditingController();
  final _areaController = TextEditingController();
  final _addressController = TextEditingController();
  final _priceController = TextEditingController();
  final _openTimeController = TextEditingController(text: '06:00');
  final _closeTimeController = TextEditingController(text: '23:00');

  String _selectedType = 'Turf';
  bool _isLoading = false;

  // FIX: Store picked images as File objects
  final List<File> _pickedImages = [];

  // Track which facilities are selected
  final Map<String, bool> _facilities = {
    'Floodlights': false,
    'Parking': false,
    'Changing Room': false,
    'Shower': false,
    'Cafeteria': false,
    'Practice Nets': false,
    'Scoreboard': false,
    'Security': false,
  };

  final List<String> _groundTypes = ['Turf', 'Natural Grass', 'Indoor'];

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _cityController.dispose();
    _areaController.dispose();
    _addressController.dispose();
    _priceController.dispose();
    _openTimeController.dispose();
    _closeTimeController.dispose();
    super.dispose();
  }

  List<String> get _selectedFacilities => _facilities.entries
      .where((e) => e.value)
      .map((e) => e.key)
      .toList();

  Future<void> _submitGround() async {
    if (!_formKey.currentState!.validate()) return;

    if (_pickedImages.isEmpty) {
      _showSnack('Please upload at least one photo', AppColors.warning);
      return;
    }

    if (_selectedFacilities.isEmpty) {
      _showSnack('Please select at least one facility', AppColors.warning);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final ownerId = context.read<AuthProvider>().currentUser?.uid ?? '';

      // NOTE: In the next step, you will implement the actual Firebase Storage upload
      // logic here to convert _pickedImages into a List<String> of URLs.
      List<String> uploadedUrls = [];

      // For now, we proceed with an empty list or your service logic
      final ground = GroundModel(
        id: '',
        ownerId: ownerId,
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        city: _cityController.text.trim(),
        area: _areaController.text.trim(),
        address: _addressController.text.trim(),
        pricePerHour: double.tryParse(_priceController.text.trim()) ?? 0,
        groundType: _selectedType,
        facilities: _selectedFacilities,
        imageUrls: uploadedUrls,
        openTime: _openTimeController.text.trim(),
        closeTime: _closeTimeController.text.trim(),
        isActive: true,
        createdAt: DateTime.now(),
      );

      final result = await _ownerService.addGround(ground);

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (result['success'] == true) {
        _showSnack('Ground added successfully! 🏟️', AppColors.success);
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) Navigator.pop(context);
      } else {
        _showSnack(result['message'] ?? 'Failed to add ground', AppColors.danger);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnack('An error occurred: $e', AppColors.danger);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F0),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildCard(
                      title: '📸 Ground Photos',
                      child: _buildPhotoUpload(),
                    ),
                    const SizedBox(height: 14),
                    _buildCard(
                      title: '📝 Basic Information',
                      child: _buildBasicInfo(),
                    ),
                    const SizedBox(height: 14),
                    _buildCard(
                      title: '📍 Location Details',
                      child: _buildLocationInfo(),
                    ),
                    const SizedBox(height: 14),
                    _buildCard(
                      title: '⚙️ Ground Settings',
                      child: _buildSettings(),
                    ),
                    const SizedBox(height: 14),
                    _buildCard(
                      title: '🏆 Facilities',
                      child: _buildFacilities(),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      text: 'Publish Ground 🏟️',
                      onPressed: _submitGround,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A1628), Color(0xFF1E3A6E)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Add New Ground',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F1F15),
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildPhotoUpload() {
    return Column(
      children: [
        GestureDetector(
          onTap: () async {
            final List<File> images = await ImageService.pickMultipleImages();
            if (images.isNotEmpty) {
              setState(() {
                _pickedImages.addAll(images);
              });
            }
          },
          child: Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F4F0),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.3),
                width: 2,
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_upload_outlined, color: AppColors.primary, size: 28),
                const SizedBox(height: 6),
                Text(
                  'Tap to Upload Ground Photos',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  'JPG, PNG · Max 10 photos',
                  style: TextStyle(fontSize: 11, color: AppColors.textHint),
                ),
              ],
            ),
          ),
        ),
        if (_pickedImages.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _pickedImages.length,
              itemBuilder: (context, index) {
                return Stack(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(
                          image: FileImage(_pickedImages[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 12,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _pickedImages.removeAt(index);
                          });
                        },
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 12, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBasicInfo() {
    return Column(
      children: [
        CustomTextField(
          label: 'Ground Name',
          hint: 'e.g. Green Valley Cricket Ground',
          controller: _nameController,
          validator: (v) => v!.isEmpty ? 'Required' : null,
        ),
        const SizedBox(height: 14),
        CustomTextField(
          label: 'Description',
          hint: 'Describe your ground facilities and features...',
          controller: _descController,
          maxLines: 3,
          validator: (v) => v!.isEmpty ? 'Required' : null,
        ),
      ],
    );
  }

  Widget _buildLocationInfo() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                label: 'City',
                hint: 'Lahore',
                controller: _cityController,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                label: 'Area',
                hint: 'DHA Phase 5',
                controller: _areaController,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        CustomTextField(
          label: 'Full Address',
          hint: 'Street 12, DHA Phase 5, Lahore',
          controller: _addressController,
          validator: (v) => v!.isEmpty ? 'Required' : null,
        ),
      ],
    );
  }

  Widget _buildSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                label: 'Price / Hour (₨)',
                hint: '800',
                controller: _priceController,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v!.isEmpty) return 'Required';
                  if (double.tryParse(v) == null) return 'Enter valid number';
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GROUND TYPE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textHint,
                      letterSpacing: 0.08,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F4F0),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedType,
                        isExpanded: true,
                        items: _groundTypes
                            .map((t) => DropdownMenuItem(
                          value: t,
                          child: Text(t, style: const TextStyle(fontSize: 14)),
                        ))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedType = v!),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                label: 'Opens At',
                hint: '06:00',
                controller: _openTimeController,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                label: 'Closes At',
                hint: '23:00',
                controller: _closeTimeController,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFacilities() {
    final facilityKeys = _facilities.keys.toList();
    final emojis = {
      'Floodlights': '💡',
      'Parking': '🅿️',
      'Changing Room': '🎽',
      'Shower': '🚿',
      'Cafeteria': '🥤',
      'Practice Nets': '🏏',
      'Scoreboard': '📊',
      'Security': '🔒',
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: facilityKeys.map((facility) {
        final isChecked = _facilities[facility]!;
        return GestureDetector(
          onTap: () {
            setState(() {
              _facilities[facility] = !isChecked;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isChecked
                  ? AppColors.primary.withOpacity(0.1)
                  : const Color(0xFFF0F4F0),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isChecked ? AppColors.primary : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Text(
              '${emojis[facility]} $facility',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isChecked ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}