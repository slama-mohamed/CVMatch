
import 'package:dio/dio.dart';
import 'package:dio/dio.dart' show MultipartFile;
import 'package:file_picker/file_picker.dart';

import '../models/cv_model.dart';

class CvRemoteDataSource {
  final Dio dio;

  CvRemoteDataSource(this.dio);

  // Get all CVs of the authenticated user
  Future<List<CvModel>> getMyCvs() async {
    final response = await dio.get('/api/cvs');

    final List<dynamic> data = response.data;

    return data
        .map((json) => CvModel.fromJson(json))
        .toList();
  }

  // Upload a new CV
  Future<CvModel> uploadCv(PlatformFile file) async {
    if (file.path == null) {
      throw Exception('Unable to access the selected file.');
    }

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path!,
        filename: file.name,
      ),
    });

    final response = await dio.post(
      '/api/cvs/upload',
      data: formData,
    );

    return CvModel.fromJson(response.data);
  }
}
