import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Wall extends PositionComponent {
  static final _paint = Paint()..color = const Color(0xFFB76E22); // 棕色

  Wall({required Vector2 position, required Vector2 size})
      : super(position: position, size: size) {
    anchor = Anchor.topLeft;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // 为墙体添加一个矩形碰撞盒
    add(RectangleHitbox());
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawRect(size.toRect(), _paint);
  }
}
