import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/services/auth_provider.dart';
import '../models/ground_model.dart';
import '../services/ground_service.dart';
import 'ground_detail_screen.dart';
import 'my_bookings_screen.dart';

// ── Added Step 5 Imports ───────────────────
import 'search_screen.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final GroundService _groundService = GroundService();
  final TextEditingController _searchController = TextEditingController();

  List<GroundModel> _allGrounds = [];
  List<GroundModel> _filteredGrounds = [];
  bool _isLoading = true;
  String _selectedCategory = 'All';
  int _selectedNavIndex = 0;

  final List<String> _categories = [
    'All', 'Turf', 'Stadium', 'Indoor', 'Top Rated'
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _loadGrounds();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadGrounds() async {
    setState(() => _isLoading = true);
    final grounds = await _groundService.getAllGrounds();
    if (mounted) {
      setState(() {
        _allGrounds = grounds;
        _filteredGrounds = grounds;
        _isLoading = false;
      });
    }
  }

  void _filterByCategory(String category) {
    setState(() {
      _selectedCategory = category;
      if (category == 'All') {
        _filteredGrounds = _allGrounds;
      } else if (category == 'Top Rated') {
        _filteredGrounds = _allGrounds
            .where((g) => g.rating >= 4.5)
            .toList();
      } else {
        _filteredGrounds = _allGrounds
            .where((g) => g.groundType == category)
            .toList();
      }
    });
  }

  void _onSearch(String query) {
    if (query.isEmpty) {
      setState(() => _filteredGrounds = _allGrounds);
      return;
    }
    final lower = query.toLowerCase();
    setState(() {
      _filteredGrounds = _allGrounds.where((g) {
        return g.name.toLowerCase().contains(lower) ||
            g.area.toLowerCase().contains(lower) ||
            g.city.toLowerCase().contains(lower);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Column(
            children: [
              _buildHeader(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadGrounds,
                  color: AppColors.primary,
                  child: _buildBody(),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBottomNav(),
          ),
        ],
      ),
    );
  }

  // ── GREEN HEADER ─────────────────────────
  Widget _buildHeader() {
    final user = context.watch<AuthProvider>().currentUser;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A3322), Color(0xFF1A7F5A)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getGreeting(),
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${user?.firstName ?? 'Player'} 👋',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              color: Colors.white.withOpacity(0.7),
                              size: 13,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Lahore, Punjab',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Avatar - Now linked to Profile Screen
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProfileScreen()),
                      );
                    },
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSearchBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(
            Icons.search_rounded,
            color: Colors.white.withOpacity(0.7),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: _onSearch,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search grounds, areas...',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.55),
                  fontSize: 14,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(6),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.tune_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 90),
      children: [
        const SizedBox(height: 20),
        _buildCategoryChips(),
        const SizedBox(height: 20),
        _buildSectionHeader('Featured Grounds', onTap: () {}),
        const SizedBox(height: 12),
        _buildFeaturedGrounds(),
        const SizedBox(height: 24),
        _buildSectionHeader('Nearby Grounds', onTap: () {}),
        const SizedBox(height: 12),
        _buildNearbyGrounds(),
      ],
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isActive = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => _filterByCategory(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : const Color(0xFFF0F4F0),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Center(
                child: Text(
                  cat,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isActive ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, {required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F1F15),
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              'See All',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedGrounds() {
    if (_isLoading) {
      return SizedBox(
        height: 210,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: 3,
          itemBuilder: (_, __) => _buildGroundCardSkeleton(),
        ),
      );
    }
    if (_filteredGrounds.isEmpty) return _buildEmptyState();

    return SizedBox(
      height: 210,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filteredGrounds.length > 5 ? 5 : _filteredGrounds.length,
        itemBuilder: (context, index) {
          return _buildFeaturedCard(_filteredGrounds[index]);
        },
      ),
    );
  }

  Widget _buildFeaturedCard(GroundModel ground) {
    final colors = _getGroundColors(ground.groundType);
    return GestureDetector(
      onTap: () => _goToDetail(ground),
      child: Container(
        width: 210,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      _getGroundEmoji(ground.groundType),
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded, size: 13, color: AppColors.warning),
                          const SizedBox(width: 3),
                          Text(
                            ground.rating > 0 ? ground.rating.toStringAsFixed(1) : 'New',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ground.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F1F15),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded, size: 12, color: AppColors.textHint),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          ground.location,
                          style: TextStyle(fontSize: 11, color: AppColors.textHint),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.star_rounded, size: 13, color: AppColors.warning),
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
                              text: '₨${ground.pricePerHour.toInt()}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            TextSpan(
                              text: '/hr',
                              style: TextStyle(fontSize: 10, color: AppColors.textHint),
                            ),
                          ],
                        ),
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

  Widget _buildNearbyGrounds() {
    if (_isLoading) {
      return Column(children: List.generate(3, (_) => _buildListCardSkeleton()));
    }
    if (_filteredGrounds.isEmpty) return const SizedBox();
    return Column(
      children: _filteredGrounds.map((ground) => _buildNearbyCard(ground)).toList(),
    );
  }

  Widget _buildNearbyCard(GroundModel ground) {
    final colors = _getGroundColors(ground.groundType);
    return GestureDetector(
      onTap: () => _goToDetail(ground),
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F4F0),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  _getGroundEmoji(ground.groundType),
                  style: const TextStyle(fontSize: 26),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ground.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F1F15),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '⭐ ${ground.rating > 0 ? ground.rating.toStringAsFixed(1) : "New"} · ${ground.location}',
                    style: TextStyle(fontSize: 12, color: AppColors.textHint),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₨${ground.pricePerHour.toInt()}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  '/hr',
                  style: TextStyle(fontSize: 11, color: AppColors.textHint),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroundCardSkeleton() {
    return Container(
      width: 210,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _buildListCardSkeleton() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      height: 70,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Text('🏏', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            'No grounds found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Try a different search or category',
            style: TextStyle(fontSize: 13, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }

  // ── UPDATED STEP 5 BOTTOM NAV ────────────────────────────
  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              _navItem(0, Icons.home_rounded, 'Home',
                  onTap: () => setState(() => _selectedNavIndex = 0)),

              _navItem(1, Icons.search_rounded, 'Search',
                  onTap: () {
                    setState(() => _selectedNavIndex = 1);
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const SearchScreen()));
                  }),

              _navItem(2, Icons.calendar_month_rounded, 'Bookings',
                  onTap: () {
                    setState(() => _selectedNavIndex = 2);
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const MyBookingsScreen()));
                  }),

              _navItem(3, Icons.notifications_rounded, 'Alerts',
                  onTap: () {
                    setState(() => _selectedNavIndex = 3);
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const NotificationsScreen()));
                  }),

              _navItem(4, Icons.person_rounded, 'Profile',
                  onTap: () {
                    setState(() => _selectedNavIndex = 4);
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ProfileScreen()));
                  }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label, {required VoidCallback onTap}) {
    final isActive = _selectedNavIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? AppColors.primary : AppColors.textHint,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.primary : AppColors.textHint,
              ),
            ),
            if (isActive) ...[
              const SizedBox(height: 3),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── HELPERS ───────────────────────────────
  void _goToDetail(GroundModel ground) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GroundDetailScreen(ground: ground)),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning ☀️';
    if (hour < 17) return 'Good Afternoon 🌤️';
    return 'Good Evening 🌙';
  }

  List<Color> _getGroundColors(String type) {
    switch (type) {
      case 'Turf':
        return [const Color(0xFF0A3322), const Color(0xFF1A7F5A)];
      case 'Stadium':
        return [const Color(0xFF0D2137), const Color(0xFF1E4D8C)];
      case 'Indoor':
        return [const Color(0xFF0A2B33), const Color(0xFF0E6B7A)];
      default:
        return [const Color(0xFF2D1B4E), const Color(0xFF6B46C1)];
    }
  }

  String _getGroundEmoji(String type) {
    switch (type) {
      case 'Turf': return '🌿';
      case 'Stadium': return '🏟️';
      case 'Indoor': return '🏠';
      default: return '🏏';
    }
  }
}