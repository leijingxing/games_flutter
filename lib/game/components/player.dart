import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';
import 'package:games_flutter/game/components/bullet.dart';
import 'package:games_flutter/game/components/wall.dart';
import 'package:games_flutter/game/game.dart';

// 定义一个枚举来表示坦克的移动方向
enum PlayerDirection { up, down, left, right, none }

class Player extends PositionComponent with CollisionCallbacks, HasGameRef<TankGame> {
  static final _paint = Paint()..color = const Color(0xFF63FF8B); // 亮绿色

  // 移动速度
  final double _speed = 150;
  // 子弹速度
  final double _bulletSpeed = 300;
  // 当前移动方向
  PlayerDirection direction = PlayerDirection.up; // 默认朝上
  // 上一次开火的时间
  int? _lastFireTime;
  // 开火冷却时间（毫秒）
  final int _fireCooldown = 500;
  // 用于存储上一帧的位置
  late Vector2 _lastPosition;

  Player() {
    size = Vector2.all(50.0); // 坦克大小为 50x50
    anchor = Anchor.center;   // 设置锚点为中心，方便旋转和定位
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _lastPosition = position.clone();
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
    _lastPosition = position.clone(); // 记录移动前的位置
    _move(dt);
  }

  void _move(double dt) {
    // 只有在移动时才改变方向
    if (direction != PlayerDirection.none) {
      final newDirection = direction;
      switch (newDirection) {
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
  }

  void fire() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lastFireTime != null && (now - _lastFireTime! < _fireCooldown)) {
      // 未达到冷却时间，不允许发射
      return;
    }

    // 记录本次开火时间
    _lastFireTime = now;

    // 根据当前坦克的角度计算子弹速度向量
    final bulletVelocity = Vector2(cos(angle), sin(angle)) * _bulletSpeed;

    // 创建子弹实例
    final bullet = Bullet(
      owner: BulletOwner.player, // 设置所有者为玩家
      position: position + Vector2(cos(angle), sin(angle)) * (size.x / 2), // 从坦克炮管口发射
      velocity: bulletVelocity,
    );

    // 将子弹添加到游戏中
    gameRef.add(bullet);
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Wall) {
      // 如果碰到墙，则回到上一个位置，实现阻挡效果
      position = _lastPosition;
    }
  }

  void hit() {
    gameRef.onPlayerDied();
    removeFromParent();
  }
}
