import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:games_flutter/game/game.dart';
import 'package:games_flutter/ui/game_over_menu.dart';

void main() async {
  // 确保Flutter绑定已初始化
  WidgetsFlutterBinding.ensureInitialized();
  // 设置首选方向为横屏
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  final game = TankGame();
  runApp(
    GameWidget(
      game: game,
      overlayBuilderMap: {
        'GameOver': (context, TankGame game) {
          return GameOverMenu(game: game);
        },
        // 'Victory': (context, TankGame game) {
        //   return VictoryMenu(game: game);
        // },
      },
    ),
  );
}
