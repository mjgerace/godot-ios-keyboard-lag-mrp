# Godot iOS Virtual Keyboard Lag MRP

Minimal 3-file GDScript reproduction project (`project.godot`, `main.tscn`, `main.gd`) for two iOS virtual keyboard bugs in Godot 4.7.2:

1. Virtual keyboard slide-up / slide-down animation stutter caused by synchronous `becomeFirstResponder` / `resignFirstResponder` inside `-[GDTView drawView]` (`CADisplayLink`), main-thread `CADisplayLink` / `CFRunLoopRunInMode` / Metal contention during the animation, and duplicate `LineEdit` `virtual_keyboard_show()` calls resetting `keyboardType` mid-slide.
2. `DisplayServer.virtual_keyboard_get_height()` reporting ~350–425 ms late because `GDTViewController` only observes `UIKeyboardDidShowNotification` / `UIKeyboardDidHideNotification` instead of `WillShow` / `WillHide`.

Export to iOS (Release build, no Xcode debugger attached) and tap either `LineEdit`, then tap **Dismiss keyboard**.
