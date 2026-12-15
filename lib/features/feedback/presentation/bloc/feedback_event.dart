import 'package:equatable/equatable.dart';
import '../../../auth/domain/app_user.dart';
import '../../domain/entities/feedback_draft.dart';

sealed class FeedbackEvent extends Equatable {
  const FeedbackEvent();

  @override
  List<Object?> get props => [];
}

final class DraftUserDetailsChanged extends FeedbackEvent {
  const DraftUserDetailsChanged({
    required this.name,
    required this.email,
    required this.contact,
  });

  final String name;
  final String email;
  final String contact;

  @override
  List<Object?> get props => [name, email, contact];
}

final class DescriptionChanged extends FeedbackEvent {
  const DescriptionChanged(this.description);

  final String description;

  @override
  List<Object?> get props => [description];
}

final class MediaAdded extends FeedbackEvent {
  const MediaAdded(this.items);

  final List<DraftMediaItem> items;

  @override
  List<Object?> get props => [items];
}

final class MediaRemoved extends FeedbackEvent {
  const MediaRemoved(this.mediaId);

  final String mediaId;

  @override
  List<Object?> get props => [mediaId];
}

final class SubmitFeedbackRequested extends FeedbackEvent {
  const SubmitFeedbackRequested(this.owner);

  final AppUser owner;

  @override
  List<Object?> get props => [owner];
}

final class FeedbackDraftReset extends FeedbackEvent {
  const FeedbackDraftReset();
}
