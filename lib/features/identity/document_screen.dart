import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/dependencies.dart';
import '../../app/routes.dart';
import '../../core/media/placeholder_image.dart';
import '../../core/security/secure_image_store.dart';
import '../../core/validation/validators.dart';
import '../../domain/models.dart';
import 'camera_area.dart';
import 'identity_camera.dart';
import 'identity_flow_cubit.dart';

/// Screen 4: choose a document and photograph or upload it.
class DocumentScreen extends StatefulWidget {
  const DocumentScreen({super.key});

  @override
  State<DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends State<DocumentScreen> {
  late final IdentityCamera _camera = IdentityCamera(
    permission: context.read<AppDependencies>().cameraPermission,
    lens: CameraLensDirection.back,
  );
  late final AppLifecycleListener _lifecycle;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _camera.init();
    // Free the camera in the background; pick up a Settings change on return.
    _lifecycle = AppLifecycleListener(
      onInactive: _camera.pause,
      onResume: _camera.recheck,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _camera.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() task) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await task();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _capture() => _run(() async {
    final cubit = context.read<IdentityFlowCubit>();
    final label = _documentLabel(cubit.state.documentType);
    final bytes = await _camera.capture() ?? await placeholderPhoto(label);
    await cubit.addDocumentPhoto(bytes);
  });

  Future<void> _pick(FileType type) => _run(() async {
    final cubit = context.read<IdentityFlowCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final file = await FilePicker.pickFile(
      type: type,
      allowedExtensions: type == FileType.custom
          ? allowedDocumentExtensions
          : null,
    );
    if (file == null) return;
    final error = await cubit.addDocumentFile(
      fileName: file.name,
      sizeBytes: await file.length() ?? 0,
      readBytes: file.readAsBytes,
    );
    // The picker keeps its own copy in the cache; we only keep ours.
    await FilePicker.clearTemporaryFiles();
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  });

  // Most phones (and the emulator) can't open two cameras at once, so the
  // back camera is released before the selfie check opens the front one.
  Future<void> _continue() async {
    final navigator = Navigator.of(context);
    await _camera.pause();
    await navigator.pushNamed(AppRoutes.identityLiveness);
    if (mounted) await _camera.recheck();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<IdentityFlowCubit>().state;
    final c = context.wmColors;
    final document = state.document;

    return PopScope(
      // Leaving here abandons the flow, so the captures are deleted.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) context.read<IdentityFlowCubit>().abandon();
      },
      child: Scaffold(
        appBar: AppBar(title: const WmScreenTitle('Verify identity')),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(WmSpacing.screen),
                  children: [
                    const WmStepIndicator(
                      current: 1,
                      total: 3,
                      label: 'Identity document',
                    ),
                    const SizedBox(height: WmSpacing.lg),
                    WmSegmentedControl<DocumentType>(
                      segments: const [
                        (DocumentType.passport, 'Passport'),
                        (DocumentType.nationalId, 'National ID'),
                        (DocumentType.licence, 'Licence'),
                      ],
                      selected: state.documentType,
                      onChanged: document == null
                          ? context.read<IdentityFlowCubit>().selectDocumentType
                          : null,
                    ),
                    const SizedBox(height: WmSpacing.lg),
                    if (document == null) ...[
                      WmDocumentFrame(
                        child: CameraArea(
                          camera: _camera,
                          purpose: 'to photograph your document',
                          placeholderLabel: 'photo',
                        ),
                      ),
                      const SizedBox(height: WmSpacing.md),
                      Text(
                        state.documentType == DocumentType.passport
                            ? 'Fit the photo page inside the frame'
                            : 'Fit the front of the card inside the frame',
                        textAlign: TextAlign.center,
                        style: WmTypography.body.copyWith(color: c.textPrimary),
                      ),
                      const SizedBox(height: WmSpacing.sm),
                      const Wrap(
                        alignment: WrapAlignment.center,
                        spacing: WmSpacing.sm,
                        runSpacing: WmSpacing.sm,
                        children: [
                          WmTag('No glare'),
                          WmTag('All corners visible'),
                          WmTag('In focus'),
                        ],
                      ),
                    ] else
                      _CapturedPreview(image: document),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  WmSpacing.screen,
                  WmSpacing.sm,
                  WmSpacing.screen,
                  WmSpacing.lg,
                ),
                child: document == null
                    ? _CaptureBar(
                        busy: _busy,
                        onUpload: () => _pick(FileType.custom),
                        onShutter: _capture,
                        onPhotos: () => _pick(FileType.image),
                      )
                    : Column(
                        children: [
                          WmButton(
                            label: 'Use this photo',
                            onPressed: _continue,
                          ),
                          const SizedBox(height: WmSpacing.sm),
                          WmButton(
                            label: 'Retake',
                            variant: WmButtonVariant.secondary,
                            onPressed: context
                                .read<IdentityFlowCubit>()
                                .retakeDocument,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _documentLabel(DocumentType type) => switch (type) {
    DocumentType.passport => 'Passport',
    DocumentType.nationalId => 'National ID',
    DocumentType.licence => 'Licence',
  };
}

class _CaptureBar extends StatelessWidget {
  const _CaptureBar({
    required this.busy,
    required this.onUpload,
    required this.onShutter,
    required this.onPhotos,
  });

  final bool busy;
  final VoidCallback onUpload;
  final VoidCallback onShutter;
  final VoidCallback onPhotos;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final upload = WmButton(
      label: 'Upload a file',
      variant: WmButtonVariant.text,
      expand: false,
      onPressed: busy ? null : onUpload,
    );
    final photos = WmIconButton(
      glyph: WmIconGlyph.image,
      semanticLabel: 'Choose from photos',
      onPressed: busy ? null : onPhotos,
    );
    final shutter = Semantics(
      button: true,
      label: 'Take photo',
      enabled: !busy,
      onTap: busy ? null : onShutter,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: busy ? null : onShutter,
        child: Container(
          width: 72,
          height: 72,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: c.textPrimary, width: 3),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: busy ? c.surfaceMuted : c.primary,
            ),
          ),
        ),
      ),
    );

    // Large text: the side buttons go under the shutter so "Upload a file"
    // isn't squeezed into a narrow column.
    if (MediaQuery.textScalerOf(context).scale(1) >= 1.4) {
      return Column(
        children: [
          shutter,
          const SizedBox(height: WmSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Align(alignment: Alignment.centerLeft, child: upload),
              ),
              photos,
            ],
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(
          child: Align(alignment: Alignment.centerLeft, child: upload),
        ),
        shutter,
        Expanded(
          child: Align(alignment: Alignment.centerRight, child: photos),
        ),
      ],
    );
  }
}

/// Shows the encrypted capture, decrypted in memory only.
class _CapturedPreview extends StatelessWidget {
  const _CapturedPreview({required this.image});

  final StoredImage image;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WmDocumentFrame(child: StoredImageView(image: image)),
        const SizedBox(height: WmSpacing.md),
        Semantics(
          liveRegion: true,
          child: Text(
            'Check every detail is sharp and easy to read.',
            textAlign: TextAlign.center,
            style: WmTypography.body.copyWith(color: c.textPrimary),
          ),
        ),
      ],
    );
  }
}

/// Decrypts a [StoredImage] into memory and shows it. PDFs show their name.
class StoredImageView extends StatefulWidget {
  const StoredImageView({super.key, required this.image});

  final StoredImage image;

  @override
  State<StoredImageView> createState() => _StoredImageViewState();
}

class _StoredImageViewState extends State<StoredImageView> {
  // Decrypt once per image, not on every rebuild.
  late Future<Uint8List> _bytes = _load();

  Future<Uint8List> _load() =>
      context.read<IdentityFlowCubit>().read(widget.image);

  @override
  void didUpdateWidget(StoredImageView old) {
    super.didUpdateWidget(old);
    if (old.image.path != widget.image.path) _bytes = _load();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final image = widget.image;
    if (image.isPdf) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WmIcon(WmIconGlyph.receipt, color: c.textPrimary, size: 32),
            const SizedBox(height: WmSpacing.sm),
            Text(
              image.fileName,
              style: WmTypography.caption.copyWith(color: c.textPrimary),
            ),
          ],
        ),
      );
    }
    return FutureBuilder(
      future: _bytes,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) return const SizedBox.shrink();
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          semanticLabel: 'Your photo',
          gaplessPlayback: true,
        );
      },
    );
  }
}
