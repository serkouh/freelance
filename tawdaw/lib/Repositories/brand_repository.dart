import 'package:get/get.dart';

import '../Provider/Brand_provider.dart';
import '../models/marks.dart';



class  BrandRepository {
  late  BrandApiProvider _brandApiProvider;

   BrandRepository() {
    _brandApiProvider = Get.put( BrandApiProvider());
  }
  
  // Future<List<dynamic>> getConfirmedBrandsById( int page) {
  //   return _brandApiProvider.getConfirmedBrandsById(page);
  // }
Future<List<Brands>?> getConfirmedBrands() {
    return _brandApiProvider.getConfirmedBrands();
  }
  

 

 
}
