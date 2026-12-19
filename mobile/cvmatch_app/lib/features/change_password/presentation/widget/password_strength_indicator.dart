import 'package:flutter/material.dart';

enum PasswordStrength { weak, medium, strong }

class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({super.key, required this.password});

  final String password;

  PasswordStrength get _strength {
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(password);
    final hasNumber = RegExp(r'\d').hasMatch(password);
    if (password.length < 8 || !hasLetter || !hasNumber) {
      return PasswordStrength.weak;
    }

    final hasUppercase = RegExp(r'[A-Z]').hasMatch(password);
    final hasLowercase = RegExp(r'[a-z]').hasMatch(password);
    final hasSpecialCharacter = RegExp(r'[^A-Za-z0-9]').hasMatch(password);
    if (hasUppercase && hasLowercase && hasSpecialCharacter) {
      return PasswordStrength.strong;
    }
    return PasswordStrength.medium;
  }

  Color get _strengthColor => switch (_strength) {
    PasswordStrength.weak => const Color(0xFFB54747),
    PasswordStrength.medium => const Color(0xFFB7791F),
    PasswordStrength.strong => const Color(0xFF16845B),
  };

  String get _description => switch (_strength) {
    PasswordStrength.weak => 'Use 8+ characters with letters and numbers.',
    PasswordStrength.medium =>
      'Add uppercase, lowercase and a symbol for a stronger password.',
    PasswordStrength.strong =>
      'Strong password: mixed case, numbers and symbols.',
  };

  @override
  Widget build(BuildContext context) {
    final activeSegments = _strength.index + 1;

    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(3, (index) {
              return Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsets.only(right: index == 2 ? 0 : 6),
                  decoration: BoxDecoration(
                    color: index < activeSegments
                        ? _strengthColor
                        : const Color(0xFFE9EDF4),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                'Password strength: ',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              Text(
                _strength.name[0].toUpperCase() + _strength.name.substring(1),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _strengthColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _description,
            style: const TextStyle(
              fontSize: 11,
              height: 1.35,
              color: Color(0xFF7A8799),
            ),
          ),
        ],
      ),
    );
  }
}
