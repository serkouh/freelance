import 'package:radiologieapp/core/utils/helpers.dart';
import 'package:radiologieapp/presentation/screens/account_solde_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/add_anounce_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/add_etablissement_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/annonce_details_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_agenda_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_annonces_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_etablissements_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_profile_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_propositions_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/received_proposal_screen.dart';
import 'package:radiologieapp/presentation/screens/conversation_detail_screen.dart';
import 'package:radiologieapp/presentation/screens/job_details_screen.dart';
import 'package:radiologieapp/presentation/screens/lobby_screen.dart';
import 'package:radiologieapp/presentation/screens/login_screen.dart';
import 'package:radiologieapp/presentation/screens/register_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/offer_remp_detail_screen.dart';
import 'package:radiologieapp/presentation/screens/messages_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_profile_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_proposals_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_agenda_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_filter_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_search_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/sended_proposal_screen.dart';
import 'package:radiologieapp/presentation/screens/user_profile_screen.dart';
import 'package:radiologieapp/presentation/widgets/wrappers/cabinet_main_wrapper.dart';
import 'package:radiologieapp/presentation/widgets/wrappers/mainwrapper.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class GoRouterSetup {
  /// Private navigator key
  static final GlobalKey<NavigatorState> _navigatorKey =
      GlobalKey<NavigatorState>();

  static final GoRouter _router = GoRouter(
    initialLocation: '/',
    navigatorKey: _navigatorKey,
    routes: [
      GoRoute(
        path: '/',
        name: 'lobby',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: LobbyScreen(key: state.pageKey),
          );
        },
        routes: [
          GoRoute(
            path: 'register',
            name: 'register',
            pageBuilder: (context, state) {
              return buildPageWithDefaultTransition(
                context: context,
                state: state,
                child: RegisterScreen(key: state.pageKey),
              );
            },
          ),
          /* GoRoute(
            path: 'login',
            name: 'login',
            pageBuilder: (context, state) {
              return buildPageWithDefaultTransition(
                context: context,
                state: state,
                child: LoginScreen(key: state.pageKey),
              );
            },
          ),*/
        ],
      ),

      /*   GoRoute(
        path: '/offre-remp-detail/:id',
        name: 'offre_remp_detail',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: OfferRempDetailScreen(key: state.pageKey),
          );
        },
      ),
       GoRoute(
        path: '/filter-offers',
        name: 'filter_offers',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: RemplacantFilterScreen(key: state.pageKey),
          );
        },
      ),*/
      /* GoRoute(
        path: '/conversation/:id',
        name: 'conversation_detail',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: ConversationDetailScreen(key: state.pageKey),
          );
        },
      ),*/
      GoRoute(
        path: '/add-anounce',
        name: 'add_anounce',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: AddAnounceScreen(key: state.pageKey),
          );
        },
      ),
      GoRoute(
        path: '/cabinet-add-etablissement',
        name: 'cabinet_add_etablissement',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: AddEtablissementScreen(key: state.pageKey),
          );
        },
      ),
      GoRoute(
        path: '/edit-anounce/:id',
        name: 'edit_anounce',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: AnnonceDetailsScreen(key: state.pageKey),
          );
        },
      ),
      GoRoute(
        path: '/details-job/:id',
        name: 'details_job',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: JobDetailsScreen(key: state.pageKey),
          );
        },
      ),
      GoRoute(
        path: '/received-proposal/:id',
        name: 'received_proposal',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: ReceivedProposalScreen(key: state.pageKey),
          );
        },
      ),
      /*  GoRoute(
        path: '/sended-proposal/:id',
        name: 'sended_proposal',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: SendedProposalScreen(key: state.pageKey),
          );
        },
      ),*/
      GoRoute(
        path: '/user-profile',
        name: 'user_profile',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: UserProfileScreen(key: state.pageKey),
          );
        },
      ),
      GoRoute(
        path: '/account-solde',
        name: 'account_solde',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: AccountSoldeScreen(key: state.pageKey),
          );
        },
      ),
      GoRoute(
        path: '/cabinet-etablissements',
        name: 'cabinet_etablissements',
        pageBuilder: (context, state) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: CabinetEtablissementsScreen(key: state.pageKey),
          );
        },
      ),

      /// Cabinet routes
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, navigationShell) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: CabinetMainWrapper(navShell: navigationShell),
          );
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cabinet-annonces',
                name: 'cabinet_annonces',
                builder: (context, state) {
                  return CabinetAnnoncesScreen(key: state.pageKey);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cabinet-agenda',
                name: 'cabinet_agenda',
                builder: (context, state) {
                  return CabinetAgendaScreen(key: state.pageKey);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cabinet-propositions',
                name: 'cabinet_propositions',
                builder: (context, state) {
                  return CabinetPropositionsScreen(key: state.pageKey);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cabinet-messagerie',
                name: 'cabinet_messagerie',
                builder: (context, state) {
                  return MessagesScreen(key: state.pageKey);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cabinet-profil',
                name: 'cabinet_profil',
                builder: (context, state) {
                  return CabinetProfileScreen(key: state.pageKey);
                },
              ),
            ],
          ),
        ],
      ),

      /// Remplacant routes
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, navigationShell) {
          return buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: MainWrapper(navShell: navigationShell),
          );
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/remplacant-search',
                name: 'remplacant_search',
                builder: (context, state) {
                  return RemplacantSearchScreen(key: state.pageKey);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/agenda',
                name: 'agenda',
                builder: (context, state) {
                  return RemplacantAgendaScreen(key: state.pageKey);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/propositions',
                name: 'proposition',
                builder: (context, state) {
                  return RemplacantProposalsScreen(key: state.pageKey);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/messagerie',
                name: 'messagerie',
                builder: (context, state) {
                  return MessagesScreen(key: state.pageKey);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profil',
                name: 'profil',
                builder: (context, state) {
                  return RemplacantProfileScreen(key: state.pageKey);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );

  static GoRouter get router => _router;
}
