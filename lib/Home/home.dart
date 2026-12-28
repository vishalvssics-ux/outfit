import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_outfit/models/outfit_model.dart';
import 'package:flutter_outfit/navigation/main_navigation.dart';
import 'package:flutter_outfit/providers/auth_provider.dart';
import 'package:flutter_outfit/providers/home_provider.dart';

class OutfitHomeScreen extends StatefulWidget {
  const OutfitHomeScreen({
    super.key,
    this.showBottomNav = true,
    this.onTabSelected,
  });

  final bool showBottomNav;
  final ValueChanged<int>? onTabSelected;

  @override
  State<OutfitHomeScreen> createState() => _OutfitHomeScreenState();
}

class _OutfitHomeScreenState extends State<OutfitHomeScreen> {
  static const Color _forestGreen = Color(0xFF1B3B2B);
  static const Color _peachBadge = Color(0xFFF9DCD2);
  static const Color _peachText = Color(0xFF8C4A32);
  static const Color _cardBorder = Color(0xFFE6E6E6);
  static const Color _textDark = Color(0xFF1A1A1A);
  static const Color _textMuted = Color(0xFF666666);
  static const Color _background = Color(0xFFFBFBFB);

  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HomeProvider>().fetchHomeDashboard();
    });
  }

  void _navigateToTab(int index) {
    if (widget.onTabSelected != null) {
      widget.onTabSelected!(index);
      return;
    }
    if (index == _selectedIndex) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => MainNavigationScreen(initialIndex: index),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _showAllPairingsSheet() async {
    final homeProvider = context.read<HomeProvider>();
    await homeProvider.fetchAllPairings();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final pairings = context.watch<HomeProvider>().allPairings;
        return Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'All Closet Pairings',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 12),
              if (pairings.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: Text('No pairings found yet')),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: pairings.length,
                    itemBuilder: (context, index) {
                      final p = pairings[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFECEAE4),
                          child: Icon(
                            Icons.checkroom_outlined,
                            color: _forestGreen,
                          ),
                        ),
                        title: Text(p.title),
                        subtitle: Text(p.subtitle),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(String weatherDisplay, String greeting) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.wb_sunny_outlined,
                    size: 16,
                    color: Color(0xFFD98A2B),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    weatherDisplay,
                    style: const TextStyle(
                      fontSize: 12,
                      color: _textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                greeting,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => _navigateToTab(3),
          child: const CircleAvatar(
            radius: 23,
            backgroundColor: Color(0xFFE5E2DC),
            child: Icon(
              Icons.person,
              color: _textDark,
              size: 25,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScanBanner() {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _navigateToTab(1),
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: _forestGreen,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Scan today's outfit",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Detect garments and get instant styling pairings.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFFD8E2DC),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 45,
              width: 45,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt_outlined,
                color: _forestGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: _textDark,
      ),
    );
  }

  Widget _buildImagePlaceholder({
    required String title,
    required IconData icon,
    required double height,
  }) {
    return Container(
      height: height,
      width: double.infinity,
      color: const Color(0xFFECEAE4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 30, color: _textMuted),
          const SizedBox(height: 7),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: _textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutfitTag(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          color: _textDark,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildOutfitCard(OutfitModel? pick) {
    final title = pick?.title ?? 'Sage Linen Studio';
    final subtitle =
        pick?.subtitle ?? '3 items from your closet · Studio casual';
    final description = pick?.description ??
        'Sage blazer, white tee, cream trousers, tan loafers & watch';
    final tags = (pick != null && pick.itemTags.isNotEmpty)
        ? pick.itemTags
        : const ['Sage Blazer', 'Cream Trouser', 'Tan Loafer'];
    final isSaved = pick?.isSaved ?? false;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImagePlaceholder(
            title: description,
            icon: Icons.checkroom_outlined,
            height: 190,
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: _textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        final saved = await context
                            .read<HomeProvider>()
                            .toggleSaveTodaysPick();
                        if (!mounted) return;
                        if (saved != null) {
                          _showMessage(
                            saved
                                ? 'Outfit saved successfully'
                                : 'Outfit removed from saved',
                          );
                        }
                      },
                      child: Container(
                        height: 38,
                        width: 38,
                        decoration: BoxDecoration(
                          color: isSaved ? _forestGreen : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _cardBorder),
                        ),
                        child: Icon(
                          isSaved ? Icons.bookmark : Icons.bookmark_border,
                          color: isSaved ? Colors.white : _textDark,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tags.map(_buildOutfitTag).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchBadge(int score) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _peachBadge,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        '$score% Match',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _peachText,
        ),
      ),
    );
  }

  Widget _buildPairCard({
    required String title,
    required String subtitle,
    required String imageTitle,
    required IconData icon,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showMessage('Opened $title'),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _cardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImagePlaceholder(
                title: imageTitle,
                icon: icon,
                height: 125,
              ),
              Padding(
                padding: const EdgeInsets.all(11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: _textMuted,
                      ),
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

  Widget _buildStatCard({required String value, required String title}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: _cardBorder),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 11, color: _textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (index) {
        setState(() => _selectedIndex = index);
        _navigateToTab(index);
      },
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: _forestGreen,
      unselectedItemColor: _textMuted,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.camera_alt_outlined),
          activeIcon: Icon(Icons.camera_alt),
          label: 'Scan',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.checkroom_outlined),
          activeIcon: Icon(Icons.checkroom),
          label: 'Closet',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeProvider = context.watch<HomeProvider>();
    final authUser = context.watch<AuthProvider>().user;
    final dashboard = homeProvider.dashboard;

    final fallbackFirstName =
        (authUser?.fullName ?? 'Maya').trim().split(' ').first;
    final greeting = dashboard?.greeting ?? 'Good morning, $fallbackFirstName';
    final weatherDisplay =
        dashboard?.weather.display ?? '18°C · Mild & Sunny';
    final pick = dashboard?.todaysPick;
    final pairings = dashboard?.closetPairings ?? const [];
    final snapshot = dashboard?.wardrobeSnapshot ?? const WardrobeSnapshot();

    final firstPair = pairings.isNotEmpty
        ? pairings[0]
        : const PairingModel(
            id: '',
            title: 'Terracotta Knit Polo',
            subtitle: 'Matches 8 bottoms',
            category: 'Tops',
            color: 'Terracotta',
          );
    final secondPair = pairings.length > 1
        ? pairings[1]
        : const PairingModel(
            id: '',
            title: 'Olive Trench Coat',
            subtitle: 'Matches 11 looks',
            category: 'Outerwear',
            color: 'Olive',
          );

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: RefreshIndicator(
          color: _forestGreen,
          onRefresh: () => context.read<HomeProvider>().fetchHomeDashboard(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 15, 18, 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(weatherDisplay, greeting),
                if (homeProvider.isLoading && dashboard == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: LinearProgressIndicator(color: _forestGreen),
                  ),
                const SizedBox(height: 20),
                _buildScanBanner(),
                const SizedBox(height: 23),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionTitle("Today's AI outfit pick"),
                    _buildMatchBadge(pick?.matchScore ?? 96),
                  ],
                ),
                const SizedBox(height: 12),
                _buildOutfitCard(pick),
                const SizedBox(height: 23),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionTitle('Pairs with your closet'),
                    GestureDetector(
                      onTap: _showAllPairingsSheet,
                      child: const Text(
                        'See all',
                        style: TextStyle(
                          fontSize: 12,
                          color: _textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildPairCard(
                      title: firstPair.title,
                      subtitle: firstPair.subtitle,
                      imageTitle: firstPair.title,
                      icon: Icons.checkroom_outlined,
                    ),
                    const SizedBox(width: 12),
                    _buildPairCard(
                      title: secondPair.title,
                      subtitle: secondPair.subtitle,
                      imageTitle: secondPair.title,
                      icon: Icons.dry_cleaning_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 23),
                _buildSectionTitle('Wardrobe snapshot'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStatCard(
                      value: '${snapshot.items}',
                      title: 'Items',
                    ),
                    const SizedBox(width: 10),
                    _buildStatCard(
                      value: '${snapshot.outfits}',
                      title: 'Outfits',
                    ),
                    const SizedBox(width: 10),
                    _buildStatCard(
                      value: snapshot.wornDisplay,
                      title: 'Worn',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar:
          widget.showBottomNav ? _buildBottomNavigation() : null,
    );
  }
}
