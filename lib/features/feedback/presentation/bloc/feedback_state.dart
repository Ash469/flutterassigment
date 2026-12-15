import 'package:equatable/equatable.dart';
import '../../domain/entities/feedback_draft.dart';

enum FeedbackSubmissionStatus {
  idle,
  submitting,
  success,
  failure,
}

class FeedbackState extends Equatable {
  const FeedbackState({
    this.draft = const FeedbackDraft(),
    this.status = FeedbackSubmissionStatus.idle,
    this.errorMessage,
    this.lastSubmittedFeedbackId,
  });

  final FeedbackDraft draft;
  final FeedbackSubmissionStatus status;
  final String? errorMessage;
  final String? lastSubmittedFeedbackId;

  FeedbackState copyWith({
    FeedbackDraft? draft,
    FeedbackSubmissionStatus? status,
    String? errorMessage,
    bool clearError = false,
    String? lastSubmittedFeedbackId,
  }) {
    return FeedbackState(
      draft: draft ?? this.draft,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastSubmittedFeedbackId:
          lastSubmittedFeedbackId ?? this.lastSubmittedFeedbackId,
    );
  }

  @override
  List<Object?> get props => [
        draft,
        status,
        errorMessage,
        lastSubmittedFeedbackId,
      ];
}
