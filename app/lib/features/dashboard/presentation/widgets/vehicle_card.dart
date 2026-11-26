import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../data/models/vehicle_availability_model.dart';
import 'slot_badge.dart';

/// Kartu kendaraan di dashboard.
/// Menampilkan foto, badge status tunggal, nama, jenis, dan daftar slot batch.
class VehicleCard extends StatelessWidget {
  final VehicleSlotModel vehicle;
  final VoidCallback? onReserveTap; // null = disabled (maintenance)

  const VehicleCard({
    super.key,
    required this.vehicle,
    this.onReserveTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Foto & Status Kendaraan (Tunggal) ───────────────────────
          Stack(
            children: [
              vehicle.photoUrl != null
                  ? Image.network(
                      vehicle.photoUrl!,
                      height: 144,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return _PlaceholderImage(
                          type: vehicle.type,
                          isLoading: true,
                        );
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          _PlaceholderImage(type: vehicle.type),
                    )
                  : _PlaceholderImage(type: vehicle.type),
              Positioned(
                top: 10,
                right: 10,
                child: _VehicleStatusBadge(status: vehicle.status),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Nama & Jenis Kendaraan ────────────────────────────
                Text(
                  vehicle.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  vehicle.type,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),

                // ── Label Status Slot Batch ───────────────────────────
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded,
                        size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      'Jadwal Slot Batch',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // ── Slots Tiap Batch ──────────────────────────────────
                if (vehicle.slots.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.scaffoldBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Belum ada batch aktif hari ini.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ...vehicle.slots.map(
                    (slot) => Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.scaffoldBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${slot.batchName} · ${slot.startTime}–${slot.endTime}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          SlotBadge(status: slot.status),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 12),

                // ── Tombol Reservasi ──────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: vehicle.isAvailable ? onReserveTap : null,
                    icon: Icon(
                      vehicle.isAvailable
                          ? Icons.add_circle_outline_rounded
                          : Icons.build_circle_outlined,
                      size: 17,
                    ),
                    label: Text(
                      vehicle.isAvailable
                          ? 'Reservasi Unit'
                          : 'Dalam Perawatan',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: vehicle.isAvailable
                          ? AppTheme.primaryColor
                          : Colors.grey.shade300,
                      foregroundColor: vehicle.isAvailable
                          ? Colors.white
                          : Colors.grey.shade600,
                      elevation: 0,
                      minimumSize: const Size.fromHeight(42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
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

class _PlaceholderImage extends StatelessWidget {
  final String type;
  final bool isLoading;

  const _PlaceholderImage({required this.type, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 144,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryColor.withValues(alpha: 0.12),
            AppTheme.skyAccent.withValues(alpha: 0.14),
          ],
        ),
      ),
      child: Center(
        child: isLoading
            ? const CircularProgressIndicator(strokeWidth: 2)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_shipping_rounded,
                    size: 46,
                    color: AppTheme.primaryColor.withValues(alpha: 0.45),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    type.toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: AppTheme.primaryColor.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _VehicleStatusBadge extends StatelessWidget {
  final String status;
  const _VehicleStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isAvailable = status == 'available';
    final color = isAvailable ? AppTheme.successColor : AppTheme.warningColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            isAvailable ? 'Tersedia' : 'Perawatan',
            style: GoogleFonts.plusJakartaSans(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
