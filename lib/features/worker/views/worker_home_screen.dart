import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/job_service.dart';
import '../../../models/job_model.dart';
import '../../auth/views/phone_auth_screen.dart';
import 'job_card_widget.dart';
import 'job_detail_screen.dart';

class WorkerHomeScreen extends StatefulWidget {
  const WorkerHomeScreen({super.key});

  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  int _currentIndex = 0;
  String _selectedCity = 'All Cities';
  String _selectedSkill = 'All';
  bool _showUrgentOnly = false;
  List<JobModel> _jobs = [];
  bool _isLoading = true;

  final List<String> _cities = [
    'All Cities',
    'Lahore',
    'Karachi',
    'Islamabad',
    'Rawalpindi',
    'Faisalabad',
    'Multan',
    'Peshawar',
    'Quetta',
  ];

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
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    setState(() => _isLoading = true);
    
    final jobService = Get.put(JobService());
    final jobs = await jobService.getJobs(
      city: _selectedCity == 'All Cities' ? null : _selectedCity,
      skill: _selectedSkill == 'All' ? null : _selectedSkill,
      isUrgent: _showUrgentOnly ? true : null,
    );

    if (mounted) {
      setState(() {
        _jobs = jobs;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Home Tab
          _buildHomeTab(authService),
          // Jobs Tab
          _buildJobsTab(),
          // Profile Tab (placeholder)
          _buildProfileTab(),
          // Settings Tab (placeholder)
          _buildSettingsTab(authService),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.work_outline),
            activeIcon: Icon(Icons.work),
            label: 'Jobs',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(AuthService authService) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // App Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Find Your Next Job',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Browse jobs that match your skills',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.notifications_outlined),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.paddingL),

                  // Quick Stats
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.paddingM),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                      ),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusL),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem('${_jobs.length}', 'Available Jobs'),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.white24,
                        ),
                        _buildStatItem('${_jobs.where((j) => j.isUrgent).length}', 'Urgent'),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.white24,
                        ),
                        _buildStatItem('${_jobs.where((j) => j.trustedBadgeRequired != TrustedBadgeRequirement.none).length}', 'Verified'),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppDimensions.paddingL),

                  // Search Filters
                  const Text(
                    'Quick Filters',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingS),

                  // City Filter
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _cities.length,
                      itemBuilder: (context, index) {
                        final city = _cities[index];
                        final isSelected = city == _selectedCity;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(city),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() => _selectedCity = city);
                              _loadJobs();
                            },
                            selectedColor: AppColors.primary.withValues(alpha: 0.2),
                            checkmarkColor: AppColors.primary,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: AppDimensions.paddingM),

                  // Skill Filter
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _skills.length,
                      itemBuilder: (context, index) {
                        final skill = _skills[index];
                        final isSelected = skill == _selectedSkill;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(skill),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() => _selectedSkill = skill);
                              _loadJobs();
                            },
                            selectedColor: AppColors.secondary.withValues(alpha: 0.2),
                            checkmarkColor: AppColors.secondary,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: AppDimensions.paddingM),

                  // Urgent Toggle
                  SwitchListTile(
                    title: const Text('Show urgent jobs only'),
                    value: _showUrgentOnly,
                    onChanged: (value) {
                      setState(() => _showUrgentOnly = value);
                      _loadJobs();
                    },
                    activeColor: AppColors.accent,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),

          // Job List
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_jobs.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.work_off_outlined,
                      size: 64,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No jobs found',
                      style: TextStyle(
                        fontSize: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Try adjusting your filters',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final job = _jobs[index];
                    return JobCardWidget(
                      job: job,
                      onTap: () => Get.to(() => JobDetailScreen(job: job)),
                    );
                  },
                  childCount: _jobs.length,
                ),
              ),
            ),

          const SliverToBoxAdapter(
            child: SizedBox(height: AppDimensions.paddingL),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildJobsTab() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('All Jobs'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _jobs.isEmpty
              ? const Center(child: Text('No jobs available'))
              : ListView.builder(
                  padding: const EdgeInsets.all(AppDimensions.paddingM),
                  itemCount: _jobs.length,
                  itemBuilder: (context, index) {
                    final job = _jobs[index];
                    return JobCardWidget(
                      job: job,
                      onTap: () => Get.to(() => JobDetailScreen(job: job)),
                    );
                  },
                ),
    );
  }

  Widget _buildProfileTab() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person, size: 64, color: AppColors.primary),
            const SizedBox(height: 16),
            const Text(
              'Worker Profile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Complete your profile to apply for jobs',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTab(AuthService authService) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Language'),
            subtitle: const Text('English'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('Help & Support'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('About'),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text('Logout', style: TextStyle(color: AppColors.error)),
            onTap: () async {
              await authService.signOut();
              Get.offAll(() => const PhoneAuthScreen());
            },
          ),
        ],
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingM),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Jobs',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppDimensions.paddingL),
              const Text('City'),
              const SizedBox(height: AppDimensions.paddingS),
              Wrap(
                spacing: 8,
                children: _cities.map((city) {
                  return FilterChip(
                    label: Text(city),
                    selected: city == _selectedCity,
                    onSelected: (selected) {
                      setState(() => _selectedCity = city);
                      Navigator.pop(context);
                      _loadJobs();
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppDimensions.paddingL),
              const Text('Skill'),
              const SizedBox(height: AppDimensions.paddingS),
              Wrap(
                spacing: 8,
                children: _skills.map((skill) {
                  return FilterChip(
                    label: Text(skill),
                    selected: skill == _selectedSkill,
                    onSelected: (selected) {
                      setState(() => _selectedSkill = skill);
                      Navigator.pop(context);
                      _loadJobs();
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppDimensions.paddingL),
            ],
          ),
        );
      },
    );
  }
}
