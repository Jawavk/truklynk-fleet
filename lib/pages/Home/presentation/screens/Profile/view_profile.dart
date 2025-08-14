import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../data/models/profile_model.dart';

// Custom theme colors
class AppTheme {
  static const primaryRed = Color(0xFFE31E24);
  static const darkRed = Color(0xFFB71C1C);
  static const charcoalBlack = Color(0xFF1A1A1A);
  static const lightGrey = Color(0xFF2C2C2C);
  static const white = Colors.white;
}

class ViewProfile extends StatefulWidget {
  final VehicleData vehicleData;
  const ViewProfile({super.key, required this.vehicleData});

  @override
  State<ViewProfile> createState() => _ViewProfileState();
}

class _ViewProfileState extends State<ViewProfile> {
  @override
  Widget build(BuildContext context) {
    // Check if vehicle is inactive
    final isInactive = widget.vehicleData.status != 1;

    return Scaffold(
      backgroundColor: AppTheme.charcoalBlack,
      appBar: AppBar(
        backgroundColor: AppTheme.charcoalBlack,
        elevation: 0,
        title: const Text("Vehicle Profile",
            style: TextStyle(color: AppTheme.white, fontSize: 24)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: isInactive ? 80 : 16),
        child: Column(
          children: [
            // Vehicle Header with Gradient
            Container(
              padding: const EdgeInsets.symmetric(vertical: 30),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.primaryRed.withOpacity(0.2),
                    AppTheme.charcoalBlack,
                  ],
                ),
              ),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.primaryRed,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryRed.withOpacity(0.3),
                          blurRadius: 15,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundImage: const AssetImage(
                          'assets/images/truck1.png'), // Fallback image
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.vehicleData.vehicleName ?? 'No Name',
                    style: const TextStyle(
                      color: AppTheme.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.lightGrey,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.vehicleData.vehicleNumber ?? 'No Number',
                      style: const TextStyle(
                        color: AppTheme.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Status Card
            _buildStatusCard(widget.vehicleData.status == 1),

            _buildDocumentsSection(widget.vehicleData),
            _buildVehicleInformation(widget.vehicleData),
          ],
        ),
      ),
      // Only show assign button if vehicle is inactive
      bottomSheet: isInactive
          ? Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.charcoalBlack,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () {
            // You can implement assign vehicle logic here if needed
          },
          icon: const Icon(
            Icons.directions_car,
            color: AppTheme.white,
          ),
          label: const Text(
            'Assign Vehicle',
            style: TextStyle(
              color: AppTheme.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryRed,
            padding: const EdgeInsets.symmetric(vertical: 15),
            minimumSize: const Size(double.infinity, 54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 3,
          ),
        ),
      )
          : null,
    );
  }

  Widget _buildStatusCard(bool isActive) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.lightGrey,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Vehicle Status',
            style: TextStyle(
              color: AppTheme.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: [
              // Status Container
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? Colors.green : AppTheme.darkRed,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isActive ? 'Active' : 'Inactive',
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsSection(VehicleData vehicle) {
    final mediaList = vehicle.media; // No need to cast it as List<dynamic>

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.lightGrey,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Documents',
            style: TextStyle(
              color: AppTheme.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (mediaList.isEmpty)
            const Center(
              child: Text(
                'No documents available',
                style: TextStyle(color: AppTheme.white),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: mediaList.length,
              itemBuilder: (context, index) {
                final media = mediaList[index]; // This is a Media object
                return _buildDocumentImage(media.mediaUrl); // Use media.mediaUrl instead of media['mediaUrl']
              },
            ),
        ],
      ),
    );
  }


  Widget _buildDocumentImage(String? imageUrl) {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryRed.withOpacity(0.3)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: _getImageWidget(imageUrl),
      ),
    );
  }

  Widget _getImageWidget(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container();
    }

    if (imageUrl.toLowerCase().endsWith('.pdf')) {
      return _buildPdfIcon();
    } else {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(
            color: AppTheme.primaryRed,
          ),
        ),
        errorWidget: (context, url, error) => const Center(
          child: Icon(
            Icons.error,
            color: AppTheme.primaryRed,
            size: 32,
          ),
        ),
      );
    }
  }

  Widget _buildPdfIcon() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.picture_as_pdf,
            size: 48,
            color: AppTheme.primaryRed,
          ),
          const SizedBox(height: 8),
          const Text(
            'PDF',
            style: TextStyle(
              color: AppTheme.primaryRed,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleInformation(VehicleData vehicle) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.lightGrey,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Vehicle Information',
            style: TextStyle(
              color: AppTheme.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            Icons.directions_car,
            'Vehicle Name',
            vehicle.vehicleName ?? 'Not available',
          ),
          _buildInfoRow(
            Icons.confirmation_number,
            'Vehicle Number',
            vehicle.vehicleNumber ?? 'Not available',
          ),
          _buildInfoRow(
            Icons.fire_truck_sharp,
            'Vehicle Model',
            vehicle.vehicleModel.toString() ?? 'Not available',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.charcoalBlack,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryRed.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.primaryRed),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: AppTheme.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}