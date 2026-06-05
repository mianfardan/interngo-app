import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';

class StatusChip extends StatelessWidget {
  final String status;
  final bool large;

  const StatusChip({super.key, required this.status, this.large = false});

  Color get _bgColor {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppTheme.pending.withOpacity(0.12);
      case 'reviewed':
        return AppTheme.accent.withOpacity(0.15);
      case 'accepted':
        return AppTheme.success.withOpacity(0.12);
      case 'rejected':
        return AppTheme.error.withOpacity(0.12);
      case 'shortlisted':
        return AppTheme.shortlisted.withOpacity(0.12);
      default:
        return Colors.grey.withOpacity(0.12);
    }
  }

  Color get _textColor {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppTheme.pending;
      case 'reviewed':
        return AppTheme.shortlisted;
      case 'accepted':
        return AppTheme.success;
      case 'rejected':
        return AppTheme.error;
      case 'shortlisted':
        return AppTheme.shortlisted;
      default:
        return Colors.grey;
    }
  }

  IconData get _icon {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.hourglass_empty_rounded;
      case 'reviewed':
        return Icons.visibility_rounded;
      case 'accepted':
        return Icons.check_circle_rounded;
      case 'rejected':
        return Icons.cancel_rounded;
      case 'shortlisted':
        return Icons.star_rounded;
      default:
        return Icons.circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 14 : 10,
        vertical: large ? 7 : 4,
      ),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: large ? 15 : 12, color: _textColor),
          const SizedBox(width: 4),
          Text(
            status[0].toUpperCase() + status.substring(1),
            style: GoogleFonts.poppins(
              fontSize: large ? 13 : 11,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
        ],
      ),
    );
  }
}
