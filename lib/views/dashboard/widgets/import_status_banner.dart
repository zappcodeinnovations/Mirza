import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/data_import_controller.dart';
import '../../../core/app_theme.dart';
import 'data_import_prompt_dialog.dart';

class ImportStatusBanner extends StatelessWidget {
  const ImportStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    DataImportController? importCtrl;
    try {
      importCtrl = context.watch<DataImportController>();
    } catch (_) {
      return const SizedBox.shrink();
    }

    final job = importCtrl.activeJob;
    if (job == null) return const SizedBox.shrink();

    final Color bgColor;
    final Color accentColor;
    final IconData icon;
    final String title;
    final String subtitle;

    if (job.isRunning) {
      bgColor = AppTheme.softBlueBg;
      accentColor = AppTheme.primaryBlue;
      icon = Icons.sync_rounded;
      title = job.progressPct > 0
          ? 'Processing your data (${job.progressPct}%)...'
          : 'Processing your data in backend...';
      subtitle = 'Usually takes 4–5 minutes. You can keep using the app.';
    } else if (job.isCompleted) {
      bgColor = AppTheme.softGreenBg;
      accentColor = AppTheme.successGreen;
      icon = Icons.check_circle_outline_rounded;
      title = 'Your sales data is ready!';
      subtitle = 'Dashboard metrics have been updated.';
    } else {
      bgColor = AppTheme.softRedBg;
      accentColor = AppTheme.errorRed;
      icon = Icons.error_outline_rounded;
      title = 'Data import failed';
      subtitle = job.errorMessage ?? 'Please try uploading your file again.';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 2),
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
              if (job.isFailed)
                TextButton(
                  onPressed: () => showDataImportDialog(context),
                  child: const Text('Retry'),
                ),
              if (!job.isRunning)
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  color: AppTheme.textMuted,
                  onPressed: importCtrl.dismissBanner,
                ),
            ],
          ),
          if (job.isRunning) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: job.progressPct > 0 ? job.progressPct / 100.0 : null,
                minHeight: 6,
                backgroundColor: Colors.white,
                valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
