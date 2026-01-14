import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:tawdaw/Constants/constants.dart';


class UploadImageApiProvider {
  final client = Client();

  UploadImageApiProvider();

   Future uploadImage (File imageFile, ValueChanged<String> x) async {
     Map<String, String> header = {
       'Content-Type': 'multipart/form-data',
     };

     var uri = Uri.parse("https://${Constants.baseUrlFinal}/api/files");
     var request = http.MultipartRequest("POST", uri);
     final mediaType =  lookupMimeType(imageFile.path);
     MultipartFile multipartFile = await http.MultipartFile.fromPath(
         'file',
         imageFile.path,
         contentType: MediaType('image', mediaType.toString().substring(6,mediaType.toString().length)),
     );

     request.files.add(multipartFile);
     request.headers.addAll(header);
     try {
       var response = await request.send();
       String? filePath;
       if (response.statusCode == 200) {
         response.stream.transform(utf8.decoder).listen((value) {
           Map<String, dynamic> map = json.decode(value);
           filePath = map["files"][0]["filename"];
           filePath != null ? x(filePath!) : x("");
         });
         return filePath;
       } else {
         response.stream.handleError((error, stack, sink) {
           throw Exception('Failed to fetch suggestion');
         });
       }
     } catch (e) {
       throw Exception('Failed to fetch suggestion');
     }
  }

  Future<String> uploadImageOffline (File imageFile) async {
    Map<String, String> header = {
      'Content-Type': 'multipart/form-data',
    };

    var uri = Uri.parse("https://${Constants.baseUrlFinal}/api/files");
    var request = http.MultipartRequest("POST", uri);
    final mediaType =  lookupMimeType(imageFile.path);
    MultipartFile multipartFile = await http.MultipartFile.fromPath(
      'file',
      imageFile.path,
      contentType: MediaType('image', mediaType.toString().substring(6,mediaType.toString().length)),
    );

    request.files.add(multipartFile);
    request.headers.addAll(header);
    try {
      var response = await request.send();
      String filePath = "";
      if (response.statusCode == 200) {
        response.stream.transform(utf8.decoder).listen((value) {
          Map<String, dynamic> map = json.decode(value);
          filePath = map["files"][0]["filename"] ?? "";
        });
        return filePath;
      } else {
        return "";
      }
    } catch (e) {
      return "";
    }
  }

}