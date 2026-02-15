import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/auth_service.dart';
import '../../../models/user_models.dart';
import '../../auth/views/phone_auth_screen.dart';
import '../../worker/views/worker_detail_screen.dart';
import 'employer_profile_screen.dart';
import 'post_job_screen.dart';
import 'saved_workers_screen.dart';
import '../../settings/views/settings_screen.dart';

class EmployerHomeScreen extends StatefulWidget {
  const EmployerHomeScreen({super.key});

  @override
  State<EmployerHomeScreen> createState() => _EmployerHomeScreenState();
}

class _EmployerHomeScreenState extends State<EmployerHomeScreen> {
  String _selectedCity = 'All Cities';
  String _selectedSkill = 'All';

  final List<String> _skills = [
    'All',
    'House Maid',
    'Driver',
    'Cook',
    'Electrician',
    'Plumber',
    'AC Technician',
    'Nanny',
    'Cleaner',
    'Mason',
    'Carpenter',
  ];

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Find Verified Workers',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                DropdownButton<String>(
                                  value: _selectedCity,
                                  underline: const SizedBox(),
                                  isDense: true,
                                  items: ['All Cities', ...AppStrings.pakistaniCities]
                                      .map((city) => DropdownMenuItem(
                                            value: city,
                                            child: Text(city),
                                          ))
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedCity = value!;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                Get.to(() => const SettingsScreen());
                              },
                              icon: const Icon(Icons.settings_outlined),
                            ),
                            IconButton(
                              onPressed: () {
                                Get.to(() => const EmployerProfileScreen());
                              },
                              icon: const Icon(Icons.person_outline),
                            ),
                            IconButton(
                              onPressed: () {},
                              icon: const Icon(Icons.notifications_outlined),
                            ),
                            IconButton(
                              onPressed: () async {
                                await authService.signOut();
                                Get.offAll(() => const PhoneAuthScreen());
                              },
                              icon: const Icon(Icons.logout),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Search Bar
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search for "Plumber", "Driver"...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: IconButton(
                                onPressed: () {},
                                icon: const Icon(Icons.tune),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                          ),
                          child: IconButton(
                            onPressed: () {
                              Get.to(() => const SavedWorkersScreen());
                            },
                            icon: const Icon(
                              Icons.favorite,
                              color: Colors.white,
                            ),
                            tooltip: 'Saved Workers',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Categories
            SliverToBoxAdapter(
              child: SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
                  itemCount: _skills.length - 1,
                  itemBuilder: (context, index) {
                    final skill = _skills[index + 1];
                    final isSelected = _selectedSkill == skill;

                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedSkill = isSelected ? 'All' : skill;
                          });
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                _getSkillIcon(skill),
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              skill,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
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

            // Section Title
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingM),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Top Rated Workers',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('See All'),
                    ),
                  ],
                ),
              ),
            ),

            // Workers List (Sample Data)
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingM,
              ),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return _WorkerCard(
                      worker: _sampleWorkers[index],
                      onTap: () {
                        Get.to(() => WorkerDetailScreen(
                              workerProfile: _sampleWorkers[index],
                            ));
                      },
                    );
                  },
                  childCount: _sampleWorkers.length,
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {},
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline),
            activeIcon: Icon(Icons.favorite),
            label: 'Saved',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  IconData _getSkillIcon(String skill) {
    switch (skill) {
      case 'House Maid':
        return Icons.cleaning_services;
      case 'Driver':
        return Icons.directions_car;
      case 'Cook':
        return Icons.restaurant;
      case 'Electrician':
        return Icons.electrical_services;
      case 'Plumber':
        return Icons.plumbing;
      case 'AC Technician':
        return Icons.ac_unit;
      case 'Nanny':
        return Icons.child_care;
      case 'Cleaner':
        return Icons.cleaning_services;
      case 'Mason':
        return Icons.construction;
      case 'Carpenter':
        return Icons.carpenter;
      default:
        return Icons.work;
    }
  }
}

class _WorkerCard extends StatelessWidget {
  final WorkerProfile worker;
  final VoidCallback onTap;

  const _WorkerCard({
    required this.worker,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              Stack(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text(
                      worker.fullName?.substring(0, 1).toUpperCase() ?? 'W',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  if (worker.isAvailable)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            worker.fullName ?? 'Worker',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        // Verification Badges
                        Row(
                          children: [
                            if (worker.isCnicVerified)
                              const Icon(
                                Icons.verified,
                                size: 16,
                                color: AppColors.verified,
                              ),
                            if (worker.isPhoneVerified)
                              const Padding(
                                padding: EdgeInsets.only(left: 4),
                                child: Icon(
                                  Icons.phone_verified,
                                  size: 16,
                                  color: AppColors.verified,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      worker.skills.join(', '),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${worker.area ?? worker.city}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.star,
                          size: 16,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          worker.averageRating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          ' (${worker.totalReviews})',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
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
      // Floating Action Button to Post Jobs
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const PostJobScreen()),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Post Job',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

// Sample Data
final List<WorkerProfile> _sampleWorkers = [
  WorkerProfile(
    id: '1',
    userId: 'user1',
    fullName: 'Ahmed Khan',
    city: 'Lahore',
    area: 'Gulberg',
    skills: ['Driver', 'Electrician'],
    isAvailable: true,
    dailyRate: 2500,
    averageRating: 4.8,
    totalReviews: 45,
    phoneVerifiedAt: DateTime.now(),
    cnicVerifiedAt: DateTime.now(),
    policeCheckStatus: 'approved',
    trustScore: 95,
    createdAt: DateTime.now(),
  ),
  WorkerProfile(
    id: '2',
    userId: 'user2',
    fullName: 'Fatima Bibi',
    city: 'Karachi',
    area: 'Clifton',
    skills: ['House Maid', 'Cook'],
    isAvailable: true,
    monthlyRate: 35000,
    averageRating: 4.9,
    totalReviews: 78,
    phoneVerifiedAt: DateTime.now(),
    cnicVerifiedAt: DateTime.now(),
    policeCheckStatus: 'approved',
    trustScore: 98,
    createdAt: DateTime.now(),
  ),
  WorkerProfile(
    id: '3',
    userId: 'user3',
    fullName: 'Muhammad Ali',
    city: 'Islamabad',
    area: 'F-6',
    skills: ['Plumber', 'AC Technician'],
    isAvailable: true,
    dailyRate: 3000,
    averageRating: 4.7,
    totalReviews: 32,
    phoneVerifiedAt: DateTime.now(),
    cnicVerifiedAt: DateTime.now(),
    policeCheckStatus: 'pending',
    trustScore: 85,
    createdAt: DateTime.now(),
  ),
  WorkerProfile(
    id: '4',
    userId: 'user4',
    fullName: 'Saima Noor',
    city: 'Lahore',
    area: 'Model Town',
    skills: ['Nanny', 'House Maid'],
    isAvailable: false,
    monthlyRate: 40000,
    averageRating: 4.6,
    totalReviews: 56,
    phoneVerifiedAt: DateTime.now(),
    cnicVerifiedAt: DateTime.now(),
    policeCheckStatus: 'approved',
    trustScore: 92,
    createdAt: DateTime.now(),
  ),
];
