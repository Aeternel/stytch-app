class StitchDraft {
  const StitchDraft({
    this.caption = '',
    this.visibility = 'public',
    this.isDailyDrop = true,
    this.selectedImagePaths = const [],
    this.selectedPatches = const [],
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
  });

  final String caption;
  final String visibility;
  final bool isDailyDrop;
  final List<String> selectedImagePaths;
  final List<String> selectedPatches;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;

  StitchDraft copyWith({
    String? caption,
    String? visibility,
    bool? isDailyDrop,
    List<String>? selectedImagePaths,
    List<String>? selectedPatches,
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
    bool clearMessages = false,
  }) {
    return StitchDraft(
      caption: caption ?? this.caption,
      visibility: visibility ?? this.visibility,
      isDailyDrop: isDailyDrop ?? this.isDailyDrop,
      selectedImagePaths: selectedImagePaths ?? this.selectedImagePaths,
      selectedPatches: selectedPatches ?? this.selectedPatches,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearMessages ? null : errorMessage ?? this.errorMessage,
      successMessage: clearMessages
          ? null
          : successMessage ?? this.successMessage,
    );
  }
}
