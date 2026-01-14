import 'package:tawdaw/models/Categories.dart';

import '../Provider/Category_provider.dart';
import '../models/SubCategories.dart';


class  CategoryRepository {
    CategoryApiProvider? categoryApiProvider;

   CategoryRepository() {
    categoryApiProvider =  CategoryApiProvider();
  }
  
  // Future<Categories> getCategories( int page) {
  //   return categoryApiProvider!.getAllCategories(page);
  // }

  
// Future<List<Subcategories>> getSousCategories(int id, int page)async {
//     return categoryApiProvider!.getAllSousCategories(id,page);
//   }
 

 
}
