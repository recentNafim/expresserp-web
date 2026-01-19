

import 'package:flutter/material.dart';

class ExpressErpAboutScreen extends StatelessWidget {
  const ExpressErpAboutScreen({super.key});

  static const String routeName = "EXPRESS_ERP_ABOUT";
  static const String routePath = "/express-erp-about";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("About ExpressERP"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header
            _HeaderCard(
              title: "ExpressERP",
              subtitle:
              "An all-in-one ERP solution for managing business operations, transport, inventory, HRM, and tasks — in one place.",
              badgeText: "MIS Department",
              icon: Icons.apartment_rounded,
            ),

            const SizedBox(height: 14),

            // About
            const _SectionCard(
              title: "Overview",
              icon: Icons.info_outline_rounded,
              children: [
                Text(
                  "ExpressERP is a modern ERP mobile application designed to make daily operations faster, simpler, and more efficient. "
                      "It provides a unified platform to manage core workflows across departments and track progress in real time.",
                  textAlign: TextAlign.justify,
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Modules
            const _SectionCard(
              title: "Core Modules",
              icon: Icons.grid_view_rounded,
              children: [
                _ChipWrap(items: [
                  "Business Management",
                  "Transport Management",
                  "Inventory Management",
                  "HRM Management",
                  "Task Management",
                ]),
              ],
            ),

            const SizedBox(height: 14),

            // Credits
            const _SectionCard(
              title: "Development & Management",
              icon: Icons.groups_rounded,
              children: [
                _InfoRow(
                  label: "Flutter (Mobile App) Development",
                  value: "Nafim Ahmed",
                  icon: Icons.phone_android_rounded,
                ),
                _DividerLine(),
                _InfoRow(
                  label: "Backend Development",
                  value: "Mr. Shahidul Islam",
                  icon: Icons.dns_rounded,
                ),
                _DividerLine(),
                _InfoRow(
                  label: "Developed by",
                  value: "MIS Department",
                  icon: Icons.business_center_rounded,
                ),
                _DividerLine(),
                _InfoRow(
                  label: "Overall Project Management",
                  value: "MD. Mahfuz Alam (DGM)",
                  icon: Icons.verified_rounded,
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Footer
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cs.outlineVariant.withOpacity(.4)),
              ),
              child: Column(
                children: [
                  Icon(Icons.check_circle_rounded, color: cs.primary),
                  const SizedBox(height: 8),
                  Text(
                    "Built to streamline operations and improve productivity.",
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "© ${DateTime.now().year} ExpressERP",
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withOpacity(.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// =====================
/// Widgets (Private)
/// =====================

class _HeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badgeText;
  final IconData icon;

  const _HeaderCard({
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primary.withOpacity(.12),
            cs.secondary.withOpacity(.10),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant.withOpacity(.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 30, color: cs.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primary.withOpacity(.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: cs.primary.withOpacity(.25)),
                      ),
                      child: Text(
                        badgeText,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.3,
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(.85),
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

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant.withOpacity(.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: cs.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _ChipWrap extends StatelessWidget {
  final List<String> items;
  const _ChipWrap({required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: items
          .map(
            (e) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: cs.primary.withOpacity(.08),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: cs.primary.withOpacity(.18)),
          ),
          child: Text(
            e,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      )
          .toList(),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: cs.primary, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodyMedium?.color?.withOpacity(.85),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DividerLine extends StatelessWidget {
  const _DividerLine();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Container(
        height: 1,
        width: double.infinity,
        color: cs.outlineVariant.withOpacity(.35),
      ),
    );
  }
}
