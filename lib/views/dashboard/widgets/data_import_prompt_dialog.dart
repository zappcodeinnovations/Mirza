import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../controllers/dashboard_controller.dart';
import '../../../controllers/data_import_controller.dart';
import '../../../core/app_theme.dart';
import '../../../models/data_import_model.dart';

Future<void> showDataImportDialog(
  BuildContext context, {
  bool isFirstTimePrompt = false,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: !isFirstTimePrompt,
    builder: (_) => DataImportPromptDialog(isFirstTimePrompt: isFirstTimePrompt),
  );
}

class DataImportPromptDialog extends StatefulWidget {
  final bool isFirstTimePrompt;

  const DataImportPromptDialog({
    super.key,
    this.isFirstTimePrompt = false,
  });

  @override
  State<DataImportPromptDialog> createState() => _DataImportPromptDialogState();
}

class _DataImportPromptDialogState extends State<DataImportPromptDialog>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  File? _selectedFile;
  String _selectedFileName = '';
  String _selectedDataType = 'sales';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataImportController>().loadPlatforms();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'xlsx', 'xls'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _selectedFileName = result.files.single.name;
      });
    }
  }

  Future<void> _uploadSelectedFile() async {
    if (_selectedFile == null) return;
    final importCtrl = context.read<DataImportController>();
    final dashboardCtrl = context.read<DashboardController?>();

    final ok = await importCtrl.uploadSalesFile(
      _selectedFile!,
      dataType: _selectedDataType,
      onCompleted: () => dashboardCtrl?.fetchMetrics(showLoadingIndicator: false),
    );

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Data uploaded! Processing in backend (~4–5 mins).',
          ),
          backgroundColor: AppTheme.successGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            importCtrl.errorMessage ?? 'Upload failed. Please try again.',
          ),
          backgroundColor: AppTheme.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<void> _openConnectSheet(EcommercePlatformModel platform) async {
    final formKey = GlobalKey<FormState>();
    final storeController = TextEditingController(text: platform.storeName ?? '');
    final tokenController = TextEditingController();

    final isShopify = platform.id == 'shopify';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Connect ${platform.name}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.deepNavy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isShopify
                      ? 'Enter your Shopify store domain to sync orders, SKUs & inventory.'
                      : 'Enter your ${platform.name} store details to start syncing sales.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: storeController,
                  decoration: InputDecoration(
                    labelText: isShopify
                        ? 'Shopify Store Domain'
                        : '${platform.name} Store Name / ID',
                    hintText: isShopify
                        ? 'your-store.myshopify.com'
                        : 'My Store',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  validator: (val) {
                    final v = val?.trim() ?? '';
                    if (v.isEmpty) return 'This field is required';
                    if (isShopify && !v.contains('.')) {
                      return 'Enter a valid domain (e.g. store.myshopify.com)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: tokenController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: isShopify
                        ? 'Admin API Access Token (Optional for OAuth)'
                        : 'API Key / Secret',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Consumer<DataImportController>(
                  builder: (_, importCtrl, __) {
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: importCtrl.isConnecting
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              final dashboardCtrl =
                                  context.read<DashboardController?>();
                              final payload = <String, dynamic>{
                                if (isShopify)
                                  'store_domain': storeController.text.trim()
                                else
                                  'store_name': storeController.text.trim(),
                                if (tokenController.text.trim().isNotEmpty)
                                  'api_token': tokenController.text.trim(),
                              };

                              final res = await importCtrl.connectPlatform(
                                platform.id,
                                payload,
                                onCompleted: () => dashboardCtrl?.fetchMetrics(
                                  showLoadingIndicator: false,
                                ),
                              );

                              if (!mounted) return;
                              final authUrl = res['auth_url']?.toString();
                              if (authUrl != null && authUrl.isNotEmpty) {
                                final uri = Uri.tryParse(authUrl);
                                if (uri != null) {
                                  await launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  );
                                }
                              }

                              if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                              if (res['success'] == true && mounted) {
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${platform.name} connected! Syncing sales in background (~4–5 mins).',
                                    ),
                                    backgroundColor: AppTheme.successGreen,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              } else if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      res['message']?.toString() ??
                                          'Could not connect ${platform.name}.',
                                    ),
                                    backgroundColor: AppTheme.errorRed,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                      child: importCtrl.isConnecting
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text('Connect ${platform.name}'),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: AppTheme.cardSurface,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.softBlueBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.cloud_upload_outlined,
                      color: AppTheme.primaryBlue,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Import Your Data',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.deepNavy,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Upload files or connect your e-commerce store',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!widget.isFirstTimePrompt)
                    IconButton(
                      icon: const Icon(Icons.close, color: AppTheme.textMuted),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.softOrangeBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppTheme.warningOrange.withValues(alpha: 0.3),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      color: AppTheme.warningOrange,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Importing & processing takes ~4–5 minutes. Once uploaded, your data goes to the backend and processes automatically.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.35,
                          color: AppTheme.deepNavy,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.subtleSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: AppTheme.textSecondary,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  tabs: const [
                    Tab(text: 'Upload File'),
                    Tab(text: 'Connect Store'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildUploadTab(),
                    _buildPlatformsTab(),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () async {
                    if (widget.isFirstTimePrompt) {
                      await context
                          .read<DataImportController>()
                          .skipImportPopup();
                    }
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: Text(
                    widget.isFirstTimePrompt ? 'Skip for now' : 'Close',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Data Type',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.deepNavy,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final entry in const [
                ('sales', 'Sales Data'),
                ('products', 'Products'),
                ('stock', 'Inventory'),
              ])
                ChoiceChip(
                  label: Text(entry.$2),
                  selected: _selectedDataType == entry.$1,
                  selectedColor: AppTheme.softBlueBg,
                  labelStyle: TextStyle(
                    color: _selectedDataType == entry.$1
                        ? AppTheme.primaryBlue
                        : AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) {
                    setState(() => _selectedDataType = entry.$1);
                  },
                ),
            ],
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: _pickFile,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
              decoration: BoxDecoration(
                color: AppTheme.softBlueBg.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.upload_file_rounded,
                    size: 34,
                    color: AppTheme.primaryBlue,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _selectedFileName.isEmpty
                        ? 'Tap to select CSV or Excel file'
                        : _selectedFileName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.deepNavy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Supported: .csv, .xlsx, .xls',
                    style: TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Consumer<DataImportController>(
            builder: (_, importCtrl, __) {
              return ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: (_selectedFile == null || importCtrl.isUploading)
                    ? null
                    : _uploadSelectedFile,
                icon: importCtrl.isUploading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.cloud_done_outlined),
                label: Text(
                  importCtrl.isUploading
                      ? 'Uploading to Backend...'
                      : 'Upload Data',
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformsTab() {
    return Consumer<DataImportController>(
      builder: (context, importCtrl, _) {
        if (importCtrl.isLoadingPlatforms) {
          return const Center(child: CircularProgressIndicator());
        }
        final platforms = importCtrl.platforms;
        return ListView.separated(
          shrinkWrap: true,
          itemCount: platforms.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final p = platforms[index];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.subtleSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.id == 'shopify'
                          ? AppTheme.softGreenBg
                          : AppTheme.softBlueBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      p.id == 'shopify'
                          ? Icons.shopping_bag_outlined
                          : Icons.store_outlined,
                      color: p.id == 'shopify'
                          ? AppTheme.successGreen
                          : AppTheme.primaryBlue,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              p.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: AppTheme.deepNavy,
                              ),
                            ),
                            if (p.isConnected) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.softGreenBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Connected',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.successGreen,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          p.storeName?.isNotEmpty == true
                              ? p.storeName!
                              : p.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (p.isConnected)
                    TextButton(
                      onPressed: () => importCtrl.triggerPlatformSync(p.id),
                      child: const Text('Sync'),
                    )
                  else
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => _openConnectSheet(p),
                      child: const Text(
                        'Connect',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
