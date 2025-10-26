import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class ConnectionService {
  Future<bool> hasInternetConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult.contains(ConnectivityResult.none)) {
      return false;
    }

    return await InternetConnection().hasInternetAccess;
  }

  Stream<bool> get connectionStream {
    return InternetConnection().onStatusChange.map(
          (status) => status == InternetStatus.connected,
    );
  }
}
