import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:games_flutter/game/components/enemy.dart';
import 'package:games_flutter/game/components/player.dart';
import 'package:games_flutter/game/components/wall.dart';

// 定义子弹的所有者
enum BulletOwner { player, enemy }

class Bullet extends PositionComponent with CollisionCallbacks {
  static final _playerPaint = Paint()..color = Colors.amber;
  static final _enemyPaint = Paint()..color = Colors.redAccent;
  final Vector2 velocity;
  final BulletOwner owner;

  Bullet({
    required Vector2 position,
    required this.velocity,
    required this.owner,
  }) : super(position: position) {
    size = Vector2.all(8); // 子弹大小
    anchor = Anchor.center;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final paint = owner == BulletOwner.player ? _playerPaint : _enemyPaint;
    canvas.drawCircle(size.toRect().center, size.x / 2, paint);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * dt;
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Wall) {
      other.removeFromParent();
      removeFromParent();
    } else if (owner == BulletOwner.player && other is Enemy) {
      other.removeFromParent();
      removeFromParent();
    } else if (owner == BulletOwner.enemy && other is Player) {
      other.hit(); // 调用玩家的hit方法
      removeFromParent();
    }
  }
}
