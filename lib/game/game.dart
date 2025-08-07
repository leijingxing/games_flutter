import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:games_flutter/game/components/base.dart';
import 'package:games_flutter/game/components/enemy.dart';
import 'package:games_flutter/game/components/player.dart';
import 'package:games_flutter/game/components/wall.dart';

enum GameState { playing, gameOver, victory }

class TankGame extends FlameGame
    with HasKeyboardHandlerComponents, HasCollisionDetection {
  late Player player;
  final Set<PlayerDirection> _activeDirections = {};

  GameState state = GameState.playing;
  int playerLives = 3;
  int totalEnemies = 3;
  late Vector2 playerSpawnPoint;

  @override
  Color backgroundColor() => const Color(0xFF222222);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    playerSpawnPoint = Vector2(size.x / 2 - 50, size.y - 50);
    resetGame();
  }

  void setupGame() {
    world.removeAll(world.children.where((c) => c is! CameraComponent));

    add(
      KeyboardListenerComponent(
        keyUp: {
          LogicalKeyboardKey.keyW: (keys) {
            _updatePlayerDirection(PlayerDirection.up, false);
            return true;
          },
          LogicalKeyboardKey.keyA: (keys) {
            _updatePlayerDirection(PlayerDirection.left, false);
            return true;
          },
          LogicalKeyboardKey.keyS: (keys) {
            _updatePlayerDirection(PlayerDirection.down, false);
            return true;
          },
          LogicalKeyboardKey.keyD: (keys) {
            _updatePlayerDirection(PlayerDirection.right, false);
            return true;
          },
        },
        keyDown: {
          LogicalKeyboardKey.keyW: (keys) {
            _updatePlayerDirection(PlayerDirection.up, true);
            return true;
          },
          LogicalKeyboardKey.keyA: (keys) {
            _updatePlayerDirection(PlayerDirection.left, true);
            return true;
          },
          LogicalKeyboardKey.keyS: (keys) {
            _updatePlayerDirection(PlayerDirection.down, true);
            return true;
          },
          LogicalKeyboardKey.keyD: (keys) {
            _updatePlayerDirection(PlayerDirection.right, true);
            return true;
          },
          LogicalKeyboardKey.space: (keys) {
            if (state == GameState.playing) player.fire();
            return true;
          },
        },
      ),
    );

    _addWalls();
    _addBase();
    _addEnemies();
    spawnPlayer();
    _addVirtualController(); // 添加虚拟控制器
  }

  bool _updatePlayerDirection(PlayerDirection direction, bool isDown) {
    if (state != GameState.playing) return false;

    if (isDown) {
      _activeDirections.add(direction);
    } else {
      _activeDirections.remove(direction);
    }

    if (_activeDirections.isNotEmpty) {
      player.direction = _activeDirections.last;
    } else {
      player.direction = PlayerDirection.none;
    }
    return true;
  }

  void _addVirtualController() {
    // 只在移动平台显示虚拟按键
    if (kIsWeb || !(defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
      return;
    }

    final buttonSize = 60.0;
    final buttonPaint = Paint()..color = Colors.white.withOpacity(0.5);
    final fireButtonPaint = Paint()..color = Colors.red.withOpacity(0.5);

    // 开火按钮
    add(
      HudButtonComponent(
        button: RectangleComponent(size: Vector2.all(buttonSize), paint: fireButtonPaint),
        position: Vector2(size.x - buttonSize - 20, size.y - buttonSize - 20),
        onPressed: () {
          if (state == GameState.playing) player.fire();
        },
      ),
    );

    // 方向键
    final dpad = PositionComponent(position: Vector2(20, size.y - buttonSize * 3 - 20));
    final directions = {
      PlayerDirection.up: Vector2(buttonSize, 0),
      PlayerDirection.down: Vector2(buttonSize, buttonSize * 2),
      PlayerDirection.left: Vector2(0, buttonSize),
      PlayerDirection.right: Vector2(buttonSize * 2, buttonSize),
    };

    directions.forEach((direction, position) {
      dpad.add(
        HudButtonComponent(
          button: RectangleComponent(size: Vector2.all(buttonSize), paint: buttonPaint),
          position: position,
          onPressed: () => _updatePlayerDirection(direction, true),
          onReleased: () => _updatePlayerDirection(direction, false),
        ),
      );
    });
    add(dpad);
  }

  void spawnPlayer() {
    player = Player();
    player.position = playerSpawnPoint;
    add(player);
  }

  void onPlayerDied() {
    playerLives--;
    if (playerLives <= 0) {
      gameOver();
    } else {
      Future.delayed(const Duration(seconds: 1), spawnPlayer);
    }
  }

  void onEnemyDestroyed() {
    totalEnemies--;
    if (totalEnemies <= 0) {
      // 胜利逻辑
    }
  }

  void gameOver() {
    state = GameState.gameOver;
    overlays.add('GameOver');
  }

  void restart() {
    resetGame();
    overlays.remove('GameOver');
  }

  void resetGame() {
    state = GameState.playing;
    playerLives = 3;
    totalEnemies = 3;
    setupGame();
  }

  void _addBase() {
    add(Base(game: this, position: Vector2(size.x / 2 - 25, size.y - 50), size: Vector2.all(50)));
  }

  void _addEnemies() {
    add(Enemy(position: Vector2(size.x / 2 - 100, 50)));
    add(Enemy(position: Vector2(size.x / 2, 50)));
    add(Enemy(position: Vector2(size.x / 2 + 100, 50)));
  }

  void _addWalls() {
    final screenWidth = size.x;
    final screenHeight = size.y;
    const wallThickness = 20.0;

    add(Wall(position: Vector2(0, 0), size: Vector2(screenWidth, wallThickness)));
    add(Wall(position: Vector2(0, screenHeight - wallThickness), size: Vector2(screenWidth, wallThickness)));
    add(Wall(position: Vector2(0, 0), size: Vector2(wallThickness, screenHeight)));
    add(Wall(position: Vector2(screenWidth - wallThickness, 0), size: Vector2(wallThickness, screenHeight)));
    add(Wall(position: Vector2(100, 100), size: Vector2(wallThickness * 5, wallThickness)));
    add(Wall(position: Vector2(screenWidth - 100 - wallThickness * 5, 100), size: Vector2(wallThickness * 5, wallThickness)));
  }
}
