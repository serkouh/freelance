
import 'user_login_model.dart';

class  ConnectedUser{
  static final ConnectedUser _singleton = ConnectedUser._internal();

  User connectedUser = User();

  static void setConnectedUser(User user){
    //connectedUser = user;
    _singleton.connectedUser = user;
  }

  factory ConnectedUser() {
    return _singleton;
  }

  ConnectedUser._internal();
}