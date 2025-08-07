import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:games_flutter/game/components/bullet.dart';
import 'package:games_flutter/game/game.dart';

class Base extends PositionComponent with CollisionCallbacks {
  static final _paint = Paint()..color = Colors.yellow;

  // 持有对主游戏类的引用，以便调用游戏结束方法
  final TankGame game;

  Base({required this.game, required Vector2 position, required Vector2 size})
      : super(position: position, size: size) {
    anchor = Anchor.topLeft;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawRect(size.toRect(), _paint);
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Bullet) {
      // 基地被任何子弹击中，游戏结束
      game.gameOver();
      removeFromParent(); // 基地消失
    }
  }
}
