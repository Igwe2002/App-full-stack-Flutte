import 'dart:async';

class SessionEvents {
  SessionEvents._();

  static final StreamController<void> _controller = StreamController<void>.broadcast();

  static Stream<void> get onSessionExpired => _controller.stream;

  static void notifySessionExpired() => _controller.add(null);
}