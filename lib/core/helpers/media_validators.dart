part of 'validators.dart';

abstract final class MediaValidators {
  static String get accountDocumentUploadHint => Validators._message(
    LocaleKeys.accountDocumentUploadHint,
    {'max': Validators.accountImageMaxMegabytes},
  );

  static String? validateFilePresence(
    File? file, {
    bool isRequired = false,
    String? message,
  }) => file == null && isRequired
      ? message ?? LocaleKeys.validationFileRequired
      : null;

  /// Check size, actual format, and decodability, rather than the filename.
  /// The contract supplies no image dimension limit.
  static Future<String?> validateAccountImage(
    File? file, {
    bool allowGif = false,
    bool identityDocument = false,
    bool isRequired = false,
  }) async {
    final String? requiredError = validateFilePresence(
      file,
      isRequired: isRequired,
      message: LocaleKeys.validationImageRequired,
    );
    if (requiredError != null || file == null) return requiredError;
    try {
      final int size = await file.length();
      if (size > Validators.accountImageMaxBytes) {
        return Validators._message(LocaleKeys.accountImageTooLarge, {
          'max': Validators.accountImageMaxMegabytes,
        });
      }
      if (size == 0) return LocaleKeys.accountImageInvalid;
      final Uint8List bytes = await file.readAsBytes();
      if (bytes.length > Validators.accountImageMaxBytes) {
        return Validators._message(LocaleKeys.accountImageTooLarge, {
          'max': Validators.accountImageMaxMegabytes,
        });
      }
      final String? format = _imageFormat(bytes);
      if (format == null ||
          (format == 'gif' && !allowGif && !identityDocument)) {
        return allowGif
            ? LocaleKeys.accountAvatarFormatValidation
            : LocaleKeys.accountDocumentFormatValidation;
      }
      // Native preview codecs differ by OS. The identity API authoritatively
      // decodes and normalizes these formats before storing private evidence.
      if (identityDocument &&
          {'heif', 'avif', 'tiff', 'bmp'}.contains(format)) {
        return null;
      }
      if (!identityDocument &&
          {'heif', 'avif', 'tiff', 'bmp'}.contains(format)) {
        return LocaleKeys.accountAvatarFormatValidation;
      }
      final ui.Codec codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 1,
        targetHeight: 1,
      );
      try {
        final ui.FrameInfo frame = await codec.getNextFrame();
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
      return null;
    } catch (_) {
      return LocaleKeys.accountImageInvalid;
    }
  }

  static Future<String?> validateKycDocuments({
    required String nationalId,
    File? frontIdImage,
    File? backIdImage,
    File? selfieImage,
  }) async {
    final String? idError = IdentityValidators.validateEgyptianNationalId(
      nationalId,
    );
    if (idError != null) return idError;
    for (final ({String title, File? file}) document in [
      (title: LocaleKeys.idFrontLabel, file: frontIdImage),
      (title: LocaleKeys.idBackLabel, file: backIdImage),
      (title: LocaleKeys.selfiePhoto, file: selfieImage),
    ]) {
      final String? error = await validateAccountImage(
        document.file,
        identityDocument: true,
      );
      if (error != null) return '${document.title}: $error';
    }
    return null;
  }

  static String? _imageFormat(Uint8List bytes) {
    bool startsWith(List<int> signature) =>
        bytes.length >= signature.length &&
        List.generate(
          signature.length,
          (index) => index,
        ).every((index) => bytes[index] == signature[index]);
    if (startsWith([0x42, 0x4d]) && bytes.length >= 26) return 'bmp';
    if (startsWith([0x49, 0x49, 42, 0]) || startsWith([0x4d, 0x4d, 0, 42])) {
      return 'tiff';
    }
    if (bytes.length >= 16 &&
        String.fromCharCodes(bytes.sublist(4, 8)) == 'ftyp') {
      final end = ByteData.sublistView(bytes).getUint32(0);
      if (end >= 16 && end <= bytes.length && end <= 256) {
        final brands = [
          String.fromCharCodes(bytes.sublist(8, 12)),
          for (var offset = 16; offset + 4 <= end; offset += 4)
            String.fromCharCodes(bytes.sublist(offset, offset + 4)),
        ];
        if (brands.any({'avif', 'avis'}.contains)) return 'avif';
        if (brands.any(
          {'heic', 'heix', 'hevc', 'hevx', 'mif1', 'msf1'}.contains,
        )) {
          return 'heif';
        }
      }
    }
    if (startsWith([0xff, 0xd8, 0xff])) return 'jpeg';
    if (startsWith([137, 80, 78, 71, 13, 10, 26, 10])) return 'png';
    if (startsWith([71, 73, 70, 56, 55, 97]) ||
        startsWith([71, 73, 70, 56, 57, 97])) {
      return 'gif';
    }
    if (startsWith([82, 73, 70, 70]) &&
        bytes.length >= 12 &&
        bytes[8] == 87 &&
        bytes[9] == 69 &&
        bytes[10] == 66 &&
        bytes[11] == 80) {
      return 'webp';
    }
    return null;
  }

  static String? validatePropertyVideoDuration(Duration value) =>
      value < Validators.propertyVideoMinDuration ||
          value > Validators.propertyVideoMaxDuration
      ? Validators._message(LocaleKeys.ownerPropertyVideoDurationInvalid, {
          'min': Validators.propertyVideoMinDuration.inSeconds,
          'max': Validators.propertyVideoMaxDuration.inSeconds,
        })
      : null;

  static bool isValidPropertyPhotos({required int count}) =>
      count >= Validators.propertyMinPhotoCount &&
      count <= Validators.propertyMaxPhotoCount;

  static bool canAddPropertyPhoto(int count) =>
      count < Validators.propertyMaxPhotoCount;

  static bool hasEnoughPropertyPhotos(int count) =>
      count >= Validators.propertyMinPhotoCount;
}
