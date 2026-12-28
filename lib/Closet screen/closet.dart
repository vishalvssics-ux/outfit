import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter_outfit/config/api_config.dart';
import 'package:flutter_outfit/models/clothing_model.dart';
import 'package:flutter_outfit/navigation/main_navigation.dart';
import 'package:flutter_outfit/providers/closet_provider.dart';
import 'package:flutter_outfit/providers/notification_provider.dart';

class ClosetPage extends StatefulWidget {
  const ClosetPage({
    super.key,
    this.showBottomNav = true,
    this.onTabSelected,
  });

  final bool showBottomNav;
  final ValueChanged<int>? onTabSelected;

  @override
  State<ClosetPage> createState() => _ClosetPageState();
}

class _ClosetPageState extends State<ClosetPage> {
  final Color green = const Color(0xFF244936);
  int selectedIndex = 2;

  final TextEditingController searchController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ClosetProvider>().fetchClothes();
      context.read<NotificationProvider>().fetchNotifications();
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

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _showNotificationsSheet() async {
    final notifProvider = context.read<NotificationProvider>();
    await notifProvider.fetchNotifications();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final provider = context.watch<NotificationProvider>();
        return Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Notifications',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  if (provider.unreadCount > 0)
                    TextButton(
                      onPressed: () => provider.markAllAsRead(),
                      child: const Text('Mark all read'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (provider.notifications.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: Text('No notifications yet')),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: provider.notifications.length,
                    itemBuilder: (context, index) {
                      final n = provider.notifications[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          n.isRead
                              ? Icons.notifications_none
                              : Icons.notifications_active,
                          color: green,
                        ),
                        title: Text(
                          n.title,
                          style: TextStyle(
                            fontWeight: n.isRead
                                ? FontWeight.normal
                                : FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: Text(
                          n.message,
                          style: const TextStyle(fontSize: 12),
                        ),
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

  Widget _buildClothingImage(String imageUrl, {double iconSize = 65}) {
    final resolvedUrl = ApiConfig.resolveMediaUrl(imageUrl);
    if (resolvedUrl.isEmpty) {
      return Center(
        child: Icon(
          Icons.checkroom,
          size: iconSize,
          color: green,
        ),
      );
    }

    return Image.network(
      resolvedUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: green,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Center(
          child: Icon(
            Icons.checkroom,
            size: iconSize,
            color: green,
          ),
        );
      },
    );
  }

  void showClothingForm({ClothingModel? item}) {
    final nameController = TextEditingController(text: item?.name ?? '');
    final colorController = TextEditingController(text: item?.color ?? '');
    final imageUrlController = TextEditingController(text: item?.imageUrl ?? '');
    String category = item?.category ?? 'Tops';
    String? pickedImagePath;
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, updateDialog) {
            Future<void> pickImage(ImageSource source) async {
              try {
                final XFile? file = await _imagePicker.pickImage(
                  source: source,
                  imageQuality: 85,
                  maxWidth: 1080,
                );
                if (file != null) {
                  updateDialog(() {
                    pickedImagePath = file.path;
                  });
                }
              } catch (e) {
                if (mounted) {
                  showMessage('Could not pick image: $e');
                }
              }
            }

            final hasLocalFile =
                pickedImagePath != null && pickedImagePath!.isNotEmpty;
            final currentUrl = imageUrlController.text.trim();
            final hasImage = hasLocalFile || currentUrl.isNotEmpty;
            final dialogWidth =
                (MediaQuery.of(dialogContext).size.width - 88).clamp(250.0, 400.0);

            return AlertDialog(
              title: Text(item == null ? 'Add New Clothes' : 'Edit Clothes'),
              content: SizedBox(
                width: dialogWidth,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Image preview box
                      Container(
                        height: 150,
                        width: dialogWidth,
                        decoration: BoxDecoration(
                          color: const Color(0xFFECECE5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFD5DDD8)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (hasLocalFile)
                              Image.file(
                                File(pickedImagePath!),
                                fit: BoxFit.cover,
                              )
                            else if (currentUrl.isNotEmpty)
                              _buildClothingImage(currentUrl, iconSize: 45)
                            else
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_photo_alternate_outlined,
                                      size: 38,
                                      color: green,
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Add clothing photo',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (hasImage)
                              Positioned(
                                top: 6,
                                right: 6,
                                child: CircleAvatar(
                                  radius: 14,
                                  backgroundColor: Colors.black54,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.close,
                                      size: 15,
                                      color: Colors.white,
                                    ),
                                    onPressed: () {
                                      updateDialog(() {
                                        pickedImagePath = null;
                                        imageUrlController.clear();
                                      });
                                    },
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Gallery & Camera buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => pickImage(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined, size: 16),
                              label: const Text('Gallery', style: TextStyle(fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: green,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => pickImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_outlined, size: 16),
                              label: const Text('Camera', style: TextStyle(fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: green,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: imageUrlController,
                        onChanged: (_) => updateDialog(() {
                          pickedImagePath = null;
                        }),
                        decoration: const InputDecoration(
                          labelText: 'Or Image URL (optional)',
                          hintText: 'https://...',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Clothing Name',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: colorController,
                        decoration: const InputDecoration(
                          labelText: 'Color',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: category,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: ClosetProvider.categories
                            .where((c) => c != 'All')
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(c),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            updateDialog(() {
                              category = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (nameController.text.trim().isEmpty ||
                              colorController.text.trim().isEmpty) {
                            return;
                          }

                          updateDialog(() {
                            isSaving = true;
                          });

                          final provider = context.read<ClosetProvider>();
                          bool ok;
                          if (item == null) {
                            ok = await provider.addClothing(
                              name: nameController.text.trim(),
                              category: category,
                              color: colorController.text.trim(),
                              imageFilePath: pickedImagePath,
                              imageUrl: imageUrlController.text.trim(),
                            );
                          } else {
                            ok = await provider.updateClothing(
                              id: item.id,
                              name: nameController.text.trim(),
                              category: category,
                              color: colorController.text.trim(),
                              imageFilePath: pickedImagePath,
                              imageUrl: imageUrlController.text.trim(),
                            );
                          }

                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }
                          if (!mounted) return;
                          showMessage(
                            ok
                                ? (item == null
                                    ? 'Clothes added successfully'
                                    : 'Clothes updated successfully')
                                : (provider.errorMessage ?? 'Action failed'),
                          );
                        },
                  child: isSaving
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> deleteClothing(ClothingModel item) async {
    final provider = context.read<ClosetProvider>();
    final ok = await provider.deleteClothing(item.id);
    if (!mounted) return;
    showMessage(
      ok ? 'Clothes deleted' : (provider.errorMessage ?? 'Delete failed'),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final closetProvider = context.watch<ClosetProvider>();
    final unreadCount = context.watch<NotificationProvider>().unreadCount;
    final items = closetProvider.filteredClothes;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F2),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'MY CLOSET',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            Text(
              '${closetProvider.clothes.length} clothing items',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _showNotificationsSheet,
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_none),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: searchController,
              onChanged: (value) =>
                  context.read<ClosetProvider>().setSearchText(value),
              decoration: InputDecoration(
                hintText: 'Search your clothes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    searchController.clear();
                    context.read<ClosetProvider>().setSearchText('');
                  },
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Categories',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 42,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: ClosetProvider.categories.length,
                itemBuilder: (context, index) {
                  final category = ClosetProvider.categories[index];
                  final selected = closetProvider.selectedCategory == category;

                  return Padding(
                    padding: const EdgeInsets.only(right: 9),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      selectedColor: green,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                      ),
                      onSelected: (_) {
                        context.read<ClosetProvider>().setCategory(category);
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'All Clothes',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () => showClothingForm(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Expanded(
              child: RefreshIndicator(
                color: green,
                onRefresh: () => context.read<ClosetProvider>().fetchClothes(),
                child: closetProvider.isLoading && items.isEmpty
                    ? Center(child: CircularProgressIndicator(color: green))
                    : items.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 120),
                              Center(child: Text('No clothes found')),
                            ],
                          )
                        : GridView.builder(
                            itemCount: items.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 13,
                              mainAxisSpacing: 13,
                              childAspectRatio: 0.76,
                            ),
                            itemBuilder: (context, index) {
                              final item = items[index];

                              return GestureDetector(
                                onTap: () => showClothingForm(item: item),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Container(
                                          width: double.infinity,
                                          margin: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFECECE5),
                                            borderRadius:
                                                BorderRadius.circular(13),
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: Stack(
                                            children: [
                                              Positioned.fill(
                                                child: _buildClothingImage(
                                                  item.imageUrl,
                                                ),
                                              ),
                                              Positioned(
                                                top: 6,
                                                right: 6,
                                                child: CircleAvatar(
                                                  radius: 17,
                                                  backgroundColor: Colors.white
                                                      .withValues(alpha: 0.85),
                                                  child: IconButton(
                                                    padding: EdgeInsets.zero,
                                                    iconSize: 19,
                                                    onPressed: () {
                                                      context
                                                          .read<ClosetProvider>()
                                                          .toggleFavorite(
                                                              item.id);
                                                    },
                                                    icon: Icon(
                                                      item.favorite
                                                          ? Icons.favorite
                                                          : Icons
                                                              .favorite_border,
                                                      color: item.favorite
                                                          ? Colors.red
                                                          : green,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Positioned(
                                                bottom: 6,
                                                right: 6,
                                                child: CircleAvatar(
                                                  radius: 17,
                                                  backgroundColor: Colors.white
                                                      .withValues(alpha: 0.85),
                                                  child: IconButton(
                                                    padding: EdgeInsets.zero,
                                                    iconSize: 19,
                                                    onPressed: () =>
                                                        deleteClothing(item),
                                                    icon: const Icon(
                                                      Icons.delete_outline,
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            11, 3, 11, 12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${item.category} • ${item.color}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                setState(() => selectedIndex = index);
                _navigateToTab(index);
              },
              indicatorColor: const Color(0xFFDCE8DE),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.camera_alt_outlined),
                  label: 'Scan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.checkroom_outlined),
                  label: 'Closet',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  label: 'Profile',
                ),
              ],
            )
          : null,
    );
  }
}
