import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../user/models/ground_model.dart';
import '../services/owner_ground_service.dart';

class EditGroundScreen extends StatefulWidget {
  final GroundModel ground;

  const EditGroundScreen({super.key, required this.ground});

  @override
  State<EditGroundScreen> createState() => _EditGroundScreenState();
}

class _EditGroundScreenState extends State<EditGroundScreen> {
  final OwnerGroundService _ownerService = OwnerGroundService();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late TextEditingController _openController;
  late TextEditingController _closeController;

  late Map<String, bool> _facilities;
  late bool _isActive;
  bool _isLoading = false;
  bool _isDeleting = false;

  final Map<String, String> _facilityEmojis = {
    'Floodlights': '💡',
    'Parking': '🅿️',
    'Changing Room': '🎽',
    'Shower': '🚿',
    'Cafeteria': '🥤',
    'Practice Nets': '🏏',
    'Scoreboard': '📊',
    'Security': '🔒',
  };

  @override
  void initState() {
    super.initState();
    // Pre-fill everything from the existing ground
    _nameController =
        TextEditingController(text: widget.ground.name);
    _descController =
        TextEditingController(text: widget.ground.description);
    _priceController = TextEditingController(
      text: widget.ground.pricePerHour.toInt().toString(),
    );
    _openController =
        TextEditingController(text: widget.ground.openTime);
    _closeController =
        TextEditingController(text: widget.ground.closeTime);
    _isActive = widget.ground.isActive;

    _facilities = {
      for (final key in _facilityEmojis.keys)
        key: widget.ground.facilities.contains(key),
    };
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _openController.dispose();
    _closeController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final selectedFacilities = _facilities.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    final success = await _ownerService.updateGround(
      widget.ground.id,
      {
        'name': _nameController.text.trim(),
        'description': _descController.text.trim(),
        'pricePerHour':
        double.tryParse(_priceController.text.trim()) ??
            widget.ground.pricePerHour,
        'openTime': _openController.text.trim(),
        'closeTime': _closeController.text.trim(),
        'isActive': _isActive,
        'facilities': selectedFacilities,
      },
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      _showSnack('Ground updated successfully! ✅', AppColors.success);
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) Navigator.pop(context);
    } else {
      _showSnack('Failed to update ground', AppColors.danger);
    }
  }

  Future<void> _deleteGround() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Delete Ground?'),
        content: const Text(
          'This will deactivate your ground listing. Existing bookings will not be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Delete',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isDeleting = true);
    final ok =
    await _ownerService.deleteGround(widget.ground.id);
    if (!mounted) return;
    setState(() => _isDeleting = false);

    if (ok) {
      _showSnack('Ground removed', AppColors.success);
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) Navigator.pop(context);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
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
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Active / Inactive toggle card
                  _buildStatusCard(),
                  const SizedBox(height: 14),

                  // Basic info
                  _buildCard(
                    title: '📝 Basic Information',
                    child: Column(
                      children: [
                        CustomTextField(
                          label: 'Ground Name',
                          hint: 'Ground name',
                          controller: _nameController,
                          validator: (v) =>
                          v!.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          label: 'Description',
                          hint: 'Ground description',
                          controller: _descController,
                          maxLines: 3,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'Price / Hour (₨)',
                                hint: '800',
                                controller: _priceController,
                                keyboardType: TextInputType.number,
                                validator: (v) =>
                                v!.isEmpty ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CustomTextField(
                                label: 'Opens At',
                                hint: '06:00',
                                controller: _openController,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Facilities
                  _buildCard(
                    title: '🏆 Facilities',
                    child: _buildFacilitiesWrap(),
                  ),
                  const SizedBox(height: 20),

                  // Save button
                  PrimaryButton(
                    text: 'Save Changes',
                    onPressed: _saveChanges,
                    isLoading: _isLoading,
                  ),
                  const SizedBox(height: 12),

                  // Delete button
                  PrimaryButton(
                    text: 'Delete Ground',
                    onPressed: _deleteGround,
                    isLoading: _isDeleting,
                    backgroundColor: const Color(0xFFFEE2E2),
                    textColor: AppColors.danger,
                  ),
                  const SizedBox(height: 20),
                ],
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
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Edit Ground',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _isActive
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                _isActive ? '✅' : '❌',
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isActive ? 'Ground is Active' : 'Ground is Inactive',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _isActive
                        ? const Color(0xFF15803D)
                        : AppColors.danger,
                  ),
                ),
                Text(
                  _isActive
                      ? 'Visible to players for booking'
                      : 'Hidden from players',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _isActive,
            activeColor: AppColors.primary,
            onChanged: (v) => setState(() => _isActive = v),
          ),
        ],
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildFacilitiesWrap() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _facilityEmojis.entries.map((entry) {
        final isChecked = _facilities[entry.key] ?? false;
        return GestureDetector(
          onTap: () {
            setState(() => _facilities[entry.key] = !isChecked);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: isChecked
                  ? AppColors.primary.withOpacity(0.1)
                  : const Color(0xFFF0F4F0),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isChecked
                    ? AppColors.primary
                    : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Text(
              '${entry.value} ${entry.key}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isChecked
                    ? AppColors.primary
                    : AppColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}