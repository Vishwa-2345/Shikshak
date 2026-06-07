import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';

class VoiceQueryBar extends StatelessWidget {
  final bool isListening;
  final VoidCallback onStart;
  final ValueChanged<String> onResult;

  const VoiceQueryBar({
    super.key,
    required this.isListening,
    required this.onStart,
    required this.onResult,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isListening ? AppColors.amberTint : AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            Icons.keyboard_voice,
            color: isListening ? AppColors.amber : AppColors.slateMuted,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isListening
                  ? 'Listening... Speak your problem'
                  : 'Press to Speak',
              style: TextStyle(
                fontSize: 14,
                color: isListening ? AppColors.slateDeep : AppColors.slateMuted,
              ),
            ),
          ),
          GestureDetector(
            onTap: onStart,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isListening ? AppColors.coral : AppColors.amber,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isListening ? Icons.mic : Icons.mic_none,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
