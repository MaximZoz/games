import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_lobby.dart';

/// Лобби для вкладки «Лобби»: соседние столы и своё активное лобби.
List<BtNearbyLobby> btVisibleLobbies(BtHub hub) {
  if (!hub.ready) return const [];
  final result = nearbyLobbiesOf(hub.mesh);
  final lobby = hub.lobby;
  if (!lobby.active || lobby.game == null) return result;
  final game = lobby.game!;
  final host = hub.mesh.identity;
  if (result.any((item) => item.hostId == host.deviceId)) return result;
  return [
    BtNearbyLobby(
      hostId: host.deviceId,
      hostName: host.name,
      game: game,
      settings: Map<String, dynamic>.from(lobby.settings),
      seats: lobby.members.length,
      maxPlayers: lobby.maxPlayers < 2 ? 2 : lobby.maxPlayers,
      nonce: 0,
    ),
    ...result,
  ];
}