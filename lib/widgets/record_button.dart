import 'package:flutter/material.dart';

class RecordButton extends StatelessWidget {
  final bool isRecording;
  final VoidCallback onPressed;

  const RecordButton({
    required this.isRecording,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isRecording ? Colors.red : Colors.white,
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: Icon(
          isRecording ? Icons.stop : Icons.videocam,
          color: isRecording ? Colors.white : Colors.red,
          size: 35,
        ),
      ),
    );
  }
}