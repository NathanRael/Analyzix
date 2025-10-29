import 'package:cloudinary_api/src/request/model/uploader_params.dart';
import 'package:cloudinary_api/uploader/cloudinary_uploader.dart';
import 'package:cloudinary_flutter/cloudinary_object.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:cloudinary_url_gen/cloudinary.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class FileService {
  static final FileService _instance = FileService._internal();

  final Cloudinary cloudinaryClient;
  final CloudinaryPublic cloudinaryPublic;
  final Cloudinary cloudinary;

  FileService._internal()
    : cloudinaryClient = CloudinaryObject.fromCloudName(cloudName: "dcusfdw0j"),
      cloudinaryPublic = CloudinaryPublic("dcusfdw0j", 'hire-iq'),
      cloudinary = Cloudinary.fromStringUrl(
        dotenv.env['CLOUDINARY_URL'] as String,
      ) {
    debugPrint(
      "FileService Singleton instance created and both Cloudinary clients initialized.",
    );
  }

  factory FileService() {
    return _instance;
  }

  Future<String?> uploadImage(String imagePath) async {
    try {
      final response = await cloudinaryPublic.uploadFile(
        CloudinaryFile.fromFile(
          imagePath,
          resourceType: CloudinaryResourceType.Image,
          folder: "hire-iq",
        ),
      );
      debugPrint(response.secureUrl);
      return response.publicId;

    } on CloudinaryException catch (e) {
      debugPrint("Image upload error ${e.message}");
    } catch (e) {
      debugPrint('Error while uploading $e');
    }

    return null;
  }

  void removeImage(String publicId) async {
    try {
      await cloudinary.uploader().destroy(DestroyParams(publicId: publicId));
    } on CloudinaryException catch (e) {
      debugPrint("Image remove error ${e.message}");
    }
  }
}
