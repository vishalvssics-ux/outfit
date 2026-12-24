import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_outfit/Edit%20profile/edit_profile.dart';
import 'package:flutter_outfit/login/login.dart';
import 'package:flutter_outfit/navigation/main_navigation.dart';
import 'package:flutter_outfit/providers/auth_provider.dart';
import 'package:flutter_outfit/providers/closet_provider.dart';
import 'package:flutter_outfit/providers/home_provider.dart';
import 'package:flutter_outfit/providers/notification_provider.dart';
import 'package:flutter_outfit/providers/profile_provider.dart';
import 'package:flutter_outfit/providers/scan_provider.dart';
import 'package:flutter_outfit/reset_password/new_password.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    this.showBottomNav = true,
    this.onTabSelected,
  });

  final bool showBottomNav;
  final ValueChanged<int>? onTabSelected;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int selectedIndex = 3;

  final Color green = const Color(0xFF174832);
  final Color background = const Color(0xFFF7F9F7);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProfileProvider>().fetchProfile();
    });
  }

  void _navigateToTab(int index) {
    if (widget.onTabSelected != null) {
      widget.onTabSelected!(index);
      return;
    }
    if (index == selectedIndex) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => MainNavigationScreen(initialIndex: index),
      ),
    );
  }

  Future<void> _handleLogout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    context.read<HomeProvider>().reset();
    context.read<ClosetProvider>().reset();
    context.read<ScanProvider>().reset();
    context.read<ProfileProvider>().reset();
    context.read<NotificationProvider>().reset();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  Widget statCard(String number, String label) {
    return Expanded(
      child: Container(
        height: 54,
        margin: const EdgeInsets.only(right: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFD9DFDA)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              number,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            Text(label, style: const TextStyle(fontSize: 9)),
          ],
        ),
      ),
    );
  }

  Widget settingTile(
    IconData icon,
    String title, {
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: subtitle == null ? 36 : 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Color(0xFFE5E9E5)),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: green),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 12)),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 8,
                        color: Colors.black54,
                      ),
                    ),
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right,
                  size: 17,
                  color: Color(0xFF174832),
                ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(title, style: const TextStyle(fontSize: 10)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final authUser = context.watch<AuthProvider>().user;
    final user = profileProvider.user ?? authUser;
    final stats = profileProvider.stats;

    final fullName = user?.fullName ?? 'Maya Lin';
    final username = user?.username ?? '@mayalin';
    final styleTitle = user?.styleTitle ?? 'Everyday Minimalist';
    final bio =
        user?.bio ?? 'Curating effortless sage, linen, and earth-tone looks.';
    final styleTagsText = (user != null && user.styleTags.isNotEmpty)
        ? user.styleTags.join(' · ')
        : 'Minimal · Earth Tones';
    final outfitAlerts = user?.dailyOutfitAlerts ?? true;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  color: green,
                  onRefresh: () =>
                      context.read<ProfileProvider>().fetchProfile(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 15, 18, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Profile',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const EditProfileScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.edit_outlined, size: 12),
                              label: const Text(
                                'Edit',
                                style: TextStyle(fontSize: 9),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: green,
                                minimumSize: const Size(55, 27),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                side:
                                    const BorderSide(color: Color(0xFFD9DFDA)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: Container(
                            height: 64,
                            width: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFF5F7F5),
                              border:
                                  Border.all(color: const Color(0xFFD9DFDA)),
                            ),
                            child: Center(
                              child: Text(
                                '$fullName\nportrait',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Center(
                          child: Text(
                            fullName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Center(
                          child: Text(
                            '$username · $styleTitle',
                            style: const TextStyle(fontSize: 9),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Center(
                          child: Text(
                            bio,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 9),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            statCard('${stats.items}', 'Items'),
                            statCard('${stats.outfits}', 'Outfits'),
                            statCard('${stats.saved}', 'Saved'),
                          ],
                        ),
                        const SizedBox(height: 17),
                        sectionTitle('Account'),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFD9DFDA)),
                          ),
                          child: Column(
                            children: [
                              settingTile(
                                Icons.person_outline,
                                'Edit profile',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const EditProfileScreen(),
                                    ),
                                  );
                                },
                              ),
                              settingTile(
                                Icons.lock_outline,
                                'Change password',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const NewPasswordPage(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 17),
                        sectionTitle('Preferences'),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFD9DFDA)),
                          ),
                          child: Column(
                            children: [
                              settingTile(
                                Icons.accessibility_new,
                                'Style profile',
                                subtitle: styleTagsText,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const EditProfileScreen(),
                                    ),
                                  );
                                },
                              ),
                              settingTile(
                                Icons.notifications_none,
                                'Daily outfit alerts',
                                trailing: GestureDetector(
                                  onTap: () {
                                    context
                                        .read<ProfileProvider>()
                                        .toggleDailyOutfitAlerts();
                                  },
                                  child: Icon(
                                    outfitAlerts
                                        ? Icons.check_box
                                        : Icons.check_box_outline_blank,
                                    color: outfitAlerts ? green : Colors.grey,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 17),
                        SizedBox(
                          width: double.infinity,
                          height: 33,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (dialogContext) => AlertDialog(
                                  title: const Text(
                                    'Log out',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 20,
                                    ),
                                  ),
                                  content: Text(
                                    'Are you sure you want to log out?',
                                    style: TextStyle(color: green),
                                  ),
                                  actions: [
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                      onPressed: () =>
                                          Navigator.pop(dialogContext),
                                      child: const Text(
                                        'Cancel',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: green,
                                      ),
                                      onPressed: () {
                                        Navigator.pop(dialogContext);
                                        _handleLogout();
                                      },
                                      child: const Text(
                                        'Log out',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            icon: const Icon(Icons.logout, size: 13),
                            label: const Text(
                              'Log out',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFDAD7),
                              foregroundColor: Colors.red.shade800,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.showBottomNav)
                Container(
                  height: 49,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: Color(0xFFD9DFDA)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      navItem(Icons.home_outlined, 'Home', 0),
                      navItem(Icons.camera_alt_outlined, 'Scan', 1),
                      navItem(Icons.checkroom_outlined, 'Closet', 2),
                      navItem(Icons.person_outline, 'Profile', 3),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String label, int index) {
    final selected = selectedIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() => selectedIndex = index);
        _navigateToTab(index);
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: selected ? green : Colors.black54),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 8,
              color: selected ? green : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
