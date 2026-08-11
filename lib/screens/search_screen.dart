import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/doctor_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _searchController;
  late final DoctorController doctorController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    doctorController = Get.find<DoctorController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      doctorController.searchDoctor('');
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
          ),
          onPressed: () {
            doctorController.searchDoctor('');
            Get.back();
          },
        ),
        title: Hero(
          tag: 'search_bar_hero',
          child: Material(
            color: Colors.transparent,
            child: Container(
              height: 45,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search doctors, specialties...',
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                  border: InputBorder.none,
                  icon: const Icon(
                    Icons.search_rounded,
                    color: Colors.grey,
                    size: 20,
                  ),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _searchController,
                    builder: (context, value, _) {
                      if (value.text.isEmpty) return const SizedBox.shrink();
                      return IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          doctorController.searchDoctor('');
                        },
                      );
                    },
                  ),
                ),
                onChanged: (value) => doctorController.searchDoctor(value),
              ),
            ),
          ),
        ),
      ),
      // ✅ ប្រើ ValueListenableBuilder សម្រាប់ដាន Query Text ជំនួសឱ្យការដាក់ក្នុង Obx ទាំងមូល
      body: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _searchController,
        builder: (context, value, _) {
          final query = value.text.trim();

          // ១. ករណីមិនទាន់វាយបញ្ចូលពាក្យស្វែងរក
          if (query.isEmpty) {
            return _buildEmptyState(
              icon: Icons.search_rounded,
              message: 'Type to search for doctors or specialties',
            );
          }

          // ២. ប្រើ Obx តែនៅលើផ្នែកដែលត្រូវបង្ហាញបញ្ជី Search តែប៉ុណ្ណោះ
          return Obx(() {
            final results = doctorController.filteredDoctors;

            if (results.isEmpty) {
              return _buildEmptyState(
                icon: Icons.search_off_rounded,
                message: 'No doctors found for "$query"',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: results.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final doctor = results[index];
                return ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: _buildAvatar(doctor.avatarUrl),
                  ),
                  title: Text(
                    doctor.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  subtitle: Text(
                    doctor.specialty ?? 'Specialist',
                    style:
                        TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Book',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  onTap: () =>
                      Get.toNamed(Routes.DOCTOR_DETAIL, arguments: doctor),
                );
              },
            );
          });
        },
      ),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String message}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String? url, {double size = 50}) {
    Widget fallback() => Container(
          width: size,
          height: size,
          color: Colors.grey.shade200,
          child: const Icon(Icons.person, color: Colors.grey),
        );

    if (url == null || url.isEmpty) return fallback();

    return url.startsWith('http')
        ? Image.network(
            url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback(),
          )
        : Image.asset(
            url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback(),
          );
  }
}