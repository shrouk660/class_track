import 'package:class_track/model/join_code_model.dart';

sealed class JoinClassState {}

class JoinClassEditing extends JoinClassState {
  final String code;
  final bool isLookingUp;
  final bool isJoining;
  final JoinCodeModel? preview;
  final String? errorMessage;

   JoinClassEditing({
    this.code = '',
    this.isLookingUp = false,
    this.isJoining = false,
    this.preview,
    this.errorMessage,
  });

  bool get canLookUp => code.length == 6 && !isLookingUp && !isJoining;

  bool get canJoin => preview != null && !isLookingUp && !isJoining;

  JoinClassEditing copyWith({
    String? code,
    bool? isLookingUp,
    bool? isJoining,
    JoinCodeModel? preview,
    bool? clearPreview,
    String? errorMessage,
    bool clearError = false,
  }) {
    return JoinClassEditing(
      code: code ?? this.code,
      isLookingUp: isLookingUp ?? this.isLookingUp,
      isJoining: isJoining ?? this.isJoining,
      preview: (clearPreview ?? false) ? null : (preview ?? this.preview),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class JoinClassJoined extends JoinClassState {
  final JoinCodeModel preview;

  JoinClassJoined(this.preview);
}