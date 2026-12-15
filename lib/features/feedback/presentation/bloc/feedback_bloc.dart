import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/feedback_draft.dart';
import '../../domain/entities/feedback_media.dart';
import '../../domain/usecases/submit_feedback.dart';
import 'feedback_event.dart';
import 'feedback_state.dart';

class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  FeedbackBloc({required SubmitFeedbackUseCase submitFeedbackUseCase})
      : _submitFeedbackUseCase = submitFeedbackUseCase,
        super(const FeedbackState()) {
    on<DraftUserDetailsChanged>(_onUserDetailsChanged);
    on<DescriptionChanged>(_onDescriptionChanged);
    on<MediaAdded>(_onMediaAdded);
    on<MediaRemoved>(_onMediaRemoved);
    on<SubmitFeedbackRequested>(_onSubmitRequested);
    on<FeedbackDraftReset>(_onDraftReset);
  }

  static const int maxAttachments = 10;
  static const int maxVideoBytes = 25 * 1024 * 1024;
  static const int maxTotalBytes = 100 * 1024 * 1024;

  final SubmitFeedbackUseCase _submitFeedbackUseCase;

  void _onUserDetailsChanged(
    DraftUserDetailsChanged event,
    Emitter<FeedbackState> emit,
  ) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          submitterName: event.name,
          submitterEmail: event.email,
          submitterContact: event.contact,
        ),
        status: FeedbackSubmissionStatus.idle,
        clearError: true,
      ),
    );
  }

  void _onDescriptionChanged(
    DescriptionChanged event,
    Emitter<FeedbackState> emit,
  ) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(description: event.description),
        status: FeedbackSubmissionStatus.idle,
        clearError: true,
      ),
    );
  }

  void _onMediaAdded(
    MediaAdded event,
    Emitter<FeedbackState> emit,
  ) {
    final current = List<DraftMediaItem>.from(state.draft.media);
    var runningTotal = state.draft.totalMediaBytes;
    String? warning;

    for (final item in event.items) {
      if (current.length >= maxAttachments) {
        warning = 'Maximum $maxAttachments attachments allowed per report.';
        break;
      }
      if (item.mediaType == FeedbackMediaType.video &&
          item.fileSizeBytes > maxVideoBytes) {
        warning = '"${item.originalName}" exceeds the 25 MB per-video limit.';
        continue;
      }
      if (runningTotal + item.fileSizeBytes > maxTotalBytes) {
        warning = 'Total media size cannot exceed 100 MB per report.';
        break;
      }
      current.add(item);
      runningTotal += item.fileSizeBytes;
    }

    emit(
      state.copyWith(
        draft: state.draft.copyWith(media: List.unmodifiable(current)),
        status: FeedbackSubmissionStatus.idle,
        errorMessage: warning,
        clearError: warning == null,
      ),
    );
  }

  void _onMediaRemoved(
    MediaRemoved event,
    Emitter<FeedbackState> emit,
  ) {
    final updated =
        state.draft.media.where((item) => item.id != event.mediaId).toList();
    emit(
      state.copyWith(
        draft: state.draft.copyWith(media: List.unmodifiable(updated)),
        status: FeedbackSubmissionStatus.idle,
        clearError: true,
      ),
    );
  }

  Future<void> _onSubmitRequested(
    SubmitFeedbackRequested event,
    Emitter<FeedbackState> emit,
  ) async {
    if (state.status == FeedbackSubmissionStatus.submitting) return;

    final nameError = Validators.validateName(state.draft.submitterName);
    final emailError = Validators.validateEmail(state.draft.submitterEmail);
    final contactError =
        Validators.validateContact(state.draft.submitterContact);
    final descError = Validators.validateDescription(state.draft.description);

    final firstError = nameError ?? emailError ?? contactError ?? descError;
    if (firstError != null) {
      emit(
        state.copyWith(
          status: FeedbackSubmissionStatus.failure,
          errorMessage: firstError,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: FeedbackSubmissionStatus.submitting,
        clearError: true,
      ),
    );

    try {
      final feedbackId = await _submitFeedbackUseCase(
        owner: event.owner,
        draft: state.draft,
      );
      emit(
        state.copyWith(
          status: FeedbackSubmissionStatus.success,
          lastSubmittedFeedbackId: feedbackId,
          clearError: true,
        ),
      );
    } on AppException catch (e) {
      emit(
        state.copyWith(
          status: FeedbackSubmissionStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: FeedbackSubmissionStatus.failure,
          errorMessage: 'Failed to submit feedback. Please try again.',
        ),
      );
    }
  }

  void _onDraftReset(
    FeedbackDraftReset event,
    Emitter<FeedbackState> emit,
  ) {
    emit(const FeedbackState());
  }
}
