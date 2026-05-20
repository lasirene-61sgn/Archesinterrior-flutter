import 'package:Archies_user/data/datasource/remote/dio/dio_client.dart';
import 'package:Archies_user/data/datasource/remote/exception/api_error_handler.dart';
import 'package:Archies_user/common/models/api_response_model.dart';
import 'package:Archies_user/utill/app_constants.dart';

class NewsLetterRepo {
  final DioClient? dioClient;

  NewsLetterRepo({required this.dioClient});

  Future<ApiResponseModel> addToNewsLetter(String  email) async {
    try {
      final response = await dioClient!.post(AppConstants.emailSubscribeUri, data : {'email':email});
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

}