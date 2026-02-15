import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/auth_service.dart';
import '../../../models/user_models.dart';

class EmployerProfileScreen extends StatefulWidget {
  const EmployerProfileScreen({super.key});

  @override
  State<EmployerProfileScreen> createState() => _EmployerProfileScreenState();
}

class _EmployerProfileScreenState extends State<EmployerProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyNameController = TextEditingController();
  final _companyDescriptionController = TextEditingController();
  final _fullAddressController = TextEditingController();
  final _areaController = TextEditingController();
  
  String _selectedCity = 'Lahore';
  bool _isLoading = false;
  bool _isEditing = false;
  EmployerProfile? _employerProfile;
  UserModel? _currentUser;
  File? _selectedImage;
  String? _profileImageUrl;

  final List<String> _cities = [
    'Lahore',
    'Karachi',
    'Islamabad',
    'Rawalpindi',
    'Faisalabad',
    'Multan',
    'Peshawar',
    'Quetta',
    'Sialkot',
    'Gujranwala',
    'Hyderabad',
    'Sukkur',
    ' Abbottabad',
    ' Mardan',
    'Muzaffarabad',
    'Mirpur',
    'Skardu',
    'Gilgit',
  ];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoading = true);
    
    try {
      final authService = Get.find<AuthService>();
      final user = authService.currentUser.value;
      
      if (user != null) {
        _currentUser = user;
        _profileImageUrl = user.profileImageUrl;
        _companyNameController.text = user.fullName ?? '';
        
        // Load employer profile from Firestore
        final db = FirebaseFirestore.instance;
        final doc = await db.collection('employer_profiles').doc(user.id).get();
        
        if (doc.exists) {
          _employerProfile = EmployerProfile.fromMap(doc.data()!);
          _companyNameController.text = _employerProfile?.companyName ?? '';
          _companyDescriptionController.text = _employerProfile?.companyDescription ?? '';
          _fullAddressController.text = _employerProfile?.fullAddress ?? '';
          _areaController.text = _employerProfile?.area ?? '';
          _selectedCity = _employerProfile?.city ?? 'Lahore';
          _profileImageUrl = _employerProfile?.profileImageUrl;
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load profile: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImage(String userId) async {
    if (_selectedImage == null) return null;

    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('employer_profiles')
          .child(userId)
          .child('profile.jpg');

      await storageRef.putFile(_selectedImage!);
      return await storageRef.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final auth = FirebaseAuth.instance;
      final userId = auth.currentUser?.uid;
      
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Upload image if selected
      String? imageUrl = _profileImageUrl;
      if (_selectedImage != null) {
        imageUrl = await _uploadImage(userId);
      }

      final db = FirebaseFirestore.instance;
      final now = DateTime.now();

      final profileData = {
        'id': _employerProfile?.id ?? db.collection('employer_profiles').doc().id,
        'user_id': userId,
        'company_name': _companyNameController.text.trim(),
        'company_description': _companyDescriptionController.text.trim(),
        'city': _selectedCity,
        'area': _areaController.text.trim(),
        'full_address': _fullAddressController.text.trim(),
        'profile_image_url': imageUrl,
        'total_jobs_posted': _employerProfile?.totalJobsPosted ?? 0,
        'total_workers_hired': _employerProfile?.totalWorkersHired ?? 0,
        'average_rating': _employerProfile?.averageRating ?? 0.0,
        'total_reviews': _employerProfile?.totalReviews ?? 0,
        'created_at': _employerProfile?.createdAt.toIso8601String() ?? now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      await db.collection('employer_profiles').doc(userId).set(profileData, SetOptions(merge: true));

      // Update user full name
      await db.collection('users').doc(userId).update({
        'full_name': _companyNameController.text.trim(),
        'profile_image_url': imageUrl,
      });

      Get.snackbar(
        'Success',
        'Profile updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );

      setState(() {
        _isEditing = false;
        _selectedImage = null;
      });

      await _loadProfileData();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save profile: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
            )
          else
            TextButton(
              onPressed: () {
                setState(() => _isEditing = false);
                _loadProfileData();
              },
              child: const Text('Cancel'),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Image
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: AppDimensions.avatarXL / 2,
                            backgroundColor: AppColors.surface,
                            backgroundImage: _selectedImage != null
                                ? FileImage(_selectedImage!)
                                : (_profileImageUrl != null
                                    ? NetworkImage(_profileImageUrl!)
                                    : null) as ImageProvider?,
                            child: _profileImageUrl == null && _selectedImage == null
                                ? const Icon(
                                    Icons.business,
                                    size: AppDimensions.iconXL,
                                    color: AppColors.textSecondary,
                                  )
                                : null,
                          ),
                          if (_isEditing)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: AppColors.primary,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.camera_alt,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                  onPressed: _pickImage,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimensions.paddingL),

                    // Stats Row
                    if (!_isEditing && _employerProfile != null) ...[
                      _buildStatsRow(),
                      const SizedBox(height: AppDimensions.paddingL),
                    ],

                    // Company Name
                    _buildSectionTitle('Company/Name'),
                    if (_isEditing)
                      TextFormField(
                        controller: _companyNameController,
                        decoration: _inputDecoration('Company Name'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter company name';
                          }
                          return null;
                        },
                      )
                    else
                      _buildInfoCard(
                        icon: Icons.business,
                        title: _employerProfile?.companyName ?? _currentUser?.fullName ?? 'Not Set',
                        subtitle: _employerProfile?.companyDescription ?? 'No description',
                      ),
                    const SizedBox(height: AppDimensions.paddingM),

                    // Location
                    _buildSectionTitle('Location'),
                    if (_isEditing) ...[
                      DropdownButtonFormField<String>(
                        value: _selectedCity,
                        decoration: _inputDecoration('Select City'),
                        items: _cities
                            .map((city) => DropdownMenuItem(
                                  value: city,
                                  child: Text(city),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() => _selectedCity = value!);
                        },
                      ),
                      const SizedBox(height: AppDimensions.paddingM),
                      TextFormField(
                        controller: _areaController,
                        decoration: _inputDecoration('Area/Neighborhood'),
                      ),
                      const SizedBox(height: AppDimensions.paddingM),
                      TextFormField(
                        controller: _fullAddressController,
                        decoration: _inputDecoration('Full Address'),
                        maxLines: 2,
                      ),
                    ] else
                      _buildInfoCard(
                        icon: Icons.location_on,
                        title: _employerProfile?.city ?? 'Not Set',
                        subtitle: [
                          if (_employerProfile?.area != null) _employerProfile!.area!,
                          if (_employerProfile?.fullAddress != null) _employerProfile!.fullAddress!,
                        ].join(', '),
                      ),
                    const SizedBox(height: AppDimensions.paddingM),

                    // Contact Info
                    _buildSectionTitle('Contact'),
                    _buildInfoCard(
                      icon: Icons.phone,
                      title: 'Phone Number',
                      subtitle: _currentUser?.phoneNumber ?? 'Not Available',
                    ),
                    const SizedBox(height: AppDimensions.paddingL),

                    // Save Button
                    if (_isEditing)
                      SizedBox(
                        width: double.infinity,
                        height: AppDimensions.buttonHeight,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Save Profile',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatsRow() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.work,
            value: '${_employerProfile?.totalJobsPosted ?? 0}',
            label: 'Jobs Posted',
          ),
          _buildStatItem(
            icon: Icons.people,
            value: '${_employerProfile?.totalWorkersHired ?? 0}',
            label: 'Hired',
          ),
          _buildStatItem(
            icon: Icons.star,
            value: '${_employerProfile?.averageRating.toStringAsFixed(1) ?? '0.0'}',
            label: 'Rating',
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: AppDimensions.iconM),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingS),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    String? subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingS),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: AppDimensions.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingM,
        vertical: AppDimensions.paddingM,
      ),
    );
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _companyDescriptionController.dispose();
    _fullAddressController.dispose();
    _areaController.dispose();
    super.dispose();
  }
}
