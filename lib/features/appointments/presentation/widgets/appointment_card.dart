import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/status_chip.dart';
import 'package:app_medicament/features/appointments/domain/entities/appointment.dart';
import 'package:app_medicament/features/appointments/presentation/widgets/appointment_format.dart';
import 'package:material_ui/material_ui.dart';

/// Appointment card: title, doctor, date/time, location, accompanying
/// caregiver, and explicit status chip.
class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.accompanyingNames,
    required this.onTap,
  });

  final Appointment appointment;
  final String accompanyingNames;
  final VoidCallback onTap;

  static Key cardKey(String appointmentId) =>
      ValueKey('appointment_card_$appointmentId');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final material = MaterialLocalizations.of(context);
    final localTime = appointmentLocalTime(appointment);
    final date = formatAppointmentDate(material, localTime);
    final time = formatAppointmentTime(material, localTime);
    final clinicianName = appointment.clinicianName;
    final location = appointment.location;

    return Card(
      key: cardKey(appointment.id),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      appointment.title,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  SizedBox(width: tokens.spacing.sm),
                  StatusChip(status: appointmentAppStatus(appointment.status)),
                ],
              ),
              SizedBox(height: tokens.spacing.md),
              _IconLine(
                icon: Icons.schedule,
                text: l10n.appointmentDateTime(date, time),
              ),
              if (clinicianName != null) ...[
                SizedBox(height: tokens.spacing.xs),
                _IconLine(
                  icon: Icons.medical_services_outlined,
                  text: l10n.appointmentDoctorLine(clinicianName),
                ),
              ],
              if (location != null) ...[
                SizedBox(height: tokens.spacing.xs),
                _IconLine(
                  icon: Icons.place_outlined,
                  text: l10n.appointmentLocationLine(location),
                ),
              ],
              SizedBox(height: tokens.spacing.xs),
              _IconLine(
                icon: Icons.people_outline,
                text: l10n.appointmentAccompanyingLine(accompanyingNames),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Icon(
            icon,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(width: tokens.spacing.xs),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
