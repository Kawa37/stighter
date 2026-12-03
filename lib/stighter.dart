import 'dart:async';

import 'package:flame/input.dart';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:stighter/components/player.dart';
import 'package:stighter/components/level.dart';

class Stighter extends FlameGame
    with HasKeyboardHandlerComponents, DragCallbacks {
  @override
  Color backgroundColor() => const Color(0xFF211F30);

  late final CameraComponent cam;
  Player player = Player();
  late JoystickComponent joystick;
  bool showJoystick = true;

  @override
  FutureOr<void> onLoad() async {
    final myWorld = Level(levelName: 'level-01', player: player);
    //into cache
    await images.loadAllImages();
    cam = CameraComponent.withFixedResolution(
      width: 640,
      height: 360,
      world: myWorld,
    );
    cam.viewfinder.anchor = Anchor.topLeft;

    addAll([cam, myWorld]);
    if (showJoystick) addJoystick();
    if (showJoystick) addButtons();

    return super.onLoad();
  }

  @override
  void update(double dt) {
    if (showJoystick) updateJoystick();
    super.update(dt);
  }

  void addJoystick() {
    joystick = JoystickComponent(
      knob: SpriteComponent(sprite: Sprite(images.fromCache('HUD/knob.png'))),
      background: SpriteComponent(
        sprite: Sprite(images.fromCache('HUD/Joystick.png')),
      ),
      position: Vector2(32, 328),
      anchor: Anchor.bottomLeft,
    );
    // add(joystick);
    cam.viewport.add(joystick);
  }

  void addButtons() {
    // Make one purple circle that acts as the jump button.
    final jumpButton = HudButtonComponent(
      button: CircleComponent(
        radius: 26,
        paint: Paint()..color = const Color.fromARGB(255, 255, 255, 255),
      ),
      // Put the circle 32 pixels from the viewport's bottom-right corner.
      position: Vector2(608, 328),
      anchor: Anchor.bottomRight,
      // Set the same jump flag that the keyboard controls use.
      onPressed: () {
        if (player.isOnGround) player.hasJumped = true;
      },
    );
    // Keep the circle fixed on screen rather than inside the level.
    cam.viewport.add(jumpButton);
  }

  void updateJoystick() {
    switch (joystick.direction) {
      case JoystickDirection.left:
      case JoystickDirection.upLeft:
      case JoystickDirection.downLeft:
        player.horizontalMovement = -1;
        break;
      case JoystickDirection.right:
      case JoystickDirection.upRight:
      case JoystickDirection.downRight:
        player.horizontalMovement = 1;
        break;
      // case JoystickDirection.up: player.hasJumped = true; break;
      default:
        player.horizontalMovement = 0;
        break;
    }
  }
}
