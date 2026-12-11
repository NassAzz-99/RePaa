import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../notification/presentation/screens/notification_screen.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/vehicle_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _selectedFilter = 'Semua';

  static const _filters = ['Semua', 'Tersedia', 'Forklift', 'Lift Truck'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dashboardProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardProvider);
    final authState = ref.watch(authProvider);
    final vehicles = state.data?.vehicles ?? [];
    final userName = authState.user?.name.split(' ').first ?? 'Pengguna';

    final availableCount = vehicles.where((v) => v.isAvailable).length;
    final emptySlotCount = vehicles.fold<int>(
      0,
      (sum, v) => sum + v.slots.where((s) => s.status == 'empty').length,
    );

    final filteredVehicles = vehicles.where((v) {
      switch (_selectedFilter) {
        case 'Tersedia':
          return v.isAvailable;
        case 'Forklift':
          return v.type.toLowerCase().contains('forklift');
        case 'Lift Truck':
          return v.type.toLowerCase().contains('lift truck');
        default:
          return true;
      }
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.asset(
                'assets/images/logo_repaa.png',
                width: 26,
                height: 26,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 9),
            const Text(
              'PAA Fleet Hub',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
        actions: [
          NotificationBell(onTap: () => context.go('/notifikasi')),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // â”€â”€ Bento Hero Header (Gradient + Glass) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Container(
              decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    child: GlassCard(
                      padding: const EdgeInsets.all(20),
                      borderRadius: 20,
                      enableBlur: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Baris atas: Sapaan + CTA
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            runSpacing: 12,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.92),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.calendar_today_rounded,
                                          size: 12,
                                          color: AppTheme.primaryVariant,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          state.data?.date ?? 'Hari Ini',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.primaryVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Halo, $userName',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Pantau ketersediaan armada & slot batch secara real-time',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color:
                                          Colors.white.withValues(alpha: 0.72),
                                    ),
                                  ),
                                ],
                              ),
                              ElevatedButton.icon(
                                onPressed: () => context.go('/reservasi'),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Buat Reservasi'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.skyAccent,
                                  foregroundColor: AppTheme.primaryVariant,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  minimumSize: const Size(0, 40),
                                  textStyle: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // Bento Mini Stat Pills
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _HeroStatPill(
                                icon: Icons.local_shipping_outlined,
                                label: 'Unit Siap Pakai',
                                value: vehicles.isEmpty
                                    ? '-'
                                    : '$availableCount / ${vehicles.length} Unit',
                              ),
                              _HeroStatPill(
                                icon: Icons.event_available_outlined,
                                label: 'Slot Kosong',
                                value: vehicles.isEmpty
                                    ? '-'
                                    : '$emptySlotCount Batch',
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.14),
                                  ),
                                ),
                                child: const Wrap(
                                  spacing: 12,
                                  runSpacing: 4,
                                  children: [
                                    _LegendItem(
                                        color: AppTheme.successColor,
                                        label: 'Kosong'),
                                    _LegendItem(
                                        color: AppTheme.warningColor,
                                        label: 'Menunggu'),
                                    _LegendItem(
                                        color: AppTheme.dangerColor,
                                        label: 'Dipesan'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // â”€â”€ Konten Utama (Max Width 1200) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Loading
                    if (state.isLoading && state.data == null)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(child: CircularProgressIndicator()),
                      ),

                    // Error
                    if (!state.isLoading &&
                        state.errorMessage != null &&
                        state.data == null)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline,
                                  size: 48, color: AppTheme.dangerColor),
                              const SizedBox(height: 12),
                              Text(
                                state.errorMessage!,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  color: AppTheme.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => ref
                                    .read(dashboardProvider.notifier)
                                    .refresh(),
                                icon: const Icon(Icons.refresh, size: 16),
                                label: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Empty
                    if (!state.isLoading &&
                        state.errorMessage == null &&
                        vehicles.isEmpty)
                      const Padding(
                        padding:
                            EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.directions_car_outlined,
                                  size: 48, color: AppTheme.textSecondary),
                              SizedBox(height: 8),
                              Text(
                                'Tidak ada kendaraan tersedia saat ini.',
                                style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Filter & Daftar Kendaraan
                    if (vehicles.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Armada Tersedia',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '${filteredVehicles.length} unit',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: _filters.map((filter) {
                            final isSelected = _selectedFilter == filter;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(filter),
                                selected: isSelected,
                                onSelected: (_) =>
                                    setState(() => _selectedFilter = filter),
                                selectedColor: AppTheme.primaryColor,
                                backgroundColor: Colors.white,
                                side: BorderSide(
                                  color: isSelected
                                      ? AppTheme.primaryColor
                                      : const Color(0xFFE2E8F0),
                                ),
                                labelStyle: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppTheme.textSecondary,
                                ),
                                showCheckmark: false,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (filteredVehicles.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Center(
                            child: Text(
                              'Tidak ada unit untuk filter "$_selectedFilter".',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppTheme.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final width = constraints.maxWidth;
                              final cols = width >= 940
                                  ? 3
                                  : (width >= 600 ? 2 : 1);

                              if (cols == 1) {
                                return Column(
                                  children: filteredVehicles
                                      .map((v) => Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 14),
                                            child: VehicleCard(
                                              vehicle: v,
                                              onReserveTap: v.isAvailable
                                                  ? () => context.go(
                                                        '/reservasi',
                                                        extra: {
                                                          'vehicle_id': v.id
                                                        },
                                                      )
                                                  : null,
                                            ),
                                          ))
                                      .toList(),
                                );
                              }

                              final rows = <Widget>[];
                              for (var i = 0;
                                  i < filteredVehicles.length;
                                  i += cols) {
                                final rowItems =
                                    filteredVehicles.skip(i).take(cols).toList();
                                rows.add(
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        for (var j = 0; j < cols; j++) ...[
                                          if (j > 0) const SizedBox(width: 16),
                                          Expanded(
                                            child: j < rowItems.length
                                                ? VehicleCard(
                                                    vehicle: rowItems[j],
                                                    onReserveTap:
                                                        rowItems[j].isAvailable
                                                            ? () => context.go(
                                                                  '/reservasi',
                                                                  extra: {
                                                                    'vehicle_id':
                                                                        rowItems[j]
                                                                            .id
                                                                  },
                                                                )
                                                            : null,
                                                  )
                                                : const SizedBox.shrink(),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              }
                              return Column(children: rows);
                            },
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _HeroStatPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.skyAccent.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.skyAccent),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  color: Colors.white.withValues(alpha: 0.68),
                ),
              ),
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}
