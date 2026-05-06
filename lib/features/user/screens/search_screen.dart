import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../models/ground_model.dart';
import '../services/ground_service.dart';
import 'ground_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final GroundService _groundService = GroundService();
  final TextEditingController _searchController =
  TextEditingController();

  List<GroundModel> _allGrounds = [];
  List<GroundModel> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  // Active filters
  String? _selectedType;       // Turf / Stadium / Indoor
  double _maxPrice = 5000;
  double _minRating = 0;
  String _sortBy = 'rating';   // rating / price_asc / price_desc

  final List<String> _groundTypes = [
    'All', 'Turf', 'Natural Grass', 'Indoor'
  ];

  @override
  void initState() {
    super.initState();
    _loadAllGrounds();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllGrounds() async {
    setState(() => _isLoading = true);
    final grounds = await _groundService.getAllGrounds();
    if (mounted) {
      setState(() {
        _allGrounds = grounds;
        _results = grounds;
        _isLoading = false;
        _hasSearched = true;
      });
    }
  }

  // Apply all active filters + search query together
  void _applyFilters() {
    final query = _searchController.text.toLowerCase().trim();

    List<GroundModel> filtered = _allGrounds.where((ground) {
      // Search filter
      final matchesSearch = query.isEmpty ||
          ground.name.toLowerCase().contains(query) ||
          ground.area.toLowerCase().contains(query) ||
          ground.city.toLowerCase().contains(query);

      // Type filter
      final matchesType = _selectedType == null ||
          _selectedType == 'All' ||
          ground.groundType == _selectedType;

      // Price filter
      final matchesPrice =
          ground.pricePerHour <= _maxPrice;

      // Rating filter
      final matchesRating = ground.rating >= _minRating;

      return matchesSearch &&
          matchesType &&
          matchesPrice &&
          matchesRating;
    }).toList();

    // Sort results
    switch (_sortBy) {
      case 'rating':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'price_asc':
        filtered.sort(
              (a, b) => a.pricePerHour.compareTo(b.pricePerHour),
        );
        break;
      case 'price_desc':
        filtered.sort(
              (a, b) => b.pricePerHour.compareTo(a.pricePerHour),
        );
        break;
    }

    setState(() => _results = filtered);
  }

  // Opens the filter bottom sheet
  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FilterSheet(
        selectedType: _selectedType,
        maxPrice: _maxPrice,
        minRating: _minRating,
        sortBy: _sortBy,
        groundTypes: _groundTypes,
        onApply: (type, price, rating, sort) {
          setState(() {
            _selectedType = type;
            _maxPrice = price;
            _minRating = rating;
            _sortBy = sort;
          });
          _applyFilters();
        },
        onReset: () {
          setState(() {
            _selectedType = null;
            _maxPrice = 5000;
            _minRating = 0;
            _sortBy = 'rating';
          });
          _applyFilters();
        },
      ),
    );
  }

  // Count how many filters are active
  int get _activeFilterCount {
    int count = 0;
    if (_selectedType != null && _selectedType != 'All') count++;
    if (_maxPrice < 5000) count++;
    if (_minRating > 0) count++;
    if (_sortBy != 'rating') count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildSearchHeader(),
          _buildActiveFiltersRow(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildResultsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F4F0),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_back_rounded),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Search input
                  Expanded(
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F4F0),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 12),
                          Icon(
                            Icons.search_rounded,
                            color: AppColors.textHint,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              autofocus: true,
                              onChanged: (_) => _applyFilters(),
                              decoration: InputDecoration(
                                hintText:
                                'Search grounds, areas...',
                                hintStyle: TextStyle(
                                  color: AppColors.textHint,
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                fillColor: Colors.transparent,
                                filled: false,
                              ),
                            ),
                          ),
                          if (_searchController.text.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                _applyFilters();
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Icon(
                                  Icons.close_rounded,
                                  color: AppColors.textHint,
                                  size: 18,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Filter button with badge
                  GestureDetector(
                    onTap: _showFilterSheet,
                    child: Stack(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: _activeFilterCount > 0
                                ? AppColors.primary
                                : const Color(0xFFF0F4F0),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            color: _activeFilterCount > 0
                                ? Colors.white
                                : AppColors.textSecondary,
                            size: 20,
                          ),
                        ),
                        if (_activeFilterCount > 0)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: const BoxDecoration(
                                color: AppColors.warning,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '$_activeFilterCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveFiltersRow() {
    if (_activeFilterCount == 0) return const SizedBox();

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            if (_selectedType != null && _selectedType != 'All')
              _filterChip('🏏 $_selectedType'),
            if (_maxPrice < 5000)
              _filterChip('💰 Max ₨${_maxPrice.toInt()}'),
            if (_minRating > 0)
              _filterChip('⭐ ${_minRating.toStringAsFixed(1)}+'),
            if (_sortBy != 'rating')
              _filterChip(
                _sortBy == 'price_asc'
                    ? '↑ Price'
                    : '↓ Price',
              ),
            GestureDetector(
              onTap: () {
                setState(() {
                  _selectedType = null;
                  _maxPrice = 5000;
                  _minRating = 0;
                  _sortBy = 'rating';
                });
                _applyFilters();
              },
              child: Container(
                margin: const EdgeInsets.only(left: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Clear All',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.danger,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildResultsList() {
    if (!_hasSearched) return const SizedBox();

    if (_results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔍', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 14),
            const Text(
              'No grounds found',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try different filters or keywords',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textHint,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Results count bar
        Container(
          width: double.infinity,
          color: const Color(0xFFF0F4F0),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          child: Text(
            '${_results.length} ground${_results.length != 1 ? 's' : ''} found',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _results.length,
            itemBuilder: (context, index) {
              return _buildResultCard(_results[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard(GroundModel ground) {
    final colors = _getColors(ground.groundType);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GroundDetailScreen(ground: ground),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0x1F1A7F5A),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left thumbnail
            Container(
              width: 96,
              height: 100,
              decoration: BoxDecoration(
                gradient:
                LinearGradient(colors: colors),
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(20),
                ),
              ),
              child: Center(
                child: Text(
                  _getEmoji(ground.groundType),
                  style: const TextStyle(fontSize: 36),
                ),
              ),
            ),

            // Right info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ground.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F1F15),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 12,
                          color: AppColors.textHint,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            ground.location,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textHint,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Tags
                    Wrap(
                      spacing: 4,
                      children: [
                        _tag(ground.groundType),
                        if (ground.facilities.isNotEmpty)
                          _tag(ground.facilities.first),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.star_rounded,
                              size: 13,
                              color: AppColors.warning,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              ground.rating > 0
                                  ? '${ground.rating.toStringAsFixed(1)} (${ground.totalReviews})'
                                  : 'No reviews',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text:
                                '₨${ground.pricePerHour.toInt()}',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                              TextSpan(
                                text: '/hr',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textHint,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }

  List<Color> _getColors(String type) {
    switch (type) {
      case 'Turf':
        return [
          const Color(0xFF0A3322),
          const Color(0xFF1A7F5A)
        ];
      case 'Stadium':
        return [
          const Color(0xFF0D2137),
          const Color(0xFF1E4D8C)
        ];
      case 'Indoor':
        return [
          const Color(0xFF0A2B33),
          const Color(0xFF0E6B7A)
        ];
      default:
        return [
          const Color(0xFF2D1B4E),
          const Color(0xFF6B46C1)
        ];
    }
  }

  String _getEmoji(String type) {
    switch (type) {
      case 'Turf':
        return '🌿';
      case 'Stadium':
        return '🏟️';
      case 'Indoor':
        return '🏠';
      default:
        return '🏏';
    }
  }
}

// ──────────────────────────────────────────────
// FILTER BOTTOM SHEET
// Separate widget to keep the main screen clean
// ──────────────────────────────────────────────
class _FilterSheet extends StatefulWidget {
  final String? selectedType;
  final double maxPrice;
  final double minRating;
  final String sortBy;
  final List<String> groundTypes;
  final Function(String?, double, double, String) onApply;
  final VoidCallback onReset;

  const _FilterSheet({
    required this.selectedType,
    required this.maxPrice,
    required this.minRating,
    required this.sortBy,
    required this.groundTypes,
    required this.onApply,
    required this.onReset,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String? _type;
  late double _maxPrice;
  late double _minRating;
  late String _sortBy;

  @override
  void initState() {
    super.initState();
    _type = widget.selectedType;
    _maxPrice = widget.maxPrice;
    _minRating = widget.minRating;
    _sortBy = widget.sortBy;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Filters',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F1F15),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _type = null;
                    _maxPrice = 5000;
                    _minRating = 0;
                    _sortBy = 'rating';
                  });
                },
                child: Text(
                  'Reset',
                  style: TextStyle(color: AppColors.danger),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Ground type
          _sectionLabel('Ground Type'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: widget.groundTypes.map((type) {
              final isSelected = _type == type ||
                  (type == 'All' && _type == null);
              return GestureDetector(
                onTap: () => setState(() {
                  _type = type == 'All' ? null : type;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFFF0F4F0),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    type,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          // Max price slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionLabel('Max Price'),
              Text(
                '₨${_maxPrice.toInt()}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              thumbColor: AppColors.primary,
              inactiveTrackColor: const Color(0xFFE0E0E0),
              trackHeight: 4,
            ),
            child: Slider(
              value: _maxPrice,
              min: 200,
              max: 5000,
              divisions: 48,
              onChanged: (v) => setState(() => _maxPrice = v),
            ),
          ),

          const SizedBox(height: 8),

          // Min rating
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionLabel('Minimum Rating'),
              Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: AppColors.warning,
                    size: 16,
                  ),
                  Text(
                    ' ${_minRating.toStringAsFixed(1)}+',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.warning,
              thumbColor: AppColors.warning,
              inactiveTrackColor: const Color(0xFFE0E0E0),
              trackHeight: 4,
            ),
            child: Slider(
              value: _minRating,
              min: 0,
              max: 5,
              divisions: 10,
              onChanged: (v) => setState(() => _minRating = v),
            ),
          ),

          const SizedBox(height: 8),

          // Sort by
          _sectionLabel('Sort By'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _sortChip('⭐ Top Rated', 'rating'),
              _sortChip('💰 Price: Low', 'price_asc'),
              _sortChip('💰 Price: High', 'price_desc'),
            ],
          ),

          const SizedBox(height: 24),

          // Apply button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                widget.onApply(
                  _type,
                  _maxPrice,
                  _minRating,
                  _sortBy,
                );
              },
              child: const Text('Apply Filters'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Color(0xFF0F1F15),
      ),
    );
  }

  Widget _sortChip(String label, String value) {
    final isSelected = _sortBy == value;
    return GestureDetector(
      onTap: () => setState(() => _sortBy = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : const Color(0xFFF0F4F0),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? Colors.white
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}