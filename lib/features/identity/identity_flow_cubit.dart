import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/security/secure_image_store.dart';
import '../../core/validation/validators.dart';
import '../../domain/models.dart';
import '../../domain/repositories.dart';

@immutable
class IdentityFlowState {
  const IdentityFlowState({
    this.documentType = DocumentType.passport,
    this.document,
    this.selfie,
    this.consent = false,
    this.submitting = false,
    this.submitted = false,
  });

  final DocumentType documentType;
  final StoredImage? document;
  final StoredImage? selfie;
  final bool consent;
  final bool submitting;
  final bool submitted;

  bool get canSubmit =>
      document != null && selfie != null && consent && !submitting;

  IdentityFlowState copyWith({
    DocumentType? documentType,
    StoredImage? Function()? document,
    StoredImage? Function()? selfie,
    bool? consent,
    bool? submitting,
    bool? submitted,
  }) => IdentityFlowState(
    documentType: documentType ?? this.documentType,
    document: document != null ? document() : this.document,
    selfie: selfie != null ? selfie() : this.selfie,
    consent: consent ?? this.consent,
    submitting: submitting ?? this.submitting,
    submitted: submitted ?? this.submitted,
  );
}

/// Flow B: document, liveness, review and submit.
class IdentityFlowCubit extends Cubit<IdentityFlowState> {
  IdentityFlowCubit({
    required this.store,
    required this.repository,
    required this.onSubmitted,
  }) : super(const IdentityFlowState());

  final SecureImageStore store;
  final IdentityRepository repository;

  /// Marks identity as "in review" on the dashboard.
  final Future<void> Function() onSubmitted;

  /// Starts clean, removing anything left from an earlier attempt.
  Future<void> start() async {
    await store.deleteAll();
    emit(const IdentityFlowState());
  }

  void selectDocumentType(DocumentType type) =>
      emit(state.copyWith(documentType: type));

  /// A photo from the camera. The caller deletes the camera's own file.
  Future<void> addDocumentPhoto(Uint8List bytes) async {
    await _replaceDocument(await store.save(bytes, fileName: 'document.jpg'));
  }

  /// An uploaded file. Checks type and size before reading it, and returns
  /// an error message if it isn't accepted.
  Future<String?> addDocumentFile({
    required String fileName,
    required int sizeBytes,
    required Future<Uint8List> Function() readBytes,
  }) async {
    final error = validateDocumentFile(
      fileName: fileName,
      sizeBytes: sizeBytes,
    );
    if (error != null) return error;
    final isPdf = fileName.toLowerCase().endsWith('.pdf');
    await _replaceDocument(
      await store.save(await readBytes(), fileName: fileName, isPdf: isPdf),
    );
    return null;
  }

  Future<void> _replaceDocument(StoredImage image) async {
    final old = state.document;
    emit(state.copyWith(document: () => image));
    if (old != null) await store.delete(old);
  }

  Future<void> retakeDocument() async {
    final old = state.document;
    emit(state.copyWith(document: () => null, consent: false));
    if (old != null) await store.delete(old);
  }

  Future<void> addSelfie(Uint8List bytes) async {
    final old = state.selfie;
    final image = await store.save(bytes, fileName: 'selfie.jpg');
    emit(state.copyWith(selfie: () => image));
    if (old != null) await store.delete(old);
  }

  Future<void> retakeSelfie() async {
    final old = state.selfie;
    emit(state.copyWith(selfie: () => null, consent: false));
    if (old != null) await store.delete(old);
  }

  void setConsent(bool value) => emit(state.copyWith(consent: value));

  Future<Uint8List> read(StoredImage image) => store.read(image);

  Future<void> submit() async {
    final document = state.document;
    final selfie = state.selfie;
    if (!state.canSubmit || document == null || selfie == null) return;
    emit(state.copyWith(submitting: true));
    await repository.submit(
      documentType: state.documentType,
      document: await store.read(document),
      selfie: await store.read(selfie),
    );
    // Sent, so nothing needs to stay on the phone.
    await store.deleteAll();
    await onSubmitted();
    emit(const IdentityFlowState(submitted: true));
  }

  /// Customer closed the flow before submitting.
  Future<void> abandon() async {
    await store.deleteAll();
    emit(const IdentityFlowState());
  }
}
