import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_outfit/models/scan_model.dart';
import 'package:flutter_outfit/navigation/main_navigation.dart';
import 'package:flutter_outfit/providers/closet_provider.dart';
import 'package:flutter_outfit/providers/scan_provider.dart';

class OutfitScannerScreen extends StatefulWidget {
  const OutfitScannerScreen({
    super.key,
    this.showBottomNav = true,
    this.onTabSelected,
  });

  final bool showBottomNav;
  final ValueChanged<int>? onTabSelected;

  @override
  State<OutfitScannerScreen> createState() => _OutfitScannerScreenState();
}

class _OutfitScannerScreenState extends State<OutfitScannerScreen> {
  static const Color _forestGreen = Color(0xFF1B3B2B);
  static const Color _peachBadge = Color(0xFFF9DCD2);
  static const Color _peachText = Color(0xFF8C4A32);
  static const Color _cardBorder = Color(0xFFE5E5E5);
  static const Color _textDark = Color(0xFF1A1A1A);
  static const Color _textMuted = Color(0xFF666666);
  static const Color _background = Color(0xFFFBFBFB);

  int _selectedIndex = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ScanProvider>().fetchScanHistory();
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

  Future<void> _runScan() async {
    final provider = context.read<ScanProvider>();
    final ok = await provider.performScan();
    if (!mounted) return;
    if (ok) {
      final count = provider.currentScan?.detectedPieces.length ?? 0;
      _showMessage('$count garments detected');
    } else {
      _showMessage(provider.errorMessage ?? 'Scan failed');
    }
  }

  Future<void> _openScanHistory() async {
    final provider = context.read<ScanProvider>();
    await provider.fetchScanHistory();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final scans = context.watch<ScanProvider>().scanHistory;
        return Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Scan History',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (scans.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: Text('No scans recorded yet')),
                )
              else
                ...scans.take(6).map(
                      (scan) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFECEAE4),
                          child: Icon(Icons.checkroom, color: _forestGreen),
                        ),
                        title: Text(
                          '${scan.detectedPieces.length} garments · ${scan.stylePalette}',
                          style: const TextStyle(fontSize: 13),
                        ),
                        subtitle: Text(
                          scan.detectedPieces.map((p) => p.name).join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11),
                        ),
                        onTap: () {
                          context.read<ScanProvider>().selectScan(scan);
                          Navigator.pop(context);
                        },
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleSaveToCloset() async {
    final scanProvider = context.read<ScanProvider>();
    final msg = await scanProvider.saveCurrentScanToCloset();
    if (!mounted) return;
    if (msg != null) {
      context.read<ClosetProvider>().fetchClothes();
      _showMessage(msg);
    } else {
      _showMessage(scanProvider.errorMessage ?? 'Could not save to closet');
    }
  }

  Future<void> _handleGeneratePairings() async {
    final scanProvider = context.read<ScanProvider>();
    final ok = await scanProvider.generatePairings();
    if (!mounted) return;
    if (ok) {
      final pairings = scanProvider.generatedPairings;
      _showMessage(
        pairings.isNotEmpty
            ? 'Generated: ${pairings.first.title}'
            : 'Outfit pairings generated',
      );
    } else {
      _showMessage(scanProvider.errorMessage ?? 'Could not generate pairings');
    }
  }

  Widget _buildHeader(bool flashOn) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Outfit Scanner',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
        ),
        _buildHeaderButton(
          icon: flashOn ? Icons.flash_on_outlined : Icons.flash_off_outlined,
          onTap: () {
            context.read<ScanProvider>().toggleFlash();
            _showMessage(!flashOn ? 'Flash on' : 'Flash off');
          },
        ),
        const SizedBox(width: 9),
        _buildHeaderButton(
          icon: Icons.photo_library_outlined,
          onTap: _runScan,
        ),
      ],
    );
  }

  Widget _buildHeaderButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        height: 38,
        width: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: _cardBorder),
        ),
        child: Icon(icon, size: 19, color: _textDark),
      ),
    );
  }

  Widget _buildModeSwitcher(int selectedMode) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        children: [
          _buildModeButton(
            title: 'Full Outfit',
            index: 0,
            selectedMode: selectedMode,
          ),
          _buildModeButton(
            title: 'Single Item',
            index: 1,
            selectedMode: selectedMode,
          ),
        ],
      ),
    );
  }

  Widget _buildModeButton({
    required String title,
    required int index,
    required int selectedMode,
  }) {
    final isSelected = selectedMode == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => context.read<ScanProvider>().setMode(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? _forestGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : _textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingLabel({required String title, Color? dotColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              height: 7,
              width: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            title,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: _textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraButton({
    required IconData icon,
    required VoidCallback? onTap,
    double size = 45,
    Color color = Colors.white,
    Color iconColor = _textDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: 21),
      ),
    );
  }

  Widget _buildViewfinder(
    List<DetectedPieceModel> pieces,
    bool isScanning,
  ) {
    final firstLabel = pieces.isNotEmpty
        ? '${pieces[0].name} ${pieces[0].confidence}%'
        : 'Olive Trench 98%';
    final secondLabel = pieces.length > 1
        ? '${pieces[1].name} ${pieces[1].confidence}%'
        : 'Cream Knit 95%';

    return Container(
      height: 355,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFE7E2D8),
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFEDE8DF),
                  Color(0xFFD9D1C5),
                ],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isScanning)
                  const CircularProgressIndicator(color: _forestGreen)
                else
                  const Icon(
                    Icons.person_outline,
                    size: 90,
                    color: Color(0xFF7B746A),
                  ),
                const SizedBox(height: 8),
                Text(
                  isScanning
                      ? 'Scanning garments...'
                      : 'Mirror outfit viewfinder preview',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6A635A),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 14,
            left: 12,
            child: _buildFloatingLabel(
              title: '${pieces.length} garments detected',
              dotColor: Colors.green,
            ),
          ),
          Positioned(
            top: 112,
            right: 12,
            child: _buildFloatingLabel(title: firstLabel),
          ),
          if (pieces.length > 1)
            Positioned(
              bottom: 100,
              left: 12,
              child: _buildFloatingLabel(title: secondLabel),
            ),
          Positioned(
            bottom: 17,
            left: 18,
            right: 18,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCameraButton(
                  icon: Icons.history,
                  onTap: _openScanHistory,
                ),
                _buildCameraButton(
                  icon: Icons.crop_free,
                  size: 58,
                  color: _forestGreen,
                  iconColor: Colors.white,
                  onTap: isScanning ? null : _runScan,
                ),
                _buildCameraButton(
                  icon: Icons.photo_camera_outlined,
                  onTap: isScanning ? null : _runScan,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: _textDark,
      ),
    );
  }

  Widget _buildClothingTag(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: _textDark,
        ),
      ),
    );
  }

  Widget _buildDetectedPiecesCard(
    ScanProvider scanProvider,
    List<DetectedPieceModel> pieces,
  ) {
    final palette = scanProvider.currentScan?.stylePalette ?? 'Earth Tones';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Detected pieces'),
                    const SizedBox(height: 4),
                    const Text(
                      'Ready to save or style now.',
                      style: TextStyle(fontSize: 12, color: _textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _peachBadge,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  palette,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _peachText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 9,
            children: pieces.map((p) => _buildClothingTag(p.name)).toList(),
          ),
          if (scanProvider.currentScan != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed:
                    scanProvider.isSavingToCloset ? null : _handleSaveToCloset,
                icon: const Icon(Icons.checkroom_outlined, size: 17),
                label: Text(
                  scanProvider.isSavingToCloset
                      ? 'Saving to closet...'
                      : 'Save detected pieces to closet',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _forestGreen,
                  side: const BorderSide(color: _cardBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: scanProvider.isGeneratingPairings
                  ? null
                  : _handleGeneratePairings,
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: Text(
                scanProvider.isGeneratingPairings
                    ? 'Generating pairings...'
                    : 'Get outfit pairings',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _forestGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ),
          if (scanProvider.generatedPairings.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...scanProvider.generatedPairings.map(
              (outfit) => Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F8F6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      outfit.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      outfit.description,
                      style: const TextStyle(fontSize: 11, color: _textMuted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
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
    final scanProvider = context.watch<ScanProvider>();
    final pieces = scanProvider.currentScan?.detectedPieces ??
        const [
          DetectedPieceModel(
            name: 'Olive Trench Coat',
            category: 'Outerwear',
            color: 'Olive',
            confidence: 98,
          ),
          DetectedPieceModel(
            name: 'Cream Ribbed Knit',
            category: 'Tops',
            color: 'Cream',
            confidence: 95,
          ),
          DetectedPieceModel(
            name: 'Stone Trouser',
            category: 'Bottoms',
            color: 'Stone',
            confidence: 93,
          ),
        ];

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(scanProvider.flashOn),
              const SizedBox(height: 20),
              _buildModeSwitcher(scanProvider.selectedMode),
              const SizedBox(height: 15),
              _buildViewfinder(pieces, scanProvider.isScanning),
              const SizedBox(height: 16),
              _buildDetectedPiecesCard(scanProvider, pieces),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
          widget.showBottomNav ? _buildBottomNavigation() : null,
    );
  }
}
