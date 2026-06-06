import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/build_config.dart';
import '../../../core/network/base_repository.dart';

part 'create_repository.g.dart';

class CreateRepository extends BaseRepository {
  CreateRepository(super.ref);

  static const targetWidth = 1080;
  static const targetHeight = 1350;

  Future<void> createStitch({
    required String caption,
    required String visibility,
    required bool isDailyDrop,
    required List<String> imagePaths,
    required List<String> patchNames,
  }) {
    return guard<void>(
      request: () async {
        final mediaIds = <int>[];
        for (final imagePath in imagePaths) {
          final mediaId = await _uploadImage(imagePath);
          mediaIds.add(mediaId);
        }
        final patchIds = <int>[];
        for (final patchName in patchNames) {
          final patchId = await _ensurePatch(patchName);
          if (patchId != null) {
            patchIds.add(patchId);
          }
        }
        await dio.post(
          ApiPaths.stitches,
          data: {
            'caption': caption,
            'visibility': visibility,
            'status': 'published',
            'is_daily_drop': isDailyDrop,
            if (mediaIds.isNotEmpty) 'primary_media': mediaIds.first,
            if (mediaIds.isNotEmpty) 'media_ids': mediaIds,
            if (patchIds.isNotEmpty) 'patch_ids': patchIds,
          },
        );
      },
      fallback: () {},
    );
  }

  Future<int?> _ensurePatch(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final response = await dio.post(
      ApiPaths.patchesEnsure,
      data: {'name': trimmed, 'patch_type': 'custom'},
    );
    final patch = asMap(response.data);
    return patch['id'] as int?;
  }

  Future<int> _uploadImage(String imagePath) async {
    final file = File(imagePath);
    final fileName = file.uri.pathSegments.isEmpty
        ? 'upload.jpg'
        : file.uri.pathSegments.last;
    final contentType = _contentTypeFor(fileName);
    final bytes = await file.readAsBytes();

    final intentResponse = await dio.post(
      ApiPaths.mediaUploadIntent,
      data: {
        'file_name': fileName,
        'content_type': contentType,
        'metadata': {'source': 'flutter-compose'},
      },
    );
    final intent = asMap(intentResponse.data);
    final uploadUrl = intent['upload_url'] as String? ?? '';
    final uploadClient = Dio();

    await uploadClient.put(
      uploadUrl,
      data: bytes,
      options: Options(
        headers: {Headers.contentTypeHeader: contentType},
        responseType: ResponseType.plain,
      ),
    );

    final completeResponse = await dio.post(
      ApiPaths.mediaCompleteUpload,
      data: {
        'upload_intent_id': intent['id'],
        'width': targetWidth,
        'height': targetHeight,
      },
    );
    final media = asMap(completeResponse.data);
    final mediaId = media['id'];
    if (mediaId is int) {
      return mediaId;
    }
    throw const FormatException('Media upload did not return an id.');
  }

  String _contentTypeFor(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) {
      return 'image/png';
    }
    if (lower.endsWith('.webp')) {
      return 'image/webp';
    }
    if (lower.endsWith('.heic') || lower.endsWith('.heif')) {
      return 'image/heic';
    }
    return 'image/jpeg';
  }
}

@riverpod
CreateRepository createRepository(Ref ref) => CreateRepository(ref);
