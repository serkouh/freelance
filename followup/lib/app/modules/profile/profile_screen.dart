// // ignore_for_file: file_names
/* import 'package:followup/Values/AppTheme.dart';
 import 'package:followup/Values/Dimens.dart'; import 'package:followup/app/services/auth_service.dart';
 import 'package:followup/utils/utils.dart';
 import 'package:flutter/material.dart';
 import 'package:get/get.dart';
 import 'package:flutter/services.dart';

 import '../../../generated/l10n.dart';


 class ProfilePage extends GetView<ProfileController> {
  var authController = Get.find<AuthService>();

  ProfilePage({Key? key}) : super(key: key);
var profileController = Get.find<ProfileController>();

   @override
   Widget build(BuildContext context) {
     return Obx(() {
       return Scaffold(
         backgroundColor: Colors.white,
         appBar: AppBarActionEdit(
             callBack: () {
               if (controller.showEdit.value) {
                 if (controller.verifUser()) {
                 Utils.showDialogConfirmActiver(
                      "Voulez vous enregistrer les modifications ?",
                      () => controller.editProfileInformation(context),
                     () => Get.back());
               }
              } else {
                 // setState(() {
                 controller.showEdit.value = !controller.showEdit.value;
                // });
               }
             },
             title: S.current.mon_profil,
            showEdit: controller.showEdit.value),
         body: SafeArea(
           child: SingleChildScrollView(
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.center,
               mainAxisAlignment: MainAxisAlignment.center,
               children: [
                 StatefulBuilder(builder: (context, setState) {
                   return GestureDetector(
                     onTap: () {
                       if (controller.showEdit.value) {
                        controller.managePicker(setState);
                       }
                     },
                     child: Stack(
                      alignment: Alignment.topRight,
                      children: [
 SizedBox(
  height: 150,
 width: 150,
  child: Padding(
    padding: const EdgeInsets.all(Dimens.space_20px),
   child: ClipRRect(
        borderRadius: BorderRadius.circular(60),
        child: FadeInImage.assetNetwork(
           placeholder: "Assets/placeholder.png",
          imageErrorBuilder:
             (context, error, stackTrace) =>
                Image.asset(
            "Assets/placeholder.png",
          width: MediaQuery.of(context).size.width,
            fit: BoxFit.cover,
         ),
        image: Constants.baseUrlImg +
             Utils.getFilenameFromUrl(authController
                 .user.value.profile!.photo!),
         height: 50,
         width: 50,
          fit: BoxFit.cover,
         )),
   ),
),
                         Visibility(
                           visible: controller.showEdit.value,
                           child: Padding(
                             padding: const EdgeInsets.all(Dimens.space_16px),
                           child: Image.asset(
                              "Assets/edit_cir.png",                              height: Dimens.space_40px,                               width: Dimens.space_40px,
                              fit: BoxFit.contain,
                            ),
                         ),
                       ),
                       ],
                    ),
                  );
                 }),                 Center(
                  child: GestureDetector(
                     child: Text(                      "${authController.user.value.user} ${authController.user.value.profile!.lastName!}",
                      style: const TextStyle(
                          color: Color(0xFF363740),
                          fontSize: Dimens.text_size_large,
                          fontWeight: FontWeight.w600,
                           fontFamily: AppTheme.fontPoppinsMedium),
                     ),
                  ),
                ),
                 EditProfileTextField(
                   readOnly: !controller.showEdit.value,
                  context: context,
                   hintText: S.current.nom,
                  textEditingController: controller.nomTextController,
                 textInputType: TextInputType.emailAddress,
               ),
                 EditProfileTextField(
                   readOnly: !controller.showEdit.value,
                   context: context,
                   hintText: S.current.prenom,
                  textEditingController: controller.prenomTextController,
                   textInputType: TextInputType.text,
                 ),
                EditProfileTextField(
                   readOnly: true,
                   context: context,
                   hintText: S.current.adresse_email,
                   textEditingController: controller.mailTextController,*/
//                   textInputType: TextInputType.emailAddress,
//                   validator: (input) => !input!.contains('@')
//                       ? S.current.error_blank_email
//                       : null,
//                 ),
//                 EditProfileTextField(
//                   readOnly: !controller.showEdit.value,
//                   context: context,
//                   hintText: S.current.agence,
//                   textEditingController: controller.agenceTextController,
//                   textInputType: TextInputType.text,
//                 ),
//                 EditProfileTextField(
//                   readOnly: !controller.showEdit.value,
//                   context: context,
//                   hintText: S.current.n_telephone,
//                   textEditingController: controller.teleTextController,
//                   textInputType: TextInputType.phone,
//                 ),
//                 EditProfileTextField(
//                   onTap: () {
//                     if (controller.showEdit.value) {
//                       controller.selectedDateDebut(context);
//                     }
//                   },
//                   readOnly: true,
//                   context: context,
//                   hintText: S.current.date_naissance,
//                   textEditingController: controller.dateTextController,
//                   textInputType: TextInputType.text,
//                 ),
//                 EditProfileTextField(
//                   readOnly: !controller.showEdit.value,
//                   context: context,
//                   hintText: S.current.adresse,
//                   textEditingController: controller.addressTextController,
//                   textInputType: TextInputType.text,
//                 ),
//                 EditProfileTextField(
//                   readOnly: !controller.showEdit.value,
//                   context: context,
//                   hintText: S.current.ville,
//                   textEditingController: controller.villeTextController,
//                   textInputType: TextInputType.text,
//                 ),
//                 EditProfileTextField(
//                   inputFormatters: <TextInputFormatter>[
//                     FilteringTextInputFormatter.allow(RegExp("[0-9]")),
//                   ],
//                   readOnly: !controller.showEdit.value,
//                   context: context,
//                   hintText: S.current.code_postal,
//                   textEditingController: controller.postalTextController,
//                   textInputType: TextInputType.datetime,
//                 ),
//                 EditProfileTextField(
//                   onTap: () {
//                     if (controller.showEdit.value) {
//                       Get.toNamed(EditPassword.routeName);
//                     }
//                   },
//                   inputFormatters: <TextInputFormatter>[
//                     FilteringTextInputFormatter.allow(RegExp("[0-9]")),
//                   ],
//                   readOnly: true,
//                   context: context,
//                   hintText: S.current.hint_password,
//                   textEditingController: controller.pwdTextController,
//                   textInputType: TextInputType.datetime,
//                 ),
//                 const SizedBox(
//                   height: 20,
//                 )
//               ],
//             ),
//           ),
//         ),
//       );
//     });
//   }

//   @override
//   bool get wantKeepAlive => true;
// }
