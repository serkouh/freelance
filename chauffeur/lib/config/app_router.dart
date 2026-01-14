/*import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:chauffeur/screens/about_screen.dart';
import 'package:chauffeur/screens/add_card_profile.dart';
import 'package:chauffeur/screens/add_card_screen.dart';
import 'package:chauffeur/screens/edit_info_screen.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:chauffeur/screens/login_phone_screen.dart';
import 'package:chauffeur/screens/login_screen.dart';
import 'package:chauffeur/screens/profile_screen.dart';
import 'package:chauffeur/screens/splash_screen.dart';
import 'package:chauffeur/screens/trajets_screen.dart';

class GoRouterSetup {
  static final GoRouter _router = GoRouter(
    initialLocation: '/map',
    routes: <GoRoute>[
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) {
          return const Text('Home');
        },
        routes: <GoRoute>[
          GoRoute(
            path: 'map',
            name: 'map',
            builder: (context, state) {
              return HomeScreen(
                comesfromjail: false,
              );
            },
            routes: const <GoRoute>[
              /* GoRoute(
                path: 'ajouter-arret',
                name: 'ajouter-arret',
                builder: (context, state) {
                  return const AjouterArretScreen();
                },
              ),*/
            ],
          ),
          GoRoute(
            path: 'add-card',
            name: 'add-card',
            builder: (context, state) {
              return const AddCardScreen();
            },
          ),
          GoRoute(
            path: 'profile',
            name: 'profile',
            builder: (context, state) {
              return const ProfileScreen();
            },
            routes: <GoRoute>[
              GoRoute(
                path: 'edit',
                name: 'edit',
                redirect: (context, state) => '/profile/edit/info',
                routes: [
                  GoRoute(
                    path: 'info',
                    name: 'info',
                    builder: (context, state) {
                      return const EditInfoScreen();
                    },
                  ),
                ],
              ),
              GoRoute(
                path: 'card',
                name: 'card',
                redirect: (context, state) => '/profile/card/edit_card',
                routes: [
                  GoRoute(
                    path: 'edit_card',
                    name: 'edit_card',
                    builder: (context, state) {
                      return const AddCardScreenProfile();
                    },
                  ),
                ],
              ),
              /* GoRoute(
                name: 'edit_card',
                path: 'profile/card',
                builder: (context, state) {
                  return const AddCardScreenProfile();
                },
              ),*/
              GoRoute(
                path: 'mes-trajets',
                name: 'mes-trajets',
                builder: (context, state) {
                  return const TrajetsScreen();
                },
              ),
            ],
          ),
          GoRoute(
            path: 'about',
            name: 'about',
            builder: (context, state) {
              return const AboutScreen();
            },
          ),
        ],
      ),
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) {
          return const SplashScreen();
        },
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) {
          return const LoginScreen();
        },
        routes: <GoRoute>[
          GoRoute(
              path: 'phone',
              name: 'phone',
              pageBuilder: (context, state) {
                return CustomTransitionPage(
                  key: state.pageKey,
                  child: const LoginPhoneScreen(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(1, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    );
                  },
                );
              },
              routes: const <GoRoute>[]),
        ],
      )
    ],
  );

  static GoRouter get router => _router;
}
*/