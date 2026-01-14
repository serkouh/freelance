import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:get/get.dart';
import 'package:tawdaw/models/cart.dart';

import '../../../../models/cartProduct.dart';
import '../../Products/controller/Product_controller.dart';
import '../controller/cart_controller.dart';

// class QuantityCart extends GetView<CartController> {
//   // ProductsController productsController = Get.find();

//   QuantityCart({key, this.product});
//   Cart? product;

//   @override
//   Widget build(BuildContext context) {
//     return StatefulBuilder(builder: (context, setState) {
//       controller.qtetextEditingController.text = product!.qte.toString();
//       var qte = product!.qte;
//       return Row(
//         children: [
//           Expanded(
//             flex: 4,
//             child: IconButton(
//               onPressed: () {
//                 if (int.parse(product!.qte.toString()) > 1) {
//                   setState(() {
//                     int.parse(product!.qte.toString()) - 1;
//                     controller.changeQte(product);
//                   });

//                   // changeQte(qte);
//                 }
//               },
//               icon: Icon(Icons.indeterminate_check_box_rounded),
//             ),
//           ),
//           Expanded(
//             flex: 4,
//             child: TextField(
//               controller: controller.qtetextEditingController,
//               keyboardType: TextInputType.number,
//               onChanged: (value) {
//                 setState(() {
//                   qte = controller.qtetextEditingController.toString();

//                   controller.changeQte(product);
//                 });
//               },
//             ),
//           )

//           // Obx(() {
//           //   return Text(
//           //     "${product!.quantity!.value}",
//           //     style: TextStyle(
//           //       fontFamily: "Poppins",
//           //     ),
//           //   );
//           // }),
//           ,
//           Expanded(
//             flex: 4,
//             child: IconButton(
//               onPressed: () {
//                 //  controller.decrumentQte(quantity);
//                 int.parse(product!.qte.toString()) + 1;

//                 controller.changeQte(product);

//                 // print(quantity);
//               },
//               icon: Icon(Icons.add_box),
//             ),
//           ),
//         ],
//       );
//     });
//   }
// }
