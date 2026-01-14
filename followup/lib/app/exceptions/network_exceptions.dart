/*
 * File name: network_exceptions.dart
 * Last modified: 2022.10.16 at 12:23:17
 * Author: SmarterVision - https://codecanyon.net/user/smartervision
 * Copyright (c) 2022
 */

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get/get.dart' as _get;

abstract class NetworkExceptions {
  static String handleResponse(Response response) {
    int statusCode = response.statusCode ?? 0;
    switch (statusCode) {
      case 400:
      case 401:
      case 403:
        // _get.Get.offAllNamed(Routes.signIn);
        return "Unauthorized Request";
      case 404:
        return "Not found";
      case 409:
        return "Error due to a conflict";
      case 408:
        return "Connection request timeout";
      case 500:
        return "Internal Server Error";
      case 503:
        return "Service unavailable";
      default:
        return "Received invalid status code";
    }
  }

  static String getDioException(error) {
    if (error is Exception) {
      try {
        var errorMessage = "";
        if (error is DioError) {
          switch (error.type) {
            case DioErrorType.cancel:
              errorMessage = "Request Cancelled";
              break;
            case DioErrorType.sendTimeout:
              errorMessage = "Connection request timeout";
              break;
            // case DioErrorType.unknown:
            //   errorMessage = "No internet connection";
            //   break;
            case DioErrorType.receiveTimeout:
              errorMessage = "Send timeout in connection with API server";
              break;
            // case DioErrorType.badResponse:
            //   errorMessage = NetworkExceptions.handleResponse(error.response!);
            //   break;
            // case DioErrorType.sendTimeout:
            //   errorMessage = "Send timeout in connection with API server";
            //   break;
            // case DioExceptionType.connectionTimeout:
            //   errorMessage = "Send timeout in connection with API server";
            //   break;
            // case DioExceptionType.badCertificate:
            //   errorMessage = "bad certification error !!";
            //   break;
            // case DioExceptionType.connectionError:
            //   errorMessage = "Send timeout in connection with API server";
            //   break;
            case DioErrorType.connectionTimeout:
              //TODO: add text
              errorMessage = "";
              break;
            case DioErrorType.badResponse:
              //TODO: add text
              errorMessage = "";
              break;
            default:
              //TODO: add text
              errorMessage = "";
              break;
          }
        } else if (error is SocketException) {
          errorMessage = "No internet connection";
        } else {
          errorMessage = "Unexpected error occurred";
        }
        return errorMessage;
      } on FormatException {
        return "Unexpected error occurred";
      } catch (_) {
        return "Unexpected error occurred";
      }
    } else {
      if (error.toString().contains("is not a subtype of")) {
        return "Unable to process the data";
      } else {
        return "Unexpected error occurred";
      }
    }
  }
}
