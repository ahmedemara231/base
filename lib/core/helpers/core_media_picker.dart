part of 'helpers.dart';

abstract final class CoreMediaPicker {
  static Future<File?> getImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final File imageFile = File(image.path);
      return imageFile;
    }
    return null;
  }

  static Future<List<File>> getImages({int? limit}) async {
    if (limit == 1) {
      final File? image = await getImage();
      return image == null ? [] : [image];
    }
    final ImagePicker picker = ImagePicker();
    final List<XFile> result = await picker.pickMultiImage(limit: limit);
    if (result.isNotEmpty) {
      final List<File> files = result.map((e) => File(e.path)).toList();
      return files;
    } else {
      return [];
    }
  }

  static Future<File?> getVideoFromGallery() async {
    final XFile? video = await ImagePicker().pickVideo(
      source: ImageSource.gallery,
    );
    return video == null ? null : File(video.path);
  }

  static Future<File?> recordVideo({required Duration maxDuration}) async {
    final XFile? video = await ImagePicker().pickVideo(
      source: ImageSource.camera,
      maxDuration: maxDuration,
    );
    return video == null ? null : File(video.path);
  }

  static Future<File?> _cropImage({required String sourcePath}) async {
    final CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: sourcePath,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Cropper',
          toolbarColor: AppColors.primary,
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: AppColors.primary,
          aspectRatioPresets: [
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.square,
            CropAspectRatioPresetCustom(),
          ],
        ),
        IOSUiSettings(
          title: 'Cropper',
          aspectRatioPresets: [
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.square,
            CropAspectRatioPresetCustom(),
          ],
        ),
      ],
    );
    return croppedFile != null ? File(croppedFile.path) : null;
  }

  static Future<File?> getImageFromCameraOrDevice() async {
    final ImagePicker picker = ImagePicker();
    File? image;
    await showDefaultBottomSheet(
      context: Go.navigatorKey.currentContext!,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(LocaleKeys.photoLibrary),
                onTap: () async {
                  // System pickers grant access only to the selected image.
                  // Do not gate selection on storage or photo permissions.
                  final currentImage = await picker.pickImage(
                    source: ImageSource.gallery,
                  );
                  if (currentImage != null) {
                    final croppedImage = await _cropImage(
                      sourcePath: currentImage.path,
                    );
                    if (croppedImage != null) {
                      image = File(croppedImage.path);
                    }
                  }
                  Go.back();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: Text(LocaleKeys.camera),
                onTap: () async {
                  Helpers.checkPermission(
                    Permission.camera,
                    onGranted: (permission) async {
                      final currentImage = await picker.pickImage(
                        source: ImageSource.camera,
                      );
                      if (currentImage != null) {
                        final croppedImage = await _cropImage(
                          sourcePath: currentImage.path,
                        );
                        if (croppedImage != null) {
                          image = File(croppedImage.path);
                          // await NsfwDetectorHelper.isSafe(croppedImage);
                          // if(isSafe){
                          //   image = File(croppedImage.path);
                          // }else{
                          //   MessageUtils.showSnackBar(
                          //       LocaleKeys.thisImageHasSensitiveContentPleaseRechooseAnotherImage);
                          // }
                        }
                      }
                      Go.back();
                    },
                    onDenied: (permission) {
                      Messages.showToast(
                        msg: LocaleKeys.unableToAccessCameraPleaseOpenIt,
                        status: BaseStatus.error,
                      );
                    },
                    onDeniedForever: (permission) {
                      Messages.showToast(
                        msg: LocaleKeys.unableToAccessCameraPleaseOpenIt,
                        status: BaseStatus.error,
                      );
                      openAppSettings();
                    },
                  );
                },
              ),
            ],
          ).paddingAll(AppPadding.pH10),
        );
      },
    );
    return image;
  }
}
