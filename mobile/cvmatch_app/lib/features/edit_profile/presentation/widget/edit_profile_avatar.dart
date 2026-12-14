
import 'package:flutter/material.dart';

class EditProfileAvatar extends StatelessWidget {
  const EditProfileAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9EDF4)),
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              const CircleAvatar(
                radius: 48,
                backgroundColor: Color(0xFFE9F0FF),
                child: Icon(
                  Icons.person_rounded,
                  size: 56,
                  color: Color(0xFF2563EB),
                ),
              ),
             
            ],
          ),
          const SizedBox(height: 14),
          
          
          const Text(
            'Update your profile.',
            style: TextStyle(
              color: Color(0xFF2563EB),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
