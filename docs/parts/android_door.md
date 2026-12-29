# android_door

How a game begins on Android, and what Android's own thread tells it. `phone/android.sh` writes the few lines that call this; a game does not.

The app is Android's own `NativeActivity`, so there is no Java in it. `android_begin` is for a game that is the whole app. A game inside a view of an
app gives `android_run`, `android_surface` and `android_touch` what that app hears.


Starts the thread that runs a game. `play` is a function of C that gets the number of the box.

```blood
pub fn android_run(box: u64, play: u64) -> bool needs { Os, std.Unsafe }
```

Answers for Android's `uname`, which Blood asks for the processor. An emulator that translates a phone's programs names its own there, and Blood then waits with a system call that this one does not have, as soon as more than one core works. The program itself was made for this processor, so that is what is said.

```blood
pub fn android_system(at: u64) -> i32 needs { OsAndroid, std.Unsafe }
```

The game's thread. When the game stops on a fault, the reason goes to the log and the app closes, instead of staying there without moving.

```blood
pub fn android_on_body(box: u64) -> u64
```

The page of the whole app opens. `activity` is what `ANativeActivity_onCreate` was given.

```blood
pub fn android_begin(activity: u64, play: u64) needs { Os, std.Unsafe }
```

```blood
pub fn android_on_log(end: u64) -> u64
```

A Java surface that a view of an app has now, or 0 when it is taken away. Comes back when the game no longer draws into the one before.

```blood
pub fn android_surface(box: u64, env: u64, surface: u64) needs { Os }
```

```blood
pub fn android_on_window(activity: u64, window: u64)
```

```blood
pub fn android_on_window_end(activity: u64, window: u64)
```

```blood
pub fn android_on_front(activity: u64)
```

```blood
pub fn android_on_back(activity: u64)
```

```blood
pub fn android_on_end(activity: u64)
```

Only the game is on the screen. The bars come back for a moment when somebody wipes in from an edge.

```blood
pub fn android_on_focus(activity: u64, has: i32)
```

```blood
pub fn android_on_turned(activity: u64)
```

A few questions to Java. A method that does not exist, or that is asked of nothing, answers 0.

```blood
pub struct AndroidJava { env: u64 }
```

```blood
pub fn AndroidJava.f(j: AndroidJava, n: u64) -> u64 needs { std.Unsafe }
```

```blood
pub fn AndroidJava.begin(j: AndroidJava) needs { OsAndroid, std.Unsafe }
```

```blood
pub fn AndroidJava.end(j: AndroidJava) needs { OsAndroid, std.Unsafe }
```

After a call that failed, Java refuses all others until this is asked.

```blood
pub fn AndroidJava.calm(j: AndroidJava) -> bool needs { OsAndroid, std.Unsafe }
```

```blood
pub fn AndroidJava.method(j: AndroidJava, o: u64, name: std.ffi.CStr, types: std.ffi.CStr) -> u64 needs { OsAndroid, std.Unsafe }
```

```blood
pub fn AndroidJava.object(j: AndroidJava, o: u64, name: std.ffi.CStr, types: std.ffi.CStr) -> u64 needs { OsAndroid, std.Unsafe }
```

```blood
pub fn AndroidJava.int(j: AndroidJava, o: u64, name: std.ffi.CStr) -> f32 needs { OsAndroid, std.Unsafe }
```

```blood
pub fn AndroidJava.none(j: AndroidJava, o: u64, name: std.ffi.CStr, types: std.ffi.CStr, with: [u64]) needs { OsAndroid, std.Unsafe }
```

The view that holds the whole page.

```blood
pub fn AndroidJava.decor(j: AndroidJava, activity: u64) -> u64 needs { OsAndroid, std.Unsafe }
```

Fingers, keys and game pads come through a queue, on the phone's own thread.

```blood
pub fn android_on_queue(activity: u64, queue: u64)
```

```blood
pub fn android_on_queue_end(activity: u64, queue: u64)
```

```blood
pub fn android_on_input(fd: i32, what: i32, with: u64) -> i32
```

Fingers on a view of an app: `event` is Java's own MotionEvent.

```blood
pub fn android_touch(box: u64, env: u64, event: u64) needs { Os, std.Unsafe }
```

In [`games/android_door.blood`](../../games/android_door.blood).
