import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../model/stitch_draft.dart';
import '../repo/create_repository.dart';

part 'create_provider.g.dart';

@riverpod
class ComposeController extends _$ComposeController {
  @override
  StitchDraft build() => const StitchDraft();

  void setCaption(String value) {
    state = state.copyWith(caption: value, clearMessages: true);
  }

  void setVisibility(String value) {
    state = state.copyWith(visibility: value, clearMessages: true);
  }

  void setDailyDrop(bool value) {
    state = state.copyWith(isDailyDrop: value, clearMessages: true);
  }

  void addImages(List<String> imagePaths) {
    final next = [...state.selectedImagePaths];
    for (final path in imagePaths) {
      if (!next.contains(path)) {
        next.add(path);
      }
    }
    state = state.copyWith(
      selectedImagePaths: next.take(4).toList(),
      clearMessages: true,
    );
  }

  void removeImage(String imagePath) {
    final next = [...state.selectedImagePaths]..remove(imagePath);
    state = state.copyWith(selectedImagePaths: next, clearMessages: true);
  }

  void togglePatch(String patch) {
    final next = [...state.selectedPatches];
    if (next.contains(patch)) {
      next.remove(patch);
    } else {
      next.add(patch);
    }
    state = state.copyWith(selectedPatches: next, clearMessages: true);
  }

  Future<void> submit() async {
    state = state.copyWith(isSubmitting: true, clearMessages: true);
    try {
      await ref
          .read(createRepositoryProvider)
          .createStitch(
            caption: state.caption,
            visibility: state.visibility,
            isDailyDrop: state.isDailyDrop,
            imagePaths: state.selectedImagePaths,
            patchNames: state.selectedPatches,
          );
      state = const StitchDraft(successMessage: 'Drop sent to the thread.');
    } catch (error) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: error.toString(),
      );
    }
  }
}
