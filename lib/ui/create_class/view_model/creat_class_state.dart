import 'package:class_track/model/class_model.dart';

sealed class CreateClassState {}

class CreateClassEditing extends CreateClassState {
  final String joinCode;
  final bool isSubmitting;
  final String? errorMessage;

   CreateClassEditing({
    required this.joinCode,
    this.isSubmitting = false,
    this.errorMessage,
  });

  CreateClassEditing copyWith({
    String? joinCode,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CreateClassEditing(
      joinCode: joinCode ?? this.joinCode,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class CreateClassCreated extends CreateClassState {
  final ClassModel classModel;

   CreateClassCreated(this.classModel);
}