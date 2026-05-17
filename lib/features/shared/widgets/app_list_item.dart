import 'package:flutter/material.dart';

class AppListItem extends StatelessWidget {

  const AppListItem({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.color,
    this.trailing,
    this.onTap,
    this.trailingWidget,
  });
  final String title;
  final String? subtitle;
  final IconData icon;
  final int color;
  final String? trailing;
  final VoidCallback? onTap;
  final Widget? trailingWidget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          splashColor: Color(color).withValues(alpha: 0.08), // ✅
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Color(color).withValues(alpha: 0.1), // ✅
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Color(color), size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: TextStyle(color: isDark ? Colors.white38 : Colors.grey.shade500, fontSize: 12)),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) Text(trailing!, style: TextStyle(color: Color(color), fontWeight: FontWeight.w600, fontSize: 14)),
                if (trailingWidget != null) trailingWidget!,
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_left_rounded, color: Colors.grey.shade400, size: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}