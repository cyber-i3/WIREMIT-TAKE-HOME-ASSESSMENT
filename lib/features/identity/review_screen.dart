import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/routes.dart';
import '../../core/security/secure_image_store.dart';
import '../../domain/models.dart';
import 'document_screen.dart' show StoredImageView;
import 'identity_flow_cubit.dart';

/// Screen 6.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final cubit = context.read<IdentityFlowCubit>();

    return BlocConsumer<IdentityFlowCubit, IdentityFlowState>(
      listenWhen: (before, after) => !before.submitted && after.submitted,
      listener: (context, _) {
        HapticFeedback.mediumImpact();
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.identitySubmitted,
          (route) => route.isFirst,
        );
      },
      builder: (context, state) {
        final document = state.document;
        final selfie = state.selfie;
        return PopScope(
          canPop: !state.submitting,
          child: Scaffold(
            appBar: AppBar(title: const Text('Check your photos')),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(WmSpacing.screen),
                      children: [
                        const WmStepIndicator(
                          current: 3,
                          total: 3,
                          label: 'Review',
                        ),
                        const SizedBox(height: WmSpacing.lg),
                        if (document != null)
                          _PhotoRow(
                            image: document,
                            title:
                                '${_documentName(state.documentType)} photo page',
                            subtitle: 'Clear and readable',
                            round: false,
                            onRetake: state.submitting
                                ? null
                                : () {
                                    cubit.retakeDocument();
                                    Navigator.of(context).popUntil(
                                      ModalRoute.withName(
                                        AppRoutes.identityDocument,
                                      ),
                                    );
                                  },
                          ),
                        const SizedBox(height: WmSpacing.sm),
                        if (selfie != null)
                          _PhotoRow(
                            image: selfie,
                            title: 'Selfie check',
                            subtitle: 'Liveness passed',
                            round: true,
                            onRetake: state.submitting
                                ? null
                                : () {
                                    cubit.retakeSelfie();
                                    Navigator.of(context).pushReplacementNamed(
                                      AppRoutes.identityLiveness,
                                    );
                                  },
                          ),
                        const SizedBox(height: WmSpacing.lg),
                        MergeSemantics(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Checkbox(
                                value: state.consent,
                                onChanged: state.submitting
                                    ? null
                                    : (v) => cubit.setConsent(v ?? false),
                              ),
                              Expanded(
                                child: GestureDetector(
                                  onTap: state.submitting
                                      ? null
                                      : () => cubit.setConsent(!state.consent),
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      top: WmSpacing.md,
                                    ),
                                    child: Text(
                                      'I confirm these photos are of me and '
                                      'agree to Wiremit checking them to '
                                      'verify my identity.',
                                      style: WmTypography.caption.copyWith(
                                        color: c.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: WmSpacing.sm),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: WmSpacing.md,
                              ),
                              child: WmIcon(
                                WmIconGlyph.lock,
                                color: c.textSecondary,
                                size: 18,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'Your photos are encrypted on this phone and '
                                'deleted once submitted.',
                                style: WmTypography.caption.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      WmSpacing.screen,
                      0,
                      WmSpacing.screen,
                      WmSpacing.lg,
                    ),
                    child: WmButton(
                      label: 'Submit',
                      isLoading: state.submitting,
                      onPressed: state.canSubmit ? cubit.submit : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static String _documentName(DocumentType type) => switch (type) {
    DocumentType.passport => 'Passport',
    DocumentType.nationalId => 'National ID',
    DocumentType.licence => 'Licence',
  };
}

class _PhotoRow extends StatelessWidget {
  const _PhotoRow({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.round,
    required this.onRetake,
  });

  final StoredImage image;
  final String title;
  final String subtitle;
  final bool round;
  final VoidCallback? onRetake;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final thumb = SizedBox(
      width: round ? 48 : 64,
      height: 48,
      child: StoredImageView(image: image),
    );
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(WmRadius.card),
      ),
      child: WmListRow(
        horizontalPadding: WmSpacing.lg,
        leading: round
            ? ClipOval(child: thumb)
            : ClipRRect(
                borderRadius: BorderRadius.circular(WmRadius.input),
                child: thumb,
              ),
        title: title,
        subtitle: subtitle,
        trailing: WmButton(
          label: 'Retake',
          variant: WmButtonVariant.text,
          expand: false,
          onPressed: onRetake,
        ),
      ),
    );
  }
}

/// "Submitted" (end of flow B).
class SubmittedScreen extends StatefulWidget {
  const SubmittedScreen({super.key});

  @override
  State<SubmittedScreen> createState() => _SubmittedScreenState();
}

class _SubmittedScreenState extends State<SubmittedScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SemanticsService.sendAnnouncement(
        View.of(context),
        'Photos submitted',
        TextDirection.ltr,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(WmSpacing.screen),
                children: [
                  const SizedBox(height: WmSpacing.xxl * 2),
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.successSurface,
                        shape: BoxShape.circle,
                      ),
                      child: WmIcon(
                        WmIconGlyph.check,
                        color: c.success,
                        size: 36,
                      ),
                    ),
                  ),
                  const SizedBox(height: WmSpacing.xl),
                  Semantics(
                    header: true,
                    child: Text(
                      'Thanks, we’ve got your photos',
                      textAlign: TextAlign.center,
                      style: WmTypography.title.copyWith(color: c.textPrimary),
                    ),
                  ),
                  const SizedBox(height: WmSpacing.sm),
                  Text(
                    'We’re checking them now. This usually takes less than a '
                    'day and we’ll let you know when your card is unlocked. '
                    'Your photos have been deleted from this phone.',
                    textAlign: TextAlign.center,
                    style: WmTypography.body.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WmSpacing.screen,
                0,
                WmSpacing.screen,
                WmSpacing.lg,
              ),
              child: WmButton(
                label: 'Back to home',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
