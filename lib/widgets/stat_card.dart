import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/app_theme.dart';

class StatCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.color = AppTheme.primaryColor,
    this.onTap,
  });

  @override
  State<StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<StatCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: AppTheme.surface2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovering
                  ? widget.color.withAlpha(100)
                  : AppTheme.surfaceBorder.withAlpha(100),
              width: _hovering ? 1 : 0.5,
            ),
            boxShadow: _hovering
                ? [
                    BoxShadow(
                      color: widget.color.withAlpha(20),
                      blurRadius: 24,
                      spreadRadius: -4,
                    ),
                  ]
                : [],
          ),
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 14 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isMobile ? 8 : 10),
                      decoration: BoxDecoration(
                        color: widget.color.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: widget.color.withAlpha(40), width: 0.5),
                      ),
                      child: Icon(widget.icon,
                          color: widget.color, size: isMobile ? 20 : 24),
                    ),
                    const Spacer(),
                    if (widget.onTap != null)
                      AnimatedOpacity(
                        opacity: _hovering ? 1 : 0.4,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(Icons.arrow_outward_rounded,
                            size: 16, color: widget.color),
                      ),
                  ],
                ),
                SizedBox(height: isMobile ? 10 : 16),
                Text(widget.value,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: isMobile ? 24 : 32,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      letterSpacing: -1,
                    )),
                const SizedBox(height: 2),
                Text(widget.title,
                    style: GoogleFonts.plusJakartaSans(
                      color: AppTheme.textTertiary,
                      fontSize: isMobile ? 11 : 13,
                    ),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
