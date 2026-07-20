// lib/widgets/custom_header.dart
import 'package:flutter/material.dart';
import 'package:hemoku/models/user_model.dart';
import 'package:hemoku/screens/consistency_calendar_screen.dart';
import 'package:hemoku/screens/profile_screen.dart';
import 'package:hemoku/utils/app_colors.dart';

class CustomHeader extends StatelessWidget {
  final UserModel? user;

  const CustomHeader({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    // Tampilkan nama dari API, atau "Pengguna" jika data belum ada
    final String displayName = user?.fullname ?? 'Pengguna';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi, $displayName',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                const Text(
                  'Mari pantau kesehatanmu hari ini!',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const ConsistencyCalendarScreen()));
                },
                icon: const Icon(Icons.calendar_today, color: AppColors.primaryRed)
              ),
              IconButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
                },
                icon: const Icon(Icons.account_circle, size: 30, color: Colors.blue)
              ),
            ],
          ),
        ],
      ),
    );
  }
}