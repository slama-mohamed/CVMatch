
import 'package:cvmatch_app/core/network/dio_client.dart';
import 'package:cvmatch_app/features/cvs/data/datasource/cv_remote_data_source.dart';
import 'package:cvmatch_app/features/cvs/data/models/cv_model.dart';
import 'package:file_picker/file_picker.dart';

class CvActions {
  static final CvRemoteDataSource _dataSource =
      CvRemoteDataSource(DioClient.dio);

  // Get all CVs
  static Future<List<CvModel>> getMyCvs() async {
    return await _dataSource.getMyCvs();
  }

  // Upload a new CV
  static Future<CvModel> uploadCv(PlatformFile file) async {
    return await _dataSource.uploadCv(file);
  }
}
