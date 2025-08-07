import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:games_flutter/game/components/bullet.dart';
import 'package:games_flutter/game/components/player.dart';
import 'package:games_flutter/game/components/wall.dart';
import 'package:games_flutter/game/game.dart';

class Enemy extends PositionComponent with CollisionCallbacks, HasGameRef<TankGame> {
  static final _paint = Paint()..color = const Color(0xFFFF5B5B); // 红色
  PlayerDirection direction = PlayerDirection.down;
  final double _speed = 100;
  final double _bulletSpeed = 250;
  int? _lastFireTime;
  final int _fireCooldown = 2000; // 2秒开火一次
  int? _lastDirectionChangeTime;
  final int _directionChangeCooldown = 3000; // 3秒改变一次方向

  Enemy({required Vector2 position}) : super(position: position) {
    size = Vector2.all(50.0);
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
    canvas.drawRect(size.toRect(), _paint);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _move(dt);
    _fire();
  }

  void _move(double dt) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lastDirectionChangeTime == null ||
        (now - _lastDirectionChangeTime! > _directionChangeCooldown)) {
      _changeDirection();
      _lastDirectionChangeTime = now;
    }

    switch (direction) {
      case PlayerDirection.up:
        position.y -= _speed * dt;
        angle = -pi / 2;
        break;
      case PlayerDirection.down:
        position.y += _speed * dt;
        angle = pi / 2;
        break;
      case PlayerDirection.left:
        position.x -= _speed * dt;
        angle = pi;
        break;
      case PlayerDirection.right:
        position.x += _speed * dt;
        angle = 0;
        break;
      case PlayerDirection.none:
        break;
    }
  }

  void _changeDirection() {
    final random = Random();
    final newDirectionIndex = random.nextInt(4);
    direction = PlayerDirection.values[newDirectionIndex];
  }

  void _fire() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lastFireTime != null && (now - _lastFireTime! < _fireCooldown)) {
      return;
    }
    _lastFireTime = now;

    final bulletVelocity = Vector2(cos(angle), sin(angle)) * _bulletSpeed;
    final bullet = Bullet(
      owner: BulletOwner.enemy, // 设置所有者为敌人
      position: position + Vector2(cos(angle), sin(angle)) * (size.x / 2),
      velocity: bulletVelocity,
    );
    gameRef.add(bullet);
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Wall || other is Enemy) {
      // 碰到墙或者其他敌人，立即改变方向
      _changeDirection();
    }
  }

  @override
  void onRemove() {
    super.onRemove();
    gameRef.onEnemyDestroyed();
  }
}
