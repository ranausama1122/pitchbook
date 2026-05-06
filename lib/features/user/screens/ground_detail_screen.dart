import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../models/ground_model.dart';
import 'booking_screen.dart';

// ── Added Step 6 Import ───────────────────
import 'reviews_screen.dart';

class GroundDetailScreen extends StatelessWidget {
  final GroundModel ground;

  const GroundDetailScreen({super.key, required this.ground});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildHeroSliver(context),
              SliverToBoxAdapter(child: _buildBody(context)),
            ],
          ),
          // Book Now button at the bottom
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBookButton(context),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSliver(BuildContext context) {
    final colors = _getGroundColors(ground.groundType);

    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: Color(colors[1].value),
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
      ),
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.25),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.25),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.favorite_border_rounded, color: Colors.white, size: 20),
            onPressed: () {},
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Center(
                child: Text(
                  _getGroundEmoji(ground.groundType),
                  style: const TextStyle(fontSize: 80),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.5),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ground.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: Colors.white70,
                          size: 14,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          ground.address,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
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
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatsRow(),
          const SizedBox(height: 20),
          _buildSection('About', _buildAbout()),
          const SizedBox(height: 20),
          _buildSection('Facilities', _buildFacilities()),
          const SizedBox(height: 20),
          _buildSection('Opening Hours', _buildHours()),
          const SizedBox(height: 20),
          _buildReviewsPlaceholder(context),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _statPill('${ground.rating > 0 ? ground.rating.toStringAsFixed(1) : "New"}', 'Rating'),
        const SizedBox(width: 10),
        _statPill('${ground.totalReviews}', 'Reviews'),
        const SizedBox(width: 10),
        _statPill(ground.groundType, 'Type'),
        const SizedBox(width: 10),
        _statPill('✅', 'Verified'),
      ],
    );
  }

  Widget _statPill(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F4F0),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: AppColors.textHint,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F1F15),
          ),
        ),
        const SizedBox(height: 10),
        content,
      ],
    );
  }

  Widget _buildAbout() {
    return Text(
      ground.description.isEmpty
          ? 'A professional cricket ground with excellent facilities for all your cricket needs.'
          : ground.description,
      style: TextStyle(
        fontSize: 14,
        color: AppColors.textSecondary,
        height: 1.65,
      ),
    );
  }

  Widget _buildFacilities() {
    if (ground.facilities.isEmpty) {
      return Text(
        'No facilities listed',
        style: TextStyle(color: AppColors.textHint, fontSize: 13),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ground.facilities.map((facility) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F4F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${_facilityEmoji(facility)} $facility',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4A6355),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHours() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4F0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule_rounded, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Text(
            'Opens ${ground.openTime} AM — Closes ${ground.closeTime} PM',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F1F15),
            ),
          ),
        ],
      ),
    );
  }

  // ── UPDATED STEP 6 REVIEWS SECTION ──────────────────────
  Widget _buildReviewsPlaceholder(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Reviews & Ratings',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F1F15),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    // FIXED: Changed groundId to ground
                    builder: (_) => ReviewsScreen(ground: ground),
                  ),
                );
              },
              child: Text(
                'See All',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                // FIXED: Changed groundId to ground
                builder: (_) => ReviewsScreen(ground: ground),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F4F0),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Text('⭐', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ground.rating > 0
                            ? '${ground.rating.toStringAsFixed(1)} out of 5'
                            : 'No reviews yet',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F1F15),
                        ),
                      ),
                      Text(
                        '${ground.totalReviews} reviews · Tap to see all',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textHint,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBookButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0x1F1A7F5A))),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '₨${ground.pricePerHour.toInt()}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              Text(
                'per hour',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookingScreen(ground: ground),
                    ),
                  );
                },
                child: const Text('Book Now'),
              ),
            ),
          ),
        ],
      ),
    );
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

  String _facilityEmoji(String facility) {
    switch (facility) {
      case 'Floodlights': return '💡';
      case 'Parking': return '🅿️';
      case 'Changing Room': return '🎽';
      case 'Shower': return '🚿';
      case 'Cafeteria': return '🥤';
      case 'Practice Nets': return '🏏';
      default: return '✅';
    }
  }
}