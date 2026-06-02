import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class _Patient {
  final String name, avatarLetter;
  final CaregiverStatus status;
  final List<String> recentActivity;
  const _Patient({
    required this.name,
    required this.avatarLetter,
    required this.status,
    required this.recentActivity,
  });
}

class CaregiverScreen extends StatelessWidget {
  const CaregiverScreen({super.key});

  static final _patients = [
    _Patient(
      name: 'Ahmed Khan',
      avatarLetter: 'A',
      status: CaregiverStatus.missed,
      recentActivity: [
        'Called at 10:00 AM (04-05-2024)',
        'Missed Blood Pressure medicine at 9:00 AM',
        'Took Diabetes medicine at 8:00 AM',
      ],
    ),
    _Patient(
      name: 'Fatima Begum',
      avatarLetter: 'F',
      status: CaregiverStatus.onTime,
      recentActivity: [
        'Took painkiller at 11:30 AM (04-05-2024)',
        'Reminder sent for eye drops at 11:00 AM',
      ],
    ),
    _Patient(
      name: 'Muhammad Ali',
      avatarLetter: 'M',
      status: CaregiverStatus.lowStock,
      recentActivity: [
        'Refill request submitted (03-05-2024)',
        'Stock check at 2:00 PM (03-05-2024)',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final missedPatients = _patients
        .where((p) => p.status == CaregiverStatus.missed)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(children: [
          const Text('Caregiver Monitor'),
          Text('نگران (تنگران)',
              style: GoogleFonts.notoNastaliqUrdu(
                  fontSize: 11, color: AppColors.urduText)),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            onPressed: () => _showInviteDialog(context),
            tooltip: 'Invite Patient',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Missed dose alert banner
          if (missedPatients.isNotEmpty)
            _MissedDoseAlert(patient: missedPatients.first),

          const SizedBox(height: 16),

          SectionHeader(
            title: 'Patients Under Care',
            urduTitle: 'زیر نگرانی مریض',
          ),
          const SizedBox(height: 12),

          ..._patients.map((p) => _PatientCard(patient: p)),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  void _showInviteDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor:
            Theme.of(context).brightness == Brightness.dark
                ? AppColors.bgCard
                : Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Invite Patient'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
            'Enter the patient\'s phone number or email to send them a care circle invitation.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: ctrl,
            decoration: const InputDecoration(
              hintText: 'Phone or Email',
              prefixIcon: Icon(Icons.person_outline,
                  color: AppColors.primary),
            ),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Invitation sent!'),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
              ));
            },
            child: const Text('Send Invite'),
          ),
        ],
      ),
    );
  }
}

class _MissedDoseAlert extends StatelessWidget {
  final _Patient patient;
  const _MissedDoseAlert({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.danger.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.danger.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.notifications_off_outlined,
              color: AppColors.danger, size: 22),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Missed Dose Alert!',
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.danger)),
            Text('خوراک! (چھوٹ گئی)',
                style: GoogleFonts.notoNastaliqUrdu(
                    fontSize: 11, color: AppColors.danger)),
          ]),
        ]),
        const SizedBox(height: 8),
        Text(
          'Patient ${patient.name} missed Blood Pressure medicine at 9:00 AM.',
          style: GoogleFonts.poppins(
              fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger),
            child: const Text('View Details (تفصیلات دیکھیں)'),
          ),
        ),
      ]),
    );
  }
}

class _PatientCard extends StatelessWidget {
  final _Patient patient;
  const _PatientCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.bgCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.divider : Colors.grey.shade200,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          // Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(patient.avatarLetter,
                  style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(patient.name,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              StatusBadge(status: patient.status),
            ]),
          ),
        ]),
        const SizedBox(height: 14),

        // Recent activity
        Text('Recent Activity:',
            style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        ...patient.recentActivity.map((a) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(
              padding: EdgeInsets.only(top: 5),
              child: CircleAvatar(
                  radius: 3, backgroundColor: AppColors.textSecondary),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(a,
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppColors.textSecondary)),
            ),
          ]),
        )),
        const SizedBox(height: 14),

        // Action buttons
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.notifications_outlined, size: 16),
              label: Column(children: [
                const Text('Send Reminder'),
                Text('(یاد دہانی بھیجیں)',
                    style: GoogleFonts.notoNastaliqUrdu(fontSize: 9)),
              ]),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.call_outlined, size: 16),
              label: Column(children: [
                const Text('Call Patient'),
                Text('(مریض کو کال کریں)',
                    style: GoogleFonts.notoNastaliqUrdu(fontSize: 9)),
              ]),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.info,
                side: const BorderSide(color: AppColors.info),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}
