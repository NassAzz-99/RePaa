import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/validators.dart';
import '../providers/reservation_form_provider.dart';
import '../providers/reservation_list_provider.dart';
import '../widgets/receipt_widget.dart';

/// Form Reservasi.
/// Spesifikasi (03_reservasi.md):
/// - Tanggal, Batch (dropdown aktif), Kendaraan (dropdown, aktif setelah tanggal+batch dipilih)
/// - Unit Kerja (autocomplete), Jenis Kebutuhan (multiline)
/// - Jika dibuka dari dashboard dengan vehicleId, kendaraan sudah terisi
class ReservationFormScreen extends ConsumerStatefulWidget {
  final int? preSelectedVehicleId;

  const ReservationFormScreen({super.key, this.preSelectedVehicleId});

  @override
  ConsumerState<ReservationFormScreen> createState() =>
      _ReservationFormScreenState();
}

class _ReservationFormScreenState
    extends ConsumerState<ReservationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _workUnitCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    if (widget.preSelectedVehicleId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(reservationFormProvider.notifier)
            .setPreSelectedVehicleId(widget.preSelectedVehicleId);
      });
    }
  }

  @override
  void dispose() {
    _workUnitCtrl.dispose();
    _purposeCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _displayDate(DateTime date) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${date.day} ${months[date.month]} ${date.year}';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      helpText: 'Pilih Tanggal Reservasi',
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      ref.read(reservationFormProvider.notifier).setDate(_formatDate(picked));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final formState = ref.read(reservationFormProvider);
    if (formState.selectedBatch == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih batch terlebih dahulu.')),
      );
      return;
    }
    if (formState.selectedVehicle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kendaraan terlebih dahulu.')),
      );
      return;
    }
    await ref.read(reservationFormProvider.notifier).submit(
          workUnit: _workUnitCtrl.text.trim(),
          purpose: _purposeCtrl.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(reservationFormProvider);

    // Jika sukses, tampilkan struk pengajuan
    if (formState.isSuccess && formState.createdReservation != null) {
      return Scaffold(
        appBar: AppTheme.buildAppBar(title: 'Permohonan Diajukan'),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.warningColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.hourglass_top_rounded,
                  color: AppTheme.warningColor,
                  size: 46,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Permohonan Berhasil Diajukan!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.warningColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.warningColor),
                ),
                child: const Text(
                  'STATUS: MENUNGGU PERSETUJUAN (PENDING)',
                  style: TextStyle(
                    color: AppTheme.warningColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Permohonan reservasi Anda telah terkirim ke Administrator.\nAdmin akan memeriksa dan menyetujui atau menolak permohonan ini.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 16),
              ReceiptWidget(reservation: formState.createdReservation!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.read(reservationFormProvider.notifier).reset();
                  ref.read(reservationListProvider.notifier).load();
                  context.go('/riwayat');
                },
                child: const Text('Lihat Status di Riwayat'),
              ),
            ],
          ),
        ),
      );
    }

    final step1Done = _selectedDate != null && formState.selectedBatch != null;
    final step2Done = formState.selectedVehicle != null;
    final step3Done = _workUnitCtrl.text.trim().isNotEmpty &&
        _purposeCtrl.text.trim().length >= 5;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppTheme.buildAppBar(
        title: 'Form Reservasi',
        actions: [
          IconButton(
            icon: const Icon(Icons.history_outlined),
            tooltip: 'Riwayat Reservasi Saya',
            onPressed: () => context.go('/riwayat'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Banner Progres Langkah ──────────────────────────────
                  _StepProgressBanner(
                    step1Done: step1Done,
                    step2Done: step2Done,
                    step3Done: step3Done,
                  ),
                  const SizedBox(height: 16),

                  // Info kendaraan pre-selected dari dashboard
                  if (widget.preSelectedVehicleId != null)
                    const _InfoBanner(
                      message:
                          'Kendaraan dari dashboard sudah dipilih. Cukup pilih tanggal dan batch.',
                    ),

                  // Error banner
                  if (formState.errorMessage != null)
                    _ErrorBanner(message: formState.errorMessage!),

                  // ── Kartu 1: Waktu & Armada ─────────────────────────────
                  _FormGroupCard(
                    icon: Icons.event_available_rounded,
                    title: 'Waktu & Armada',
                    subtitle: 'Tentukan jadwal dan unit kendaraan',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tanggal
                        const _SectionLabel('Tanggal Reservasi'),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: _pickDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _selectedDate != null
                                    ? AppTheme.accentColor
                                    : const Color(0xFFCBD5E1),
                                width: _selectedDate != null ? 1.5 : 1,
                              ),
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  color: _selectedDate != null
                                      ? AppTheme.accentColor
                                      : AppTheme.textSecondary,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _selectedDate != null
                                        ? _displayDate(_selectedDate!)
                                        : 'Pilih tanggal reservasi',
                                    style: TextStyle(
                                      color: _selectedDate != null
                                          ? AppTheme.textPrimary
                                          : AppTheme.textSecondary,
                                      fontWeight: _selectedDate != null
                                          ? FontWeight.w500
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: _selectedDate != null
                                      ? AppTheme.accentColor
                                      : AppTheme.textSecondary,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Batch
                        const _SectionLabel('Batch / Waktu'),
                        DropdownButtonFormField<int>(
                          initialValue: formState.selectedBatch?.id,
                          isExpanded: true,
                          menuMaxHeight: 240,
                          hint: Text(
                            _selectedDate == null
                                ? 'Pilih tanggal dulu'
                                : 'Pilih batch',
                          ),
                          items: formState.batches
                              .map(
                                (b) => DropdownMenuItem(
                                  value: b.id,
                                  child: Text(b.displayLabel),
                                ),
                              )
                              .toList(),
                          onChanged: _selectedDate == null
                              ? null
                              : (id) {
                                  final batch = formState.batches
                                      .firstWhere((b) => b.id == id);
                                  ref
                                      .read(reservationFormProvider.notifier)
                                      .setBatch(batch);
                                },
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: _selectedDate == null
                                ? const Color(0xFFF8FAFC)
                                : Colors.white,
                            prefixIcon: Icon(
                              Icons.schedule_rounded,
                              color: formState.selectedBatch != null
                                  ? AppTheme.accentColor
                                  : AppTheme.textSecondary,
                            ),
                          ),
                          validator: (v) =>
                              v == null ? 'Batch wajib dipilih.' : null,
                        ),
                        const SizedBox(height: 16),

                        // Kendaraan
                        const _SectionLabel('Kendaraan'),
                        DropdownButtonFormField<int>(
                          initialValue: formState.selectedVehicle?.id,
                          hint: Text(
                            formState.selectedBatch == null
                                ? 'Pilih batch dulu'
                                : formState.availableVehicles.isEmpty
                                    ? 'Tidak ada kendaraan tersedia'
                                    : 'Pilih kendaraan',
                          ),
                          menuMaxHeight: 240,
                          isExpanded: true,
                          items: formState.availableVehicles
                              .map(
                                (v) => DropdownMenuItem(
                                  value: v.id,
                                  child: Text(v.name),
                                ),
                              )
                              .toList(),
                          onChanged: formState.selectedBatch == null
                              ? null
                              : (id) {
                                  final vehicle = formState.availableVehicles
                                      .firstWhere((v) => v.id == id);
                                  ref
                                      .read(reservationFormProvider.notifier)
                                      .setVehicle(vehicle);
                                },
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: formState.selectedBatch == null
                                ? const Color(0xFFF8FAFC)
                                : Colors.white,
                            prefixIcon: Icon(
                              Icons.local_shipping_outlined,
                              color: formState.selectedVehicle != null
                                  ? AppTheme.accentColor
                                  : AppTheme.textSecondary,
                            ),
                          ),
                          validator: (v) =>
                              v == null ? 'Kendaraan wajib dipilih.' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Kartu 2: Detail Kebutuhan ───────────────────────────
                  _FormGroupCard(
                    icon: Icons.description_outlined,
                    title: 'Detail Kebutuhan',
                    subtitle: 'Informasi unit kerja dan keperluan',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Unit Kerja (autocomplete)
                        const _SectionLabel('Unit Kerja'),
                        Autocomplete<String>(
                          optionsBuilder: (textEditingValue) async {
                            if (textEditingValue.text.length < 2) return [];
                            await ref
                                .read(reservationFormProvider.notifier)
                                .searchWorkUnits(textEditingValue.text);
                            return ref
                                .read(reservationFormProvider)
                                .workUnitSuggestions;
                          },
                          onSelected: (value) {
                            setState(() => _workUnitCtrl.text = value);
                          },
                          fieldViewBuilder: (context, controller, focusNode,
                              onFieldSubmitted) {
                            return TextFormField(
                              controller: controller,
                              focusNode: focusNode,
                              decoration: InputDecoration(
                                hintText: 'Ketik unit kerja...',
                                prefixIcon: Icon(
                                  Icons.business_outlined,
                                  color: _workUnitCtrl.text.trim().isNotEmpty
                                      ? AppTheme.accentColor
                                      : AppTheme.textSecondary,
                                ),
                              ),
                              validator: (v) =>
                                  Validators.required(v, 'Unit kerja'),
                              onChanged: (val) =>
                                  setState(() => _workUnitCtrl.text = val),
                            );
                          },
                        ),
                        const SizedBox(height: 16),

                        // Jenis Kebutuhan
                        const _SectionLabel('Jenis Kebutuhan'),
                        TextFormField(
                          controller: _purposeCtrl,
                          maxLines: 4,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            hintText: 'Deskripsikan jenis kebutuhan...',
                            alignLabelWithHint: true,
                          ),
                          validator: (v) =>
                              Validators.minLength(v, 5, 'Jenis kebutuhan'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── Tombol Aksi ─────────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            backgroundColor: Colors.white,
                          ),
                          onPressed: () => context.go('/home'),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: formState.isSubmitting ? null : _submit,
                          icon: formState.isSubmitting
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.send_rounded, size: 18),
                          label: Text(
                            formState.isSubmitting
                                ? 'Mengajukan...'
                                : 'Ajukan Reservasi',
                          ),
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
    );
  }
}

class _StepProgressBanner extends StatelessWidget {
  final bool step1Done;
  final bool step2Done;
  final bool step3Done;

  const _StepProgressBanner({
    required this.step1Done,
    required this.step2Done,
    required this.step3Done,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengajuan Reservasi Armada',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Lengkapi 3 langkah di bawah untuk mengajukan permohonan.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StepItem(number: '1', label: 'Jadwal', isDone: step1Done),
              _StepConnector(isDone: step1Done),
              _StepItem(number: '2', label: 'Armada', isDone: step2Done),
              _StepConnector(isDone: step2Done),
              _StepItem(number: '3', label: 'Keperluan', isDone: step3Done),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final String number;
  final String label;
  final bool isDone;

  const _StepItem({
    required this.number,
    required this.label,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDone
        ? AppTheme.skyAccent
        : Colors.white.withValues(alpha: 0.14);
    final fgColor = isDone ? AppTheme.primaryVariant : Colors.white;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: isDone
                  ? AppTheme.skyAccent
                  : Colors.white.withValues(alpha: 0.35),
              width: 1.5,
            ),
          ),
          child: Center(
            child: isDone
                ? Icon(Icons.check_rounded, size: 16, color: fgColor)
                : Text(
                    number,
                    style: TextStyle(
                      color: fgColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: isDone
                ? AppTheme.skyAccent
                : Colors.white.withValues(alpha: 0.85),
            fontSize: 11.5,
            fontWeight: isDone ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _StepConnector extends StatelessWidget {
  final bool isDone;
  const _StepConnector({required this.isDone});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(top: 13, left: 8, right: 8),
        decoration: BoxDecoration(
          color: isDone
              ? AppTheme.skyAccent
              : Colors.white.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _FormGroupCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  const _FormGroupCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppTheme.accentColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          child,
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  final String message;
  const _InfoBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.accentColor.withValues(alpha: 0.1),
        border: Border.all(color: AppTheme.accentColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppTheme.accentColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                  color: AppTheme.accentColor, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.dangerColor.withValues(alpha: 0.1),
        border: Border.all(color: AppTheme.dangerColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline,
              color: AppTheme.dangerColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                  color: AppTheme.dangerColor, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
