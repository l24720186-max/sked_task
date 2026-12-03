import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/backup_storage_service.dart';

/// Muestra lo que contiene un respaldo ya validado y, solo si el usuario
/// acepta, reemplaza con él los datos actuales.
Future<void> confirmAndRestoreBackup(
  BuildContext context,
  BackupStorageService service,
  BackupData data,
) async {
  String two(int n) => n.toString().padLeft(2, '0');
  final exportedAt = data.exportedAt;
  final dateLabel = exportedAt == null
      ? 'fecha desconocida'
      : '${two(exportedAt.day)}/${two(exportedAt.month)}/${exportedAt.year} '
            '${two(exportedAt.hour)}:${two(exportedAt.minute)}';

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogCtx) => AlertDialog(
      scrollable: true,
      title: const Text('Restaurar Respaldo'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Respaldo válido creado el $dateLabel. Contiene:'),
          const SizedBox(height: 10),
          Text('• ${data.subjects.length} materias'),
          Text('• ${data.schedules.length} clases de horario'),
          Text('• ${data.tasks.length} tareas'),
          Text(
            '• ${data.notes.length} notas en ${data.folders.length} carpetas',
          ),
          const SizedBox(height: 12),
          const Text(
            'Se reemplazarán todos los datos actuales del dispositivo.',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(dialogCtx, true),
          icon: const Icon(Icons.restore_rounded),
          label: const Text('Reemplazar datos'),
        ),
      ],
    ),
  );

  if (confirmed == true && context.mounted) {
    HapticFeedback.mediumImpact();
    await service.applyBackup(context, data);
  }
}
