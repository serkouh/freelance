// GENERATED CODE - DO NOT MODIFY BY HAND

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(_current != null, 'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false) ? locale.languageCode : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(context) {
    final instance = S.maybeOf(context);
    assert(instance != null, 'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?');
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Role title`
  String get titre_role {
    return Intl.message(
      'Role title',
      name: 'titre_role',
      desc: '',
      args: [],
    );
  }

  String get add_role {
    return Intl.message(
      'Add role',
      name: 'add_role',
      desc: '',
      args: [],
    );
  }

  String get online {
    return Intl.message(
      'Online',
      name: 'online',
      desc: '',
      args: [],
    );
  }

  String get login_error {
    return Intl.message(
      'login_error',
      name: 'login_error',
      desc: '',
      args: [],
    );
  }

  /// `No results found`
  String get empty {
    return Intl.message(
      'No results found',
      name: 'empty',
      desc: '',
      args: [],
    );
  }

  String get langues {
    return Intl.message(
      'Languages',
      name: 'langues',
      desc: '',
      args: [],
    );
  }

  /// `A problem has occurred`
  String get desoler {
    return Intl.message(
      'A problem has occurred',
      name: 'desoler',
      desc: '',
      args: [],
    );
  }

  String get welcome {
    return Intl.message(
      'Hi welcome',
      name: 'hi_welcome',
      desc: '',
      args: [],
    );
  }

  String get reset {
    return Intl.message(
      'reset',
      name: 'reset',
      desc: '',
      args: [],
    );
  }

  String get disponible {
    return Intl.message(
      'Disponible',
      name: 'disponible',
      desc: '',
      args: [],
    );
  }

  String get propre {
    return Intl.message(
      'Propre',
      name: 'propre',
      desc: '',
      args: [],
    );
  }

  String get non_Propre {
    return Intl.message(
      'Non Propre',
      name: 'non_Propre',
      desc: '',
      args: [],
    );
  }

  String get en_maintenance {
    return Intl.message(
      'En Maintenance',
      name: 'en_maintenance',
      desc: '',
      args: [],
    );
  }

  String get en_location {
    return Intl.message(
      'En location',
      name: 'en_location',
      desc: '',
      args: [],
    );
  }

  String get manuelle {
    return Intl.message(
      'Manuelle',
      name: 'manuelle',
      desc: '',
      args: [],
    );
  }

  String get hybride {
    return Intl.message(
      'Hybride',
      name: 'hybride',
      desc: '',
      args: [],
    );
  }

  String get diesel {
    return Intl.message(
      'Diesel',
      name: 'diesel',
      desc: '',
      args: [],
    );
  }

  String get electrique {
    return Intl.message(
      'Electrique',
      name: 'electrique',
      desc: '',
      args: [],
    );
  }

  /// `research`
  String get recherche {
    return Intl.message(
      'research',
      name: 'recherche',
      desc: '',
      args: [],
    );
  }

  /// `Insurance price`
  String get prix_assuance {
    return Intl.message(
      'Insurance price',
      name: 'prix_assuance',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete the role ?`
  String get delete_role_desc {
    return Intl.message(
      'Are you sure you want to delete the role ?',
      name: 'delete_role_desc',
      desc: '',
      args: [],
    );
  }

  /// `Successfully added`
  String get add_succes {
    return Intl.message(
      'Successfully added',
      name: 'add_succes',
      desc: '',
      args: [],
    );
  }

  /// `Successfully edited`
  String get edit_succes {
    return Intl.message(
      'Successfully edited',
      name: 'edit_succes',
      desc: '',
      args: [],
    );
  }

  /// `Successfully deleted`
  String get delete_succes {
    return Intl.message(
      'Successfully deleted',
      name: 'delete_succes',
      desc: '',
      args: [],
    );
  }

  /// `rental price exception`
  String get prix_location_exception {
    return Intl.message(
      'rental price exception',
      name: 'prix_location_exception',
      desc: '',
      args: [],
    );
  }

  /// `end date`
  String get date_fin {
    return Intl.message(
      'end date',
      name: 'date_fin',
      desc: '',
      args: [],
    );
  }

  /// `Email`
  String get hint_email {
    return Intl.message(
      'Email',
      name: 'hint_email',
      desc: '',
      args: [],
    );
  }

  String get hint_search {
    return Intl.message(
      'Search',
      name: 'hint_search',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get hint_password {
    return Intl.message(
      'Password',
      name: 'hint_password',
      desc: '',
      args: [],
    );
  }

  String get english {
    return Intl.message(
      'English',
      name: 'English',
      desc: '',
      args: [],
    );
  }

  String get french {
    return Intl.message(
      'French',
      name: 'French',
      desc: '',
      args: [],
    );
  }

  String get spanish {
    return Intl.message(
      'Spanish',
      name: 'Spanish',
      desc: '',
      args: [],
    );
  }

  String get italien {
    return Intl.message(
      'Italien',
      name: 'Italien',
      desc: '',
      args: [],
    );
  }

  String get arabic {
    return Intl.message(
      'العربية',
      name: 'Arabic',
      desc: '',
      args: [],
    );
  }

  /// `Last name`
  String get hint_nom {
    return Intl.message(
      'Last name',
      name: 'hint_nom',
      desc: '',
      args: [],
    );
  }

  /// `First name`
  String get hint_prenom {
    return Intl.message(
      'First name',
      name: 'hint_prenom',
      desc: '',
      args: [],
    );
  }

  /// `Create a reservation`
  String get matricule {
    return Intl.message(
      'matricule',
      name: 'matricule',
      desc: '',
      args: [],
    );
  }

  /// `Research`
  String get chercher {
    return Intl.message(
      'Research',
      name: 'chercher',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to cancel the reservation ?`
  String get cancel_res {
    return Intl.message(
      'Are you sure you want to cancel the reservation ?',
      name: 'cancel_res',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your postal code`
  String get error_blank_code {
    return Intl.message(
      'Please enter your postal code',
      name: 'error_blank_code',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your email`
  String get error_blank_email {
    return Intl.message(
      'Please enter your email',
      name: 'error_blank_email',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your phone number`
  String get error_blank_tele {
    return Intl.message(
      'Phone number most be more than 10',
      name: 'error_blank_tele',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your birthdate`
  String get error_blank_date {
    return Intl.message(
      'Please enter your birthdate',
      name: 'error_blank_date',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your adress`
  String get error_blank_adress {
    return Intl.message(
      'Please enter your adress',
      name: 'error_blank_adress',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your city`
  String get error_blank_ville {
    return Intl.message(
      'Please enter your city',
      name: 'error_blank_ville',
      desc: '',
      args: [],
    );
  }

  /// `Please confirm your password`
  String get error_blank_confi_password {
    return Intl.message(
      'Please confirm your password',
      name: 'error_blank_confi_password',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your password again`
  String get error_blank_new_password {
    return Intl.message(
      'Please enter your password again',
      name: 'error_blank_new_password',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your password`
  String get error_blank_password {
    return Intl.message(
      'Please enter your password',
      name: 'error_blank_password',
      desc: '',
      args: [],
    );
  }

  /// `The password must contain at least 8 characters and not more than 16.`
  String get error_password {
    return Intl.message(
      'The password must contain at least 8 characters and not more than 16.',
      name: 'error_password',
      desc: '',
      args: [],
    );
  }

  /// `The passwords aren't the same`
  String get error_mismatched_passwords {
    return Intl.message(
      'The passwords aren\'t the same',
      name: 'error_mismatched_passwords',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid email`
  String get error_email {
    return Intl.message(
      'Please enter a valid email',
      name: 'error_email',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your last name`
  String get error_blank_lastName {
    return Intl.message(
      'Please enter your last name',
      name: 'error_blank_lastName',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your first name`
  String get error_blank_firstName {
    return Intl.message(
      'Please enter your first name',
      name: 'error_blank_firstName',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your phone number`
  String get error_blank_phone {
    return Intl.message(
      'Please enter your phone number',
      name: 'error_blank_phone',
      desc: '',
      args: [],
    );
  }

  /// `Please accept the CGU`
  String get error_blank_cgu {
    return Intl.message(
      'Please accept the CGU',
      name: 'error_blank_cgu',
      desc: '',
      args: [],
    );
  }

  /// `The password must contain at least 8 characters`
  String get error_blank_lengthpassword {
    return Intl.message(
      'The password must contain at least 8 characters',
      name: 'error_blank_lengthpassword',
      desc: '',
      args: [],
    );
  }

  /// `Please try again in few minutes`
  String get no_internet {
    return Intl.message(
      'Please try again in few minutes',
      name: 'no_internet',
      desc: '',
      args: [],
    );
  }

  /// `An error has occurred`
  String get error_survenue {
    return Intl.message(
      'An error has occurred',
      name: 'error_survenue',
      desc: '',
      args: [],
    );
  }

  /// `Please select your gender`
  String get error_blank_gendre {
    return Intl.message(
      'Please select your gender',
      name: 'error_blank_gendre',
      desc: '',
      args: [],
    );
  }

  /// `This field is mandatory`
  String get error_blank {
    return Intl.message(
      'This field is mandatory',
      name: 'error_blank',
      desc: '',
      args: [],
    );
  }

  String get min_Age {
    return Intl.message(
      'Min Age',
      name: 'min_Age',
      desc: '',
      args: [],
    );
  }

  String get licence_driver_Age {
    return Intl.message(
      'Licence driver Age',
      name: 'licence_driver_Age',
      desc: '',
      args: [],
    );
  }

  /// `Forgotten password ?`
  String get forgot_password {
    return Intl.message(
      'Forgotten password ?',
      name: 'forgot_password',
      desc: '',
      args: [],
    );
  }

  /// `This model doesn't exist`
  String get error_select_model {
    return Intl.message(
      'This model doesn\'t exist',
      name: 'error_select_model',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete this subsidiary ?`
  String get supprimer_filiale_confirm {
    return Intl.message(
      'Are you sure you want to delete this subsidiary ?',
      name: 'supprimer_filiale_confirm',
      desc: '',
      args: [],
    );
  }

  /// `Subscriptions`
  String get abonnements {
    return Intl.message(
      'Subscriptions',
      name: 'abonnements',
      desc: '',
      args: [],
    );
  }

  /// `Please select the transmission`
  String get error_select_transmission {
    return Intl.message(
      'Please select the transmission',
      name: 'error_select_transmission',
      desc: '',
      args: [],
    );
  }

  /// `Please select the fuel`
  String get error_select_carburant {
    return Intl.message(
      'Please select the fuel',
      name: 'error_select_carburant',
      desc: '',
      args: [],
    );
  }

  /// `Please select a subsidiary`
  String get error_select_filale {
    return Intl.message(
      'Please select a subsidiary',
      name: 'error_select_filale',
      desc: '',
      args: [],
    );
  }

  /// `Please select a price list`
  String get error_select_grille_tarifaire {
    return Intl.message(
      'Please select a price list',
      name: 'error_select_grille_tarifaire',
      desc: '',
      args: [],
    );
  }

  /// `Please select a vehicle location`
  String get error_select_emplacement_vehicule {
    return Intl.message(
      'Please select a vehicle location',
      name: 'error_select_emplacement_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Your password has been successfully modified`
  String get modif_password {
    return Intl.message(
      'Your password has been successfully modified',
      name: 'modif_password',
      desc: '',
      args: [],
    );
  }

  /// `Please select the driver's details`
  String get veuillez_informations_conducteur {
    return Intl.message(
      'Please select the driver\'s details',
      name: 'veuillez_informations_conducteur',
      desc: '',
      args: [],
    );
  }

  /// `Sign in`
  String get se_connect {
    return Intl.message(
      'Sign in',
      name: 'se_connect',
      desc: '',
      args: [],
    );
  }

  /// `Send`
  String get envoyer {
    return Intl.message(
      'Send',
      name: 'envoyer',
      desc: '',
      args: [],
    );
  }

  /// `Back`
  String get retour {
    return Intl.message(
      'Back',
      name: 'retour',
      desc: '',
      args: [],
    );
  }

  /// `Sign up`
  String get register {
    return Intl.message(
      'Sign up',
      name: 'register',
      desc: '',
      args: [],
    );
  }

  /// `Password forgotten`
  String get forgotten_password {
    return Intl.message(
      'Password forgotten',
      name: 'forgotten_password',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your email address to retrieve your password.`
  String get forgotten_password_desc {
    return Intl.message(
      'Please enter your email address to retrieve your password.',
      name: 'forgotten_password_desc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your informations to log on.`
  String get add_login_info {
    return Intl.message(
      'Please enter your informations to log on.',
      name: 'add_login_info',
      desc: '',
      args: [],
    );
  }

  /// `Reset password`
  String get reinitialisation_password {
    return Intl.message(
      'Reset password',
      name: 'reinitialisation_password',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your new password.`
  String get add_new_password {
    return Intl.message(
      'Please enter your new password.',
      name: 'add_new_password',
      desc: '',
      args: [],
    );
  }

  /// `Confirm password`
  String get confirm_password {
    return Intl.message(
      'Confirm password',
      name: 'confirm_password',
      desc: '',
      args: [],
    );
  }

  /// `Camera`
  String get camera {
    return Intl.message(
      'Camera',
      name: 'camera',
      desc: '',
      args: [],
    );
  }

  /// `Gallery`
  String get galerie {
    return Intl.message(
      'Gallery',
      name: 'galerie',
      desc: '',
      args: [],
    );
  }

//all
  String get tous {
    return Intl.message(
      'Tous',
      name: 'tous',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message(
      'Cancel',
      name: 'cancel',
      desc: '',
      args: [],
    );
  }

  /// `New user`
  String get nouveau_utilisateur {
    return Intl.message(
      'New user',
      name: 'nouveau_utilisateur',
      desc: '',
      args: [],
    );
  }

  /// `+ Add a profile picture`
  String get add_photo_profil {
    return Intl.message(
      '+ Add a profile picture',
      name: 'add_photo_profil',
      desc: '',
      args: [],
    );
  }

  /// `Last name`
  String get nom {
    return Intl.message(
      'Last name',
      name: 'nom',
      desc: '',
      args: [],
    );
  }

  /// `First name`
  String get prenom {
    return Intl.message(
      'First name',
      name: 'prenom',
      desc: '',
      args: [],
    );
  }

  /// `Email`
  String get adresse_email {
    return Intl.message(
      'Email',
      name: 'adresse_email',
      desc: '',
      args: [],
    );
  }

  /// `Agency`
  String get agence {
    return Intl.message(
      'Agency',
      name: 'agence',
      desc: '',
      args: [],
    );
  }

  /// `Phone number`
  String get numero_telephone {
    return Intl.message(
      'Phone number',
      name: 'numero_telephone',
      desc: '',
      args: [],
    );
  }

  /// `Birthdate`
  String get date_naissance {
    return Intl.message(
      'Birthdate',
      name: 'date_naissance',
      desc: '',
      args: [],
    );
  }

  /// `Address`
  String get adresse {
    return Intl.message(
      'Address',
      name: 'adresse',
      desc: '',
      args: [],
    );
  }

  /// `City`
  String get ville {
    return Intl.message(
      'City',
      name: 'ville',
      desc: '',
      args: [],
    );
  }

  /// `Postal code`
  String get code_postal {
    return Intl.message(
      'Postal code',
      name: 'code_postal',
      desc: '',
      args: [],
    );
  }

  /// `Role`
  String get role {
    return Intl.message(
      'Role',
      name: 'role',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get editer {
    return Intl.message(
      'Edit',
      name: 'editer',
      desc: '',
      args: [],
    );
  }

  /// `Rental agent`
  String get agent_location {
    return Intl.message(
      'Rental agent',
      name: 'agent_location',
      desc: '',
      args: [],
    );
  }

  /// `Deactivate this user`
  String get desactiver_utilisateur {
    return Intl.message(
      'Deactivate this user',
      name: 'desactiver_utilisateur',
      desc: '',
      args: [],
    );
  }

  /// `Activate this user`
  String get activer_utilisateur {
    return Intl.message(
      'Activate this user',
      name: 'activer_utilisateur',
      desc: '',
      args: [],
    );
  }

  /// `My users`
  String get mes_utilisateurs {
    return Intl.message(
      'My users',
      name: 'mes_utilisateurs',
      desc: '',
      args: [],
    );
  }

  /// `Add`
  String get ajouter {
    return Intl.message(
      'Add',
      name: 'ajouter',
      desc: '',
      args: [],
    );
  }

  /// `Search`
  String get search {
    return Intl.message(
      'Search',
      name: 'search',
      desc: '',
      args: [],
    );
  }

  String get messages {
    return Intl.message(
      'messages',
      name: 'messages',
      desc: '',
      args: [],
    );
  }

  String get groupes {
    return Intl.message(
      'groups',
      name: 'groups',
      desc: '',
      args: [],
    );
  }

  String get empty_chat {
    return Intl.message(
      'empty_chat',
      name: 'empty_chat',
      desc: '',
      args: [],
    );
  }

  /// `users`
  String get utilisateurs {
    return Intl.message(
      'users',
      name: 'utilisateurs',
      desc: '',
      args: [],
    );
  }

  /// `Filter`
  String get filtrer {
    return Intl.message(
      'Filter',
      name: 'filtrer',
      desc: '',
      args: [],
    );
  }

  /// `New client`
  String get nouveau_client {
    return Intl.message(
      'New client',
      name: 'nouveau_client',
      desc: '',
      args: [],
    );
  }

  /// `Personal details`
  String get informations_personelles {
    return Intl.message(
      'Personal details',
      name: 'informations_personelles',
      desc: '',
      args: [],
    );
  }

  /// `Business phone number`
  String get n_telephone_professionel {
    return Intl.message(
      'Business phone number',
      name: 'n_telephone_professionel',
      desc: '',
      args: [],
    );
  }

  /// `Company name`
  String get raison_social {
    return Intl.message(
      'Company name',
      name: 'raison_social',
      desc: '',
      args: [],
    );
  }

  /// `ID`
  String get piece_didentite {
    return Intl.message(
      'ID',
      name: 'piece_didentite',
      desc: '',
      args: [],
    );
  }

  /// `N° ID/ Passeport`
  String get n_id_passeport {
    return Intl.message(
      'N° ID/ Passeport',
      name: 'n_id_passeport',
      desc: '',
      args: [],
    );
  }

  /// `Add a picture of the ID`
  String get ajouter_photo_didentite {
    return Intl.message(
      'Add a picture of the ID',
      name: 'ajouter_photo_didentite',
      desc: '',
      args: [],
    );
  }

  /// `Driving licence details`
  String get informations_permis {
    return Intl.message(
      'Driving licence details',
      name: 'informations_permis',
      desc: '',
      args: [],
    );
  }

  /// `Driving licence number`
  String get n_permis {
    return Intl.message(
      'Driving licence number',
      name: 'n_permis',
      desc: '',
      args: [],
    );
  }

  /// `Issued on`
  String get emis_le {
    return Intl.message(
      'Issued on',
      name: 'emis_le',
      desc: '',
      args: [],
    );
  }

  /// `To`
  String get to {
    return Intl.message(
      'To',
      name: 'to',
      desc: '',
      args: [],
    );
  }

  /// `Add a picture of the driving licence`
  String get ajouter_photo_permis {
    return Intl.message(
      'Add a picture of the driving licence',
      name: 'ajouter_photo_permis',
      desc: '',
      args: [],
    );
  }

  /// `My clients`
  String get mes_clients {
    return Intl.message(
      'My clients',
      name: 'mes_clients',
      desc: '',
      args: [],
    );
  }

  /// `Clients`
  String get clients {
    return Intl.message(
      'Clients',
      name: 'clients',
      desc: '',
      args: [],
    );
  }

  /// `Add a subsidiary`
  String get ajout_filiale {
    return Intl.message(
      'Add a subsidiary',
      name: 'ajout_filiale',
      desc: '',
      args: [],
    );
  }

  /// `Subsidiary`
  String get filiale {
    return Intl.message(
      'Subsidiary',
      name: 'filiale',
      desc: '',
      args: [],
    );
  }

  /// `Subsidiary details`
  String get information_filiale {
    return Intl.message(
      'Subsidiary details',
      name: 'information_filiale',
      desc: '',
      args: [],
    );
  }

  /// `Manager last name`
  String get nom_gerant {
    return Intl.message(
      'Manager last name',
      name: 'nom_gerant',
      desc: '',
      args: [],
    );
  }

  /// `Manager first name`
  String get prenom_gerant {
    return Intl.message(
      'Manager first name',
      name: 'prenom_gerant',
      desc: '',
      args: [],
    );
  }

  /// `Number of vehicles`
  String get nombre_vehicules {
    return Intl.message(
      'Number of vehicles',
      name: 'nombre_vehicules',
      desc: '',
      args: [],
    );
  }

  /// `Company registration`
  String get k_bis {
    return Intl.message(
      'Company registration',
      name: 'k_bis',
      desc: '',
      args: [],
    );
  }

  /// `Confirm`
  String get confirmer {
    return Intl.message(
      'Confirm',
      name: 'confirmer',
      desc: '',
      args: [],
    );
  }

  /// `Delete the subsidiary`
  String get supprimer_filiale {
    return Intl.message(
      'Delete the subsidiary',
      name: 'supprimer_filiale',
      desc: '',
      args: [],
    );
  }

  /// `My subsidiaries`
  String get mes_filiales {
    return Intl.message(
      'My subsidiaries',
      name: 'mes_filiales',
      desc: '',
      args: [],
    );
  }

  /// `subsidiaries`
  String get filiales {
    return Intl.message(
      'subsidiaries',
      name: 'filiales',
      desc: '',
      args: [],
    );
  }

  /// `Add a vehicle`
  String get ajout_vehicule {
    return Intl.message(
      'Add a vehicle',
      name: 'ajout_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Assignment of the vehicle`
  String get affectation_vehicule {
    return Intl.message(
      'Assignment of the vehicle',
      name: 'affectation_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Price list`
  String get grille_tarifaire {
    return Intl.message(
      'Price list',
      name: 'grille_tarifaire',
      desc: '',
      args: [],
    );
  }

  /// `Location of the vehicle`
  String get emplacement_vehicule {
    return Intl.message(
      'Location of the vehicle',
      name: 'emplacement_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Saisissez l’emplacement du véhicule`
  String get saisissez_emplacement_vehicule {
    return Intl.message(
      'Saisissez l’emplacement du véhicule',
      name: 'saisissez_emplacement_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Vehicle details`
  String get details_vehicule {
    return Intl.message(
      'Vehicle details',
      name: 'details_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Transmission`
  String get transmission {
    return Intl.message(
      'Transmission',
      name: 'transmission',
      desc: '',
      args: [],
    );
  }

  /// `Fuel`
  String get carburant {
    return Intl.message(
      'Fuel',
      name: 'carburant',
      desc: '',
      args: [],
    );
  }

  /// `Passenger number`
  String get nombre_passagers {
    return Intl.message(
      'Passenger number',
      name: 'nombre_passagers',
      desc: '',
      args: [],
    );
  }

  /// `Inside`
  String get interieur {
    return Intl.message(
      'Inside',
      name: 'interieur',
      desc: '',
      args: [],
    );
  }

  /// `Power`
  String get puissance {
    return Intl.message(
      'Power',
      name: 'puissance',
      desc: '',
      args: [],
    );
  }

  /// `Mileage`
  String get kilometrage {
    return Intl.message(
      'Mileage',
      name: 'kilometrage',
      desc: '',
      args: [],
    );
  }

  /// `Km`
  String get km {
    return Intl.message(
      'Km',
      name: 'km',
      desc: '',
      args: [],
    );
  }

  /// `Colour`
  String get couleur {
    return Intl.message(
      'Colour',
      name: 'couleur',
      desc: '',
      args: [],
    );
  }

  /// `Number of doors`
  String get nombre_portes {
    return Intl.message(
      'Number of doors',
      name: 'nombre_portes',
      desc: '',
      args: [],
    );
  }

  /// `Lenght`
  String get longeur {
    return Intl.message(
      'Lenght',
      name: 'longeur',
      desc: '',
      args: [],
    );
  }

  /// `cm`
  String get cm {
    return Intl.message(
      'cm',
      name: 'cm',
      desc: '',
      args: [],
    );
  }

  /// `Height`
  String get hauteur {
    return Intl.message(
      'Height',
      name: 'hauteur',
      desc: '',
      args: [],
    );
  }

  /// `Comment`
  String get commentaire {
    return Intl.message(
      'Comment',
      name: 'commentaire',
      desc: '',
      args: [],
    );
  }

  /// `Next`
  String get suivant {
    return Intl.message(
      'Next',
      name: 'suivant',
      desc: '',
      args: [],
    );
  }

  /// `History of the vehicle`
  String get historique_vehicule {
    return Intl.message(
      'History of the vehicle',
      name: 'historique_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Vehicle documents`
  String get papiers_vehicule {
    return Intl.message(
      'Vehicle documents',
      name: 'papiers_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Car documents`
  String get papiers_voitures {
    return Intl.message(
      'Car documents',
      name: 'papiers_voitures',
      desc: '',
      args: [],
    );
  }

  /// `Brand`
  String get marque {
    return Intl.message(
      'Brand',
      name: 'marque',
      desc: '',
      args: [],
    );
  }

  /// `Model`
  String get modele {
    return Intl.message(
      'Model',
      name: 'modele',
      desc: '',
      args: [],
    );
  }

  /// `Immatriculation`
  String get immatriculation {
    return Intl.message(
      'Immatriculation',
      name: 'immatriculation',
      desc: '',
      args: [],
    );
  }

  /// `Category`
  String get categorie {
    return Intl.message(
      'Category',
      name: 'categorie',
      desc: '',
      args: [],
    );
  }

  /// `Launch date`
  String get date_mise_circulation {
    return Intl.message(
      'Launch date',
      name: 'date_mise_circulation',
      desc: '',
      args: [],
    );
  }

  /// `Availability`
  String get disponibilte {
    return Intl.message(
      'Availability',
      name: 'disponibilte',
      desc: '',
      args: [],
    );
  }

  /// `Available vehicle`
  String get vehicule_disponible {
    return Intl.message(
      'Available vehicle',
      name: 'vehicule_disponible',
      desc: '',
      args: [],
    );
  }

  /// `Vehicle details`
  String get information_vehicule {
    return Intl.message(
      'Vehicle details',
      name: 'information_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Delete the vehicle`
  String get supprimer_vehicule {
    return Intl.message(
      'Delete the vehicle',
      name: 'supprimer_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Conference `
  String get conference {
    return Intl.message(
      'Conference ',
      name: 'conference',
      desc: '',
      args: [],
    );
  }

  /// `Rent`
  String get location {
    return Intl.message(
      'Rent',
      name: 'location',
      desc: '',
      args: [],
    );
  }

  /// `Maintenance`
  String get maintenance {
    return Intl.message(
      'Maintenance',
      name: 'maintenance',
      desc: '',
      args: [],
    );
  }

  /// `Registration document and others`
  String get carte_grise_papiers {
    return Intl.message(
      'Registration document and others',
      name: 'carte_grise_papiers',
      desc: '',
      args: [],
    );
  }

  /// `+ Add scanned pictures`
  String get ajouter_photos_scannees {
    return Intl.message(
      '+ Add scanned pictures',
      name: 'ajouter_photos_scannees',
      desc: '',
      args: [],
    );
  }

  /// `Fleet management`
  String get gestion_flotte {
    return Intl.message(
      'Fleet management',
      name: 'gestion_flotte',
      desc: '',
      args: [],
    );
  }

  /// `vehicles`
  String get vehicules {
    return Intl.message(
      'vehicles',
      name: 'vehicules',
      desc: '',
      args: [],
    );
  }

  /// `Sort by`
  String get trier_par {
    return Intl.message(
      'Sort by',
      name: 'trier_par',
      desc: '',
      args: [],
    );
  }

  /// `Decreasing price`
  String get prix_decroissant {
    return Intl.message(
      'Decreasing price',
      name: 'prix_decroissant',
      desc: '',
      args: [],
    );
  }

  /// `Increasing price`
  String get prix_croissant {
    return Intl.message(
      'Increasing price',
      name: 'prix_croissant',
      desc: '',
      args: [],
    );
  }

  /// `Sort`
  String get trier {
    return Intl.message(
      'Sort',
      name: 'trier',
      desc: '',
      args: [],
    );
  }

  /// `Add a fleet`
  String get ajout_un_parc {
    return Intl.message(
      'Add a fleet',
      name: 'ajout_un_parc',
      desc: '',
      args: [],
    );
  }

  /// `Fleet details`
  String get informations_parc {
    return Intl.message(
      'Fleet details',
      name: 'informations_parc',
      desc: '',
      args: [],
    );
  }

  /// `See vehicles list`
  String get voir_liste_vehicules {
    return Intl.message(
      'See vehicles list',
      name: 'voir_liste_vehicules',
      desc: '',
      args: [],
    );
  }

  /// `Fleet name`
  String get nom_parc {
    return Intl.message(
      'Fleet name',
      name: 'nom_parc',
      desc: '',
      args: [],
    );
  }

  /// `Manager last name`
  String get nom_responsable {
    return Intl.message(
      'Manager last name',
      name: 'nom_responsable',
      desc: '',
      args: [],
    );
  }

  /// `Manager first name`
  String get prenom_responsable {
    return Intl.message(
      'Manager first name',
      name: 'prenom_responsable',
      desc: '',
      args: [],
    );
  }

  /// `Manager phone number`
  String get n_telephone_responsable {
    return Intl.message(
      'Manager phone number',
      name: 'n_telephone_responsable',
      desc: '',
      args: [],
    );
  }

  /// `Fleet adress`
  String get adresse_parc {
    return Intl.message(
      'Fleet adress',
      name: 'adresse_parc',
      desc: '',
      args: [],
    );
  }

  /// `Delete the fleet`
  String get supprimer_parc {
    return Intl.message(
      'Delete the fleet',
      name: 'supprimer_parc',
      desc: '',
      args: [],
    );
  }

  /// `My fleets`
  String get mes_parcs {
    return Intl.message(
      'My fleets',
      name: 'mes_parcs',
      desc: '',
      args: [],
    );
  }

  /// `Fleets`
  String get parcs {
    return Intl.message(
      'Fleets',
      name: 'parcs',
      desc: '',
      args: [],
    );
  }

  /// `Roles management`
  String get gestion_roles {
    return Intl.message(
      'Roles management',
      name: 'gestion_roles',
      desc: '',
      args: [],
    );
  }

  /// `Manager`
  String get gerant {
    return Intl.message(
      'Manager',
      name: 'gerant',
      desc: '',
      args: [],
    );
  }

  /// `Permissions`
  String get permissions {
    return Intl.message(
      'Permissions',
      name: 'permissions',
      desc: '',
      args: [],
    );
  }

  /// `You can activate or deactivate the permissions`
  String get activer_desactiver_permissions {
    return Intl.message(
      'You can activate or deactivate the permissions',
      name: 'activer_desactiver_permissions',
      desc: '',
      args: [],
    );
  }

  /// `Delete the role`
  String get supprimer_role {
    return Intl.message(
      'Delete the role',
      name: 'supprimer_role',
      desc: '',
      args: [],
    );
  }

  /// `Roles lists`
  String get listes_roles {
    return Intl.message(
      'Roles lists',
      name: 'listes_roles',
      desc: '',
      args: [],
    );
  }

  /// `Add a prices list`
  String get ajouter_grille_tarifaire {
    return Intl.message(
      'Add a prices list',
      name: 'ajouter_grille_tarifaire',
      desc: '',
      args: [],
    );
  }

  /// `Primary information`
  String get information_primaire {
    return Intl.message(
      'Primary information',
      name: 'information_primaire',
      desc: '',
      args: [],
    );
  }

  /// `List name`
  String get nom_grille {
    return Intl.message(
      'List name',
      name: 'nom_grille',
      desc: '',
      args: [],
    );
  }

  /// `Rental price`
  String get prix_location {
    return Intl.message(
      'Rental price',
      name: 'prix_location',
      desc: '',
      args: [],
    );
  }

  /// `Duration`
  String get duree {
    return Intl.message(
      'Duration',
      name: 'duree',
      desc: '',
      args: [],
    );
  }

  /// `Price per hour`
  String get prix_heure {
    return Intl.message(
      'Price per hour',
      name: 'prix_heure',
      desc: '',
      args: [],
    );
  }

  /// `Price per day (Monday to Friday)`
  String get prix_jour_lundi_vendredi {
    return Intl.message(
      'Price per day (Monday to Friday)',
      name: 'prix_jour_lundi_vendredi',
      desc: '',
      args: [],
    );
  }

  /// `Price per weekends (Saturday and Sunday)`
  String get prix_weekends_samedi_dimanche {
    return Intl.message(
      'Price per weekends (Saturday and Sunday)',
      name: 'prix_weekends_samedi_dimanche',
      desc: '',
      args: [],
    );
  }

  /// `Price per month`
  String get prix_mois {
    return Intl.message(
      'Price per month',
      name: 'prix_mois',
      desc: '',
      args: [],
    );
  }

  /// `Kilometers limit`
  String get kilometrage_autorise {
    return Intl.message(
      'Kilometers limit',
      name: 'kilometrage_autorise',
      desc: '',
      args: [],
    );
  }

  /// `Kilometer per day`
  String get kilometre_jour {
    return Intl.message(
      'Kilometer per day',
      name: 'kilometre_jour',
      desc: '',
      args: [],
    );
  }

  /// `Damages cost`
  String get prix_degats {
    return Intl.message(
      'Damages cost',
      name: 'prix_degats',
      desc: '',
      args: [],
    );
  }

  /// `Scratch`
  String get rayure {
    return Intl.message(
      'Scratch',
      name: 'rayure',
      desc: '',
      args: [],
    );
  }

  /// `Spike`
  String get pointe {
    return Intl.message(
      'Spike',
      name: 'pointe',
      desc: '',
      args: [],
    );
  }

  /// `Friction`
  String get frottement {
    return Intl.message(
      'Friction',
      name: 'frottement',
      desc: '',
      args: [],
    );
  }

  /// `Crash`
  String get accident {
    return Intl.message(
      'Crash',
      name: 'accident',
      desc: '',
      args: [],
    );
  }

  /// `Prix des non conformités`
  String get prix_non_conformites {
    return Intl.message(
      'Prix des non conformités',
      name: 'prix_non_conformites',
      desc: '',
      args: [],
    );
  }

  /// `Cleanliness`
  String get proprote {
    return Intl.message(
      'Cleanliness',
      name: 'proprote',
      desc: '',
      args: [],
    );
  }

  /// `Excess mileage`
  String get depassement_kilometrage_autorise {
    return Intl.message(
      'Excess mileage',
      name: 'depassement_kilometrage_autorise',
      desc: '',
      args: [],
    );
  }

  /// `Non conformity of the fuel level`
  String get non_conformite_niveau_carburant {
    return Intl.message(
      'Non conformity of the fuel level',
      name: 'non_conformite_niveau_carburant',
      desc: '',
      args: [],
    );
  }

  /// `Luxury cars`
  String get voitures_luxuary {
    return Intl.message(
      'Luxury cars',
      name: 'voitures_luxuary',
      desc: '',
      args: [],
    );
  }

  /// `Options and insurances`
  String get options_assurances {
    return Intl.message(
      'Options and insurances',
      name: 'options_assurances',
      desc: '',
      args: [],
    );
  }

  /// `Options`
  String get options {
    return Intl.message(
      'Options',
      name: 'options',
      desc: '',
      args: [],
    );
  }

  /// `Unlimited mileage`
  String get kilometrage_illimite {
    return Intl.message(
      'Unlimited mileage',
      name: 'kilometrage_illimite',
      desc: '',
      args: [],
    );
  }

  /// `Ultrices morbi nunc magnis convallis.`
  String get ultrices_morbi_nunc_magnis_convallis {
    return Intl.message(
      'Ultrices morbi nunc magnis convallis.',
      name: 'ultrices_morbi_nunc_magnis_convallis',
      desc: '',
      args: [],
    );
  }

  /// `Price`
  String get prix {
    return Intl.message(
      'Price',
      name: 'prix',
      desc: '',
      args: [],
    );
  }

  /// `Home Sweet Home`
  String get home_sweet_home {
    return Intl.message(
      'Home Sweet Home',
      name: 'home_sweet_home',
      desc: '',
      args: [],
    );
  }

  /// `Add an option`
  String get ajouter_option {
    return Intl.message(
      'Add an option',
      name: 'ajouter_option',
      desc: '',
      args: [],
    );
  }

  /// `Option name`
  String get nom_option {
    return Intl.message(
      'Option name',
      name: 'nom_option',
      desc: '',
      args: [],
    );
  }

  /// `Option details`
  String get details_option {
    return Intl.message(
      'Option details',
      name: 'details_option',
      desc: '',
      args: [],
    );
  }

  /// `Option price`
  String get prix_option {
    return Intl.message(
      'Option price',
      name: 'prix_option',
      desc: '',
      args: [],
    );
  }

  /// `+ Add options`
  String get ajouter_options {
    return Intl.message(
      '+ Add options',
      name: 'ajouter_options',
      desc: '',
      args: [],
    );
  }

  /// `Insurances`
  String get assurances {
    return Intl.message(
      'Insurances',
      name: 'assurances',
      desc: '',
      args: [],
    );
  }

  /// `Premium insurance`
  String get assurance_premium {
    return Intl.message(
      'Premium insurance',
      name: 'assurance_premium',
      desc: '',
      args: [],
    );
  }

  /// `Add an insurance`
  String get ajouter_assurance {
    return Intl.message(
      'Add an insurance',
      name: 'ajouter_assurance',
      desc: '',
      args: [],
    );
  }

  /// `Insurance name`
  String get nom_assurance {
    return Intl.message(
      'Insurance name',
      name: 'nom_assurance',
      desc: '',
      args: [],
    );
  }

  /// `Insurance details`
  String get details_assurance {
    return Intl.message(
      'Insurance details',
      name: 'details_assurance',
      desc: '',
      args: [],
    );
  }

  /// `Luxury car`
  String get voiture_luxuary {
    return Intl.message(
      'Luxury car',
      name: 'voiture_luxuary',
      desc: '',
      args: [],
    );
  }

  /// `Baby seat`
  String get siege_bebe {
    return Intl.message(
      'Baby seat',
      name: 'siege_bebe',
      desc: '',
      args: [],
    );
  }

  /// `Normal insurance`
  String get assurance_normal {
    return Intl.message(
      'Normal insurance',
      name: 'assurance_normal',
      desc: '',
      args: [],
    );
  }

  /// `Delete the grid`
  String get supprimer_grille {
    return Intl.message(
      'Delete the grid',
      name: 'supprimer_grille',
      desc: '',
      args: [],
    );
  }

  /// `Primary informations`
  String get informations_primaires {
    return Intl.message(
      'Primary informations',
      name: 'informations_primaires',
      desc: '',
      args: [],
    );
  }

  /// `Grids`
  String get grilles {
    return Intl.message(
      'Grids',
      name: 'grilles',
      desc: '',
      args: [],
    );
  }

  /// `Calendar`
  String get calendrier {
    return Intl.message(
      'Calendar',
      name: 'calendrier',
      desc: '',
      args: [],
    );
  }

  /// `Caution`
  String get caution {
    return Intl.message(
      'Caution',
      name: 'caution',
      desc: '',
      args: [],
    );
  }

  String get motif {
    return Intl.message(
      'Motif',
      name: 'motif',
      desc: '',
      args: [],
    );
  }

  String get trees_saved {
    return Intl.message(
      'Trees Saved',
      name: 'trees_saved',
      desc: '',
      args: [],
    );
  }

  String get date_plus_ancienne {
    return Intl.message(
      'Date la plus ancienne',
      name: 'date_plus_ancienne',
      desc: '',
      args: [],
    );
  }

  String get date_plus_recente {
    return Intl.message(
      'Date la plus récente',
      name: 'date_plus_recente',
      desc: '',
      args: [],
    );
  }

  String get tree_Meter_descr {
    return Intl.message(
      'Tree Meter descr',
      name: 'tree_Meter_descr',
      desc: '',
      args: [],
    );
  }

  /// `Damage made with keys or a metal object on the paint and the chassis`
  String get aide_cle_objet_metal {
    return Intl.message(
      'Damage made with keys or a metal object on the paint and the chassis',
      name: 'aide_cle_objet_metal',
      desc: '',
      args: [],
    );
  }

  /// `Create a contract`
  String get creer_contrat {
    return Intl.message(
      'Create a contract',
      name: 'creer_contrat',
      desc: '',
      args: [],
    );
  }

  /// `Check at the state : `
  String get verifie_etat_lieux {
    return Intl.message(
      'Check at the state : ',
      name: 'verifie_etat_lieux',
      desc: '',
      args: [],
    );
  }

  /// `Last update : `
  String get derniere_mise_jour {
    return Intl.message(
      'Last update : ',
      name: 'derniere_mise_jour',
      desc: '',
      args: [],
    );
  }

  /// `Km at departure`
  String get km_depart {
    return Intl.message(
      'Km at departure',
      name: 'km_depart',
      desc: '',
      args: [],
    );
  }

  /// `Cleanliness at the departure : `
  String get etat_proprete_depart {
    return Intl.message(
      'Cleanliness at the departure : ',
      name: 'etat_proprete_depart',
      desc: '',
      args: [],
    );
  }

  /// `State of the vehicle  :`
  String get etat_vehicule {
    return Intl.message(
      'State of the vehicle  :',
      name: 'etat_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Contract`
  String get contrat {
    return Intl.message(
      'Contract',
      name: 'contrat',
      desc: '',
      args: [],
    );
  }

  /// `Contract n° `
  String get contrat_n {
    return Intl.message(
      'Contract n° ',
      name: 'contrat_n',
      desc: '',
      args: [],
    );
  }

  /// `End a contract : `
  String get cloture_contrat {
    return Intl.message(
      'End a contract : ',
      name: 'cloture_contrat',
      desc: '',
      args: [],
    );
  }

  /// `Departure details`
  String get informations_depart {
    return Intl.message(
      'Departure details',
      name: 'informations_depart',
      desc: '',
      args: [],
    );
  }

  /// `Return details`
  String get informations_retour {
    return Intl.message(
      'Return details',
      name: 'informations_retour',
      desc: '',
      args: [],
    );
  }

  /// `Refuel`
  String get plein {
    return Intl.message(
      'Refuel',
      name: 'plein',
      desc: '',
      args: [],
    );
  }

  /// `State of the vehicle`
  String get etat_voiture {
    return Intl.message(
      'State of the vehicle',
      name: 'etat_voiture',
      desc: '',
      args: [],
    );
  }

  /// `Reporter des degâts`
  String get reporter_degats {
    return Intl.message(
      'Reporter des degâts',
      name: 'reporter_degats',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get annuler {
    return Intl.message(
      'Cancel',
      name: 'annuler',
      desc: '',
      args: [],
    );
  }

  String get rappel {
    return Intl.message(
      'Reminder',
      name: 'rappel',
      desc: '',
      args: [],
    );
  }

  String get all_right {
    return Intl.message(
      'All right',
      name: 'all_right',
      desc: '',
      args: [],
    );
  }

  String get dissmis_always {
    return Intl.message(
      'I don\'t want to see this pop up anymore',
      name: 'dissmis_always',
      desc: '',
      args: [],
    );
  }

  String get rappel_description {
    return Intl.message(
      'Remember to check the license before taking the next step',
      name: 'rappel_description',
      desc: '',
      args: [],
    );
  }

  /// `Proceed`
  String get continuer {
    return Intl.message(
      'Proceed',
      name: 'continuer',
      desc: '',
      args: [],
    );
  }

  /// `Contacts management`
  String get gestion_contrats {
    return Intl.message(
      'Contacts management',
      name: 'gestion_contrats',
      desc: '',
      args: [],
    );
  }

  /// `contracts`
  String get contrats {
    return Intl.message(
      'contracts',
      name: 'contrats',
      desc: '',
      args: [],
    );
  }

  /// `Discover`
  String get decouvrez {
    return Intl.message(
      'Discover',
      name: 'decouvrez',
      desc: '',
      args: [],
    );
  }

  /// `Contract details :`
  String get details_contrat {
    return Intl.message(
      'Contract details :',
      name: 'details_contrat',
      desc: '',
      args: [],
    );
  }

  /// `Contract number`
  String get n_contrat {
    return Intl.message(
      'Contract number',
      name: 'n_contrat',
      desc: '',
      args: [],
    );
  }

  /// `Contract date`
  String get date_contrat {
    return Intl.message(
      'Contract date',
      name: 'date_contrat',
      desc: '',
      args: [],
    );
  }

  /// `Fuel`
  String get essence {
    return Intl.message(
      'Fuel',
      name: 'essence',
      desc: '',
      args: [],
    );
  }

  /// `Automatic`
  String get automatique {
    return Intl.message(
      'Automatic',
      name: 'automatique',
      desc: '',
      args: [],
    );
  }

  /// `Date`
  String get date {
    return Intl.message(
      'Date',
      name: 'date',
      desc: '',
      args: [],
    );
  }

  /// `Insurance`
  String get assurance {
    return Intl.message(
      'Insurance',
      name: 'assurance',
      desc: '',
      args: [],
    );
  }

  /// `Lieu de pick up`
  String get lieu_pick_up {
    return Intl.message(
      'Lieu de pick up',
      name: 'lieu_pick_up',
      desc: '',
      args: [],
    );
  }

  String get total_options {
    return Intl.message(
      'Total options',
      name: 'total_options',
      desc: '',
      args: [],
    );
  }

  String get autres {
    return Intl.message(
      "Autres",
      name: 'autres',
      desc: '',
      args: [],
    );
  }

  String get degat_materiel {
    return Intl.message(
      "Dégât matériel",
      name: 'degat_materiel',
      desc: '',
      args: [],
    );
  }

  String get excedant_kilometrage {
    return Intl.message(
      "Excédant kilométrage",
      name: 'excedant_kilometrage',
      desc: '',
      args: [],
    );
  }

  String get franchise {
    return Intl.message(
      "Franchise",
      name: 'franchise',
      desc: '',
      args: [],
    );
  }

  String get contravention {
    return Intl.message(
      "Contravention",
      name: 'contravention',
      desc: '',
      args: [],
    );
  }

  String get drivers {
    return Intl.message(
      'Drivers',
      name: 'drivers',
      desc: '',
      args: [],
    );
  }

  String get montant_TVA {
    return Intl.message(
      'VAT amount',
      name: 'montant_TVA',
      desc: '',
      args: [],
    );
  }

  /// `Client details`
  String get details_clients {
    return Intl.message(
      'Client details',
      name: 'details_clients',
      desc: '',
      args: [],
    );
  }

  /// `First and last name`
  String get nom_prenom {
    return Intl.message(
      'First and last name',
      name: 'nom_prenom',
      desc: '',
      args: [],
    );
  }

  /// `Adress`
  String get addresse {
    return Intl.message(
      'Adress',
      name: 'addresse',
      desc: '',
      args: [],
    );
  }

  /// `Delivered`
  String get delivre {
    return Intl.message(
      'Delivered',
      name: 'delivre',
      desc: '',
      args: [],
    );
  }

  /// `Client type`
  String get type_client {
    return Intl.message(
      'Client type',
      name: 'type_client',
      desc: '',
      args: [],
    );
  }

  /// `Payment details`
  String get details_paiement {
    return Intl.message(
      'Payment details',
      name: 'details_paiement',
      desc: '',
      args: [],
    );
  }

  /// `Total`
  String get total {
    return Intl.message(
      'Total',
      name: 'total',
      desc: '',
      args: [],
    );
  }

  /// `Payment method`
  String get methode_paiement {
    return Intl.message(
      'Payment method',
      name: 'methode_paiement',
      desc: '',
      args: [],
    );
  }

  /// `Credit card type`
  String get type_carte {
    return Intl.message(
      'Credit card type',
      name: 'type_carte',
      desc: '',
      args: [],
    );
  }

  /// `Credit card holder`
  String get titulaire_du_carte {
    return Intl.message(
      'Credit card holder',
      name: 'titulaire_du_carte',
      desc: '',
      args: [],
    );
  }

  /// `Credit card number`
  String get n_carte {
    return Intl.message(
      'Credit card number',
      name: 'n_carte',
      desc: '',
      args: [],
    );
  }

  /// `Validity date`
  String get date_validite {
    return Intl.message(
      'Validity date',
      name: 'date_validite',
      desc: '',
      args: [],
    );
  }

  /// `Type of caution`
  String get type_caution {
    return Intl.message(
      'Type of caution',
      name: 'type_caution',
      desc: '',
      args: [],
    );
  }

  /// `Extend`
  String get prolonger {
    return Intl.message(
      'Extend',
      name: 'prolonger',
      desc: '',
      args: [],
    );
  }

  /// `End`
  String get cloturer {
    return Intl.message(
      'End',
      name: 'cloturer',
      desc: '',
      args: [],
    );
  }

  /// `Payment`
  String get paiment {
    return Intl.message(
      'Payment',
      name: 'paiment',
      desc: '',
      args: [],
    );
  }

  /// `Payment method`
  String get methode_paiment {
    return Intl.message(
      'Payment method',
      name: 'methode_paiment',
      desc: '',
      args: [],
    );
  }

  /// `Credit card`
  String get carte_bancaire {
    return Intl.message(
      'Credit card',
      name: 'carte_bancaire',
      desc: '',
      args: [],
    );
  }

  /// `Other`
  String get autre {
    return Intl.message(
      'Other',
      name: 'autre',
      desc: '',
      args: [],
    );
  }

  /// `Credit card details`
  String get informations_carte_bancaire {
    return Intl.message(
      'Credit card details',
      name: 'informations_carte_bancaire',
      desc: '',
      args: [],
    );
  }

  /// `Credit card number`
  String get card_n {
    return Intl.message(
      'Credit card number',
      name: 'card_n',
      desc: '',
      args: [],
    );
  }

  /// `CVV`
  String get cvv {
    return Intl.message(
      'CVV',
      name: 'cvv',
      desc: '',
      args: [],
    );
  }

  /// `Holder`
  String get titulaire {
    return Intl.message(
      'Holder',
      name: 'titulaire',
      desc: '',
      args: [],
    );
  }

  /// `Cautions and discount`
  String get cautions_remise {
    return Intl.message(
      'Cautions and discount',
      name: 'cautions_remise',
      desc: '',
      args: [],
    );
  }

  /// `Discount`
  String get remise {
    return Intl.message(
      'Discount',
      name: 'remise',
      desc: '',
      args: [],
    );
  }

  /// `Percentage`
  String get pourcentage {
    return Intl.message(
      'Percentage',
      name: 'pourcentage',
      desc: '',
      args: [],
    );
  }

  /// `Amount`
  String get montant {
    return Intl.message(
      'Amount',
      name: 'montant',
      desc: '',
      args: [],
    );
  }

  /// `VAT`
  String get tva {
    return Intl.message(
      'VAT',
      name: 'tva',
      desc: '',
      args: [],
    );
  }

  /// `Signature`
  String get signature {
    return Intl.message(
      'Signature',
      name: 'signature',
      desc: '',
      args: [],
    );
  }

  /// `Credit card holder`
  String get titulaire_carte {
    return Intl.message(
      'Credit card holder',
      name: 'titulaire_carte',
      desc: '',
      args: [],
    );
  }

  /// `Press here to sign up`
  String get appuyez_pour_signer {
    return Intl.message(
      'Press here to sign up',
      name: 'appuyez_pour_signer',
      desc: '',
      args: [],
    );
  }

  /// `Draw your signature`
  String get draw_signature {
    return Intl.message(
      'Draw your signature',
      name: 'draw_signature',
      desc: '',
      args: [],
    );
  }

  /// `CLEAR`
  String get clear {
    return Intl.message(
      'CLEAR',
      name: 'clear',
      desc: '',
      args: [],
    );
  }

  /// `The credit card is valid`
  String get carte_paiement_valide {
    return Intl.message(
      'The credit card is valid',
      name: 'carte_paiement_valide',
      desc: '',
      args: [],
    );
  }

  /// `Type of damages`
  String get type_degat {
    return Intl.message(
      'Type of damages',
      name: 'type_degat',
      desc: '',
      args: [],
    );
  }

  /// `Add pictures`
  String get ajouter_photos {
    return Intl.message(
      'Add pictures',
      name: 'ajouter_photos',
      desc: '',
      args: [],
    );
  }

  /// `Add a comment`
  String get ajouter_commentaire {
    return Intl.message(
      'Add a comment',
      name: 'ajouter_commentaire',
      desc: '',
      args: [],
    );
  }

  /// `Register and add other damages`
  String get enregistrer_ajouter_degats {
    return Intl.message(
      'Register and add other damages',
      name: 'enregistrer_ajouter_degats',
      desc: '',
      args: [],
    );
  }

  /// `Updates history`
  String get historique_maintenace {
    return Intl.message(
      'Updates history',
      name: 'historique_maintenace',
      desc: '',
      args: [],
    );
  }

  /// `See more`
  String get show_more {
    return Intl.message(
      'See more',
      name: 'show_more',
      desc: '',
      args: [],
    );
  }

  /// `Update`
  String get mettre_a_jour {
    return Intl.message(
      'Update',
      name: 'mettre_a_jour',
      desc: '',
      args: [],
    );
  }

  /// `Are the damages repaired ?`
  String get degat_ete_repare {
    return Intl.message(
      'Are the damages repaired ?',
      name: 'degat_ete_repare',
      desc: '',
      args: [],
    );
  }

  /// `Archive`
  String get archiver {
    return Intl.message(
      'Archive',
      name: 'archiver',
      desc: '',
      args: [],
    );
  }

  /// `Add actions`
  String get ajout_actions {
    return Intl.message(
      'Add actions',
      name: 'ajout_actions',
      desc: '',
      args: [],
    );
  }

  /// `If other, precise`
  String get precisez_autre {
    return Intl.message(
      'If other, precise',
      name: 'precisez_autre',
      desc: '',
      args: [],
    );
  }

  /// `Press on the exact area of the damage on the right side then on add`
  String get clicque_ajouter_degat {
    return Intl.message(
      'Press on the exact area of the damage on the right side then on add',
      name: 'clicque_ajouter_degat',
      desc: '',
      args: [],
    );
  }

  /// `Checking`
  String get etat_lieux {
    return Intl.message(
      'Checking',
      name: 'etat_lieux',
      desc: '',
      args: [],
    );
  }

  /// `Reported damages`
  String get degats_reportes {
    return Intl.message(
      'Reported damages',
      name: 'degats_reportes',
      desc: '',
      args: [],
    );
  }

  /// `Archived damages`
  String get degats_archives {
    return Intl.message(
      'Archived damages',
      name: 'degats_archives',
      desc: '',
      args: [],
    );
  }

  /// `Actions`
  String get actions {
    return Intl.message(
      'Actions',
      name: 'actions',
      desc: '',
      args: [],
    );
  }

  /// `Manager`
  String get responsable {
    return Intl.message(
      'Manager',
      name: 'responsable',
      desc: '',
      args: [],
    );
  }

  /// `Add a new reservation`
  String get ajouter_nouvelle_reservation {
    return Intl.message(
      'Add a new reservation',
      name: 'ajouter_nouvelle_reservation',
      desc: '',
      args: [],
    );
  }

  /// `Add the client's details`
  String get ajouter_infos_client {
    return Intl.message(
      'Add the client\'s details',
      name: 'ajouter_infos_client',
      desc: '',
      args: [],
    );
  }

  /// `Payer`
  String get payeur {
    return Intl.message(
      'Payer',
      name: 'payeur',
      desc: '',
      args: [],
    );
  }

  /// `Driver payer`
  String get payeur_conducteur {
    return Intl.message(
      'Driver payer',
      name: 'payeur_conducteur',
      desc: '',
      args: [],
    );
  }

  /// `Phone number`
  String get n_telephone {
    return Intl.message(
      'Phone number',
      name: 'n_telephone',
      desc: '',
      args: [],
    );
  }

  /// `Please add the location of the pick up`
  String get veuillezentrez_lieu_pick_up {
    return Intl.message(
      'Please add the location of the pick up',
      name: 'veuillezentrez_lieu_pick_up',
      desc: '',
      args: [],
    );
  }

  /// `Add options`
  String get ajout_options {
    return Intl.message(
      'Add options',
      name: 'ajout_options',
      desc: '',
      args: [],
    );
  }

  /// `Additional airbags`
  String get airbags_supplementaires {
    return Intl.message(
      'Additional airbags',
      name: 'airbags_supplementaires',
      desc: '',
      args: [],
    );
  }

  /// `Sunroof`
  String get toil_ouvrant {
    return Intl.message(
      'Sunroof',
      name: 'toil_ouvrant',
      desc: '',
      args: [],
    );
  }

  /// `Standard insurance`
  String get assurance_standard {
    return Intl.message(
      'Standard insurance',
      name: 'assurance_standard',
      desc: '',
      args: [],
    );
  }

  /// `Basic insurance`
  String get assurance_basic {
    return Intl.message(
      'Basic insurance',
      name: 'assurance_basic',
      desc: '',
      args: [],
    );
  }

  /// `Maintenance history`
  String get historique_maintenance {
    return Intl.message(
      'Maintenance history',
      name: 'historique_maintenance',
      desc: '',
      args: [],
    );
  }

  /// `Find a client`
  String get trouver_client {
    return Intl.message(
      'Find a client',
      name: 'trouver_client',
      desc: '',
      args: [],
    );
  }

  /// `Create a new client`
  String get creer_nouveau_client {
    return Intl.message(
      'Create a new client',
      name: 'creer_nouveau_client',
      desc: '',
      args: [],
    );
  }

  /// `Book a vehicle`
  String get reserver_vehicule {
    return Intl.message(
      'Book a vehicle',
      name: 'reserver_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Date of departure`
  String get date_depart {
    return Intl.message(
      'Date of departure',
      name: 'date_depart',
      desc: '',
      args: [],
    );
  }

  /// `Date of return`
  String get date_retour {
    return Intl.message(
      'Date of return',
      name: 'date_retour',
      desc: '',
      args: [],
    );
  }

  /// `Filter`
  String get filter {
    return Intl.message(
      'Filter',
      name: 'filter',
      desc: '',
      args: [],
    );
  }

  /// `Energy`
  String get energie {
    return Intl.message(
      'Energy',
      name: 'energie',
      desc: '',
      args: [],
    );
  }

  /// `OK`
  String get ok {
    return Intl.message(
      'OK',
      name: 'ok',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get non {
    return Intl.message(
      'No',
      name: 'No',
      desc: '',
      args: [],
    );
  }

  /// `Yes`
  String get oui {
    return Intl.message(
      'Yes',
      name: 'oui',
      desc: '',
      args: [],
    );
  }

  String get invali_LCand_Birdth {
    return Intl.message(
      'For sport cars the drivers should not have  a driver licence  of less than 5 years for one of them or age less than 25',
      name: 'invali_LCand_Birdth',
      desc: '',
      args: [],
    );
  }

  String get is_Sport_Car {
    return Intl.message(
      'is sport car ?',
      name: 'is_Sport_Car',
      desc: '',
      args: [],
    );
  }

  /// `Sum up`
  String get resume {
    return Intl.message(
      'Sum up',
      name: 'resume',
      desc: '',
      args: [],
    );
  }

  /// `Rental privacy policy`
  String get condition_generale_location {
    return Intl.message(
      'Rental privacy policy',
      name: 'condition_generale_location',
      desc: '',
      args: [],
    );
  }

  /// `Cancel the reservation`
  String get annuler_reservation {
    return Intl.message(
      'Cancel the reservation',
      name: 'annuler_reservation',
      desc: '',
      args: [],
    );
  }

  /// `Create a contract`
  String get generer_contrat {
    return Intl.message(
      'Create a contract',
      name: 'generer_contrat',
      desc: '',
      args: [],
    );
  }

  /// `Reservations`
  String get reservations {
    return Intl.message(
      'Reservations',
      name: 'reservations',
      desc: '',
      args: [],
    );
  }

  /// `Results`
  String get resultats_trouves {
    return Intl.message(
      'Results',
      name: 'resultats_trouves',
      desc: '',
      args: [],
    );
  }

  /// `From`
  String get a_partir {
    return Intl.message(
      'From',
      name: 'a_partir',
      desc: '',
      args: [],
    );
  }

  /// `Home`
  String get accueil {
    return Intl.message(
      'Home',
      name: 'accueil',
      desc: '',
      args: [],
    );
  }

  /// `Notifications`
  String get notifications {
    return Intl.message(
      'Notifications',
      name: 'notifications',
      desc: '',
      args: [],
    );
  }

  /// `My profile`
  String get mon_profil {
    return Intl.message(
      'Profile',
      name: 'mon_profil',
      desc: '',
      args: [],
    );
  }

  /// `Menu`
  String get menu {
    return Intl.message(
      'Menu',
      name: 'menu',
      desc: '',
      args: [],
    );
  }

  String get chat {
    return Intl.message(
      'Chat',
      name: 'chat',
      desc: '',
      args: [],
    );
  }

  /// `Quick access`
  String get acces_rapide {
    return Intl.message(
      'Quick access',
      name: 'acces_rapide',
      desc: '',
      args: [],
    );
  }

  /// `Statistics`
  String get statistiques {
    return Intl.message(
      'Statistics',
      name: 'statistiques',
      desc: '',
      args: [],
    );
  }

  /// `Categories`
  String get categories {
    return Intl.message(
      'Categories',
      name: 'categories',
      desc: '',
      args: [],
    );
  }

  /// `Log out`
  String get logout {
    return Intl.message(
      'Log out',
      name: 'logout',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to log out ?`
  String get logout_desc {
    return Intl.message(
      'Are you sure you want to log out ?',
      name: 'logout_desc',
      desc: '',
      args: [],
    );
  }

  /// `Confirmation`
  String get confirmation {
    return Intl.message(
      'Confirmation',
      name: 'confirmation',
      desc: '',
      args: [],
    );
  }

  /// `Please select a date for the reservation`
  String get error_select_date_reservation {
    return Intl.message(
      'Please select a date for the reservation',
      name: 'error_select_date_reservation',
      desc: '',
      args: [],
    );
  }

  /// `Please correct the errors in red before submit it`
  String get error_payment {
    return Intl.message(
      'Please correct the errors in red before submit it',
      name: 'error_payment',
      desc: '',
      args: [],
    );
  }

  String get error_blank_image {
    return Intl.message(
      'Please add image',
      name: 'error_blank_image',
      desc: '',
      args: [],
    );
  }

  String get particular {
    return Intl.message(
      'Particular',
      name: 'particular',
      desc: '',
      args: [],
    );
  }

  String get entreprise {
    return Intl.message(
      'Entreprise',
      name: 'entreprise',
      desc: '',
      args: [],
    );
  }

  /// `This field is mandatory`
  String get error_field_required {
    return Intl.message(
      'This field is mandatory',
      name: 'error_field_required',
      desc: '',
      args: [],
    );
  }

  /// `An error occured`
  String get error_serveur {
    return Intl.message(
      'An error occured',
      name: 'error_serveur',
      desc: '',
      args: [],
    );
  }

  /// `Your email and/or your password is incorrect.`
  String get error_login {
    return Intl.message(
      'Your email and/or your password is incorrect.',
      name: 'error_login',
      desc: '',
      args: [],
    );
  }

  /// `Update the state of your vehicles`
  String get walk_title_1 {
    return Intl.message(
      'Update the state of your vehicles',
      name: 'walk_title_1',
      desc: '',
      args: [],
    );
  }

  /// `Manage the fleet`
  String get walk_title_2 {
    return Intl.message(
      'Manage the fleet',
      name: 'walk_title_2',
      desc: '',
      args: [],
    );
  }

  /// `Manage your rental contracts`
  String get walk_title_3 {
    return Intl.message(
      'Manage your rental contracts',
      name: 'walk_title_3',
      desc: '',
      args: [],
    );
  }

  /// `The fuel level, evolution of the mileage and all descriptions are in your Rentex application.`
  String get walk_desc_1 {
    return Intl.message(
      'The fuel level, evolution of the mileage and all descriptions are in your Rentex application.',
      name: 'walk_desc_1',
      desc: '',
      args: [],
    );
  }

  /// `Manage your fleet with an optimized management`
  String get walk_desc_2 {
    return Intl.message(
      'Manage your fleet with an optimized management',
      name: 'walk_desc_2',
      desc: '',
      args: [],
    );
  }

  /// `Find all your rental contracts. No more papers, everything is in the application.`
  String get walk_desc_3 {
    return Intl.message(
      'Find all your rental contracts. No more papers, everything is in the application.',
      name: 'walk_desc_3',
      desc: '',
      args: [],
    );
  }

  /// `Finish`
  String get terminer {
    return Intl.message(
      'Finish',
      name: 'terminer',
      desc: '',
      args: [],
    );
  }

  /// `Please select a type`
  String get error_select_type {
    return Intl.message(
      'Please select a type',
      name: 'error_select_type',
      desc: '',
      args: [],
    );
  }

  /// `New agency`
  String get new_agency {
    return Intl.message(
      'New agency',
      name: 'new_agency',
      desc: '',
      args: [],
    );
  }

  /// `Add an agency`
  String get add_agency {
    return Intl.message(
      'Create new agency',
      name: 'add_agency',
      desc: '',
      args: [],
    );
  }

  /// `fill all fields`
  String get fill_allfields {
    return Intl.message(
      'Please fill in all fields',
      name: 'fill_allfields',
      desc: '',
      args: [],
    );
  }

  /// `Agency name`
  String get agency_name {
    return Intl.message(
      'Agency name',
      name: 'agency_name',
      desc: '',
      args: [],
    );
  }

  /// `Manager first name`
  String get firstName_manager {
    return Intl.message(
      'Manager first name',
      name: 'firstName_manager',
      desc: '',
      args: [],
    );
  }

  /// `Manager last name`
  String get lastName_manager {
    return Intl.message(
      'Manager last name',
      name: 'lastName_manager',
      desc: '',
      args: [],
    );
  }

  /// `Manager email`
  String get email_manager {
    return Intl.message(
      'Manager email',
      name: 'email_manager',
      desc: '',
      args: [],
    );
  }

  /// `State`
  String get etat {
    return Intl.message(
      'State',
      name: 'etat',
      desc: '',
      args: [],
    );
  }

  /// `I have read and accepted the terms and conditions`
  String get lu_acc_cgu {
    return Intl.message(
      'I have read and accepted the terms and conditions',
      name: 'lu_acc_cgu',
      desc: '',
      args: [],
    );
  }

  /// `terms and conditions`
  String get cgu {
    return Intl.message(
      'terms and conditions',
      name: 'cgu',
      desc: '',
      args: [],
    );
  }

  /// `Create`
  String get creer {
    return Intl.message(
      'Create',
      name: 'creer',
      desc: '',
      args: [],
    );
  }

  /// `Agency successfully created`
  String get agency_create {
    return Intl.message(
      'Agency successfully created',
      name: 'agency_create',
      desc: '',
      args: [],
    );
  }

  /// `Your account is currently checked. Please wait for a couple of minutes before verifying it.`
  String get verif_compte {
    return Intl.message(
      'Your account is currently checked. Please wait for a couple of minutes before verifying it.',
      name: 'verif_compte',
      desc: '',
      args: [],
    );
  }

  /// `Reconnect`
  String get reconnecter {
    return Intl.message(
      'Reconnect',
      name: 'reconnecter',
      desc: '',
      args: [],
    );
  }

  /// `Remember me`
  String get souvenir_moi {
    return Intl.message(
      'Remember me',
      name: 'souvenir_moi',
      desc: '',
      args: [],
    );
  }

  /// `Glad to see you on Rentex`
  String get voir_rentex {
    return Intl.message(
      'Glad to see you on Rentex',
      name: 'voir_rentex',
      desc: '',
      args: [],
    );
  }

  /// `I want to digitize my agency`
  String get digitaliser_agence {
    return Intl.message(
      'I want to digitize my agency',
      name: 'digitaliser_agence',
      desc: '',
      args: [],
    );
  }

  /// `Manage all your business directly on the Rentex app by subscribing for your agency`
  String get abonne_desc {
    return Intl.message(
      'Manage all your business directly on the Rentex app by subscribing for your agency',
      name: 'abonne_desc',
      desc: '',
      args: [],
    );
  }

  /// `Do you want to save the changes ?`
  String get save_edit {
    return Intl.message(
      'Do you want to save the changes ?',
      name: 'save_edit',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete this client ?`
  String get delete_client {
    return Intl.message(
      'Are you sure you want to delete this client ?',
      name: 'delete_client',
      desc: '',
      args: [],
    );
  }

  /// `Personal details`
  String get informations_personnelles {
    return Intl.message(
      'Personal details',
      name: 'informations_personnelles',
      desc: '',
      args: [],
    );
  }

  /// `Age`
  String get age {
    return Intl.message(
      'Age',
      name: 'age',
      desc: '',
      args: [],
    );
  }

  /// `Add a picture of your ID`
  String get add_photo_id {
    return Intl.message(
      'Add a picture of your ID',
      name: 'add_photo_id',
      desc: '',
      args: [],
    );
  }

  /// `Add a picture of your driving licence`
  String get add_photo_permis {
    return Intl.message(
      'Add a picture of your driving licence',
      name: 'add_photo_permis',
      desc: '',
      args: [],
    );
  }

  /// `Delete the client`
  String get want_delete_client {
    return Intl.message(
      'Delete the client',
      name: 'want_delete_client',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete this fleet ?`
  String get want_delete_park {
    return Intl.message(
      'Are you sure you want to delete this fleet ?',
      name: 'want_delete_park',
      desc: '',
      args: [],
    );
  }

  /// `You can't delete this fleet. Please change the location of your vehicles first.`
  String get want_delete_car {
    return Intl.message(
      'You can\'t delete this fleet. Please change the location of your vehicles first.',
      name: 'want_delete_car',
      desc: '',
      args: [],
    );
  }

  /// `Role deleted`
  String get role_deletet {
    return Intl.message(
      'Role deleted',
      name: 'role_deletet',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete this prices list ?`
  String get want_delete_grille {
    return Intl.message(
      'Are you sure you want to delete this prices list ?',
      name: 'want_delete_grille',
      desc: '',
      args: [],
    );
  }

  /// `Book`
  String get reserver {
    return Intl.message(
      'Book',
      name: 'reserver',
      desc: '',
      args: [],
    );
  }

  /// `Closed`
  String get ferme {
    return Intl.message(
      'Closed',
      name: 'ferme',
      desc: '',
      args: [],
    );
  }

  /// `In progress`
  String get en_cours {
    return Intl.message(
      'In progress',
      name: 'en_cours',
      desc: '',
      args: [],
    );
  }

  /// `Please insert your signature`
  String get add_signature {
    return Intl.message(
      'Please insert your signature',
      name: 'add_signature',
      desc: '',
      args: [],
    );
  }

  /// `Please try taking higher quality pictures of the damages`
  String get tips_1 {
    return Intl.message(
      'Please try taking higher quality pictures of the damages',
      name: 'tips_1',
      desc: '',
      args: [],
    );
  }

  /// `Please try taking higher quality pictures of the damages`
  String get tips_2 {
    return Intl.message(
      'Please try taking higher quality pictures of the damages',
      name: 'tips_2',
      desc: '',
      args: [],
    );
  }

  /// `Please try taking higher quality pictures of the damages`
  String get tips_3 {
    return Intl.message(
      'Please try taking higher quality pictures of the damages',
      name: 'tips_3',
      desc: '',
      args: [],
    );
  }

  /// `Please try taking higher quality pictures of the damages`
  String get tips_4 {
    return Intl.message(
      'Please try taking higher quality pictures of the damages',
      name: 'tips_4',
      desc: '',
      args: [],
    );
  }

  /// `Please select the damaged area`
  String get select_dmg {
    return Intl.message(
      'Please select the damaged area',
      name: 'select_dmg',
      desc: '',
      args: [],
    );
  }

  /// `Please select the type of damage`
  String get select_type_dmg {
    return Intl.message(
      'Please select the type of damage',
      name: 'select_type_dmg',
      desc: '',
      args: [],
    );
  }

  /// `Update`
  String get up_date {
    return Intl.message(
      'Update',
      name: 'up_date',
      desc: '',
      args: [],
    );
  }

  /// `Check the mileage`
  String get verifier_k {
    return Intl.message(
      'Check the mileage',
      name: 'verifier_k',
      desc: '',
      args: [],
    );
  }

  /// `Payment`
  String get passer_paiement {
    return Intl.message(
      'Payment',
      name: 'passer_paiement',
      desc: '',
      args: [],
    );
  }

  /// `Payments history`
  String get historique_paiements {
    return Intl.message(
      'Payments history',
      name: 'historique_paiements',
      desc: '',
      args: [],
    );
  }

  /// `Add another driver`
  String get ajouter_conducteur {
    return Intl.message(
      'Add another driver',
      name: 'ajouter_conducteur',
      desc: '',
      args: [],
    );
  }

  /// `Help and support`
  String get assistance_support {
    return Intl.message(
      'Help and support',
      name: 'assistance_support',
      desc: '',
      args: [],
    );
  }

  /// `Log out`
  String get log_out {
    return Intl.message(
      'Log out',
      name: 'log_out',
      desc: '',
      args: [],
    );
  }

  /// `Connexion`
  String get connexion {
    return Intl.message(
      'Connexion',
      name: 'connexion',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get pwd {
    return Intl.message(
      'Password',
      name: 'pwd',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your information`
  String get add_login_information {
    return Intl.message(
      'Please enter your information',
      name: 'add_login_information',
      desc: '',
      args: [],
    );
  }

  /// `I connect`
  String get login {
    return Intl.message(
      'I connect',
      name: 'login',
      desc: '',
      args: [],
    );
  }

  /// `I create an account`
  String get signup {
    return Intl.message(
      'I create an account',
      name: 'signup',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your Agency`
  String get error_blank_agence {
    return Intl.message(
      'Please enter your Agency',
      name: 'error_blank_agence',
      desc: '',
      args: [],
    );
  }

  /// `Please enter the number of vehicles`
  String get error_blank_num_vehicule {
    return Intl.message(
      'Please enter the number of vehicles',
      name: 'error_blank_num_vehicule',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your iDPassport`
  String get error_img_iDPasseport {
    return Intl.message(
      'Please enter your iDPassport',
      name: 'error_img_iDPasseport',
      desc: '',
      args: [],
    );
  }

  String get indeterminer {
    return Intl.message(
      'Indeterminer',
      name: 'indeterminer',
      desc: '',
      args: [],
    );
  }

  String get fixe {
    return Intl.message(
      'Fixe',
      name: 'fixe',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your image permit`
  String get error_img_permis {
    return Intl.message(
      'Please enter your image permit',
      name: 'error_img_permis',
      desc: '',
      args: [],
    );
  }

  /// `Please select the user role`
  String get error_blank_role {
    return Intl.message(
      'Please select the user role',
      name: 'error_blank_role',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get enregistrer {
    return Intl.message(
      'Save',
      name: 'enregistrer',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'fr'),
      Locale.fromSubtags(languageCode: 'ar'),
      Locale.fromSubtags(languageCode: 'it'),
      Locale.fromSubtags(languageCode: 'es'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
