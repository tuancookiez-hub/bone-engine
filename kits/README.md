# Kits

A kit is an extra that a game adds only when it wants it. What a game does not add is not in its app, in size or in rights.

| Kit | What it does | State |
|---|---|---|
| [shop](shop/shop.blood) | Buying in the App Store and in Google Play | Compiled for both phones, no purchase made yet |
| [scores](scores/scores.blood) | Lists of the best and achievements, with Game Center and Google Play Games | Compiled for both phones, nothing sent yet |

What will come, and why it is no part of the engine itself: [docs/CORE-AND-KITS.md](../docs/CORE-AND-KITS.md).

## Adding one

In the game's `package.blood`:

    deps: [
        Dep { name: "games", source: .Path { path: "../../games" }, allow_ffi: true }
        Dep { name: "shop", source: .Path { path: "../../kits/shop" }, allow_ffi: true }
    ]

Then call it in the game's loop: see [examples/shop](../examples/shop/main.blood) and [examples/scores](../examples/scores/main.blood). `phone/android.sh`, `phone/iphone.sh` and `phone/store.sh` find the kits of a game by themselves.

## Making one

A kit is a folder with an ordinary Blood package. It may lie in a repository of its own.

    kits/mykit/
        package.blood      name "mykit", `ffi: Ffi {}`, and `games` as its only need
        mykit.blood        namespace mykit
        kit.json           only when it needs something from a phone

1. Use what `games` makes public, and nothing else. Keep your state in a struct of your own that the game holds.
2. Blood cannot keep functions for later, so a kit never hooks itself in: give it a `next(mut g)` that the game calls once for each picture and that gives back what has happened.
3. Say in the file's first lines how it is used, with a short sample, and what it does on a PC.
4. For what only a phone has, call Android's Java through [games/java.blood](../games/java.blood) and the iPhone's Objective-C through [games/objc.blood](../games/objc.blood). Both also hear listeners. A kit needs no
   native code of its own.

`kit.json`, all of it optional:

    {
        "classes": ["ears"],                              for Java.ear and Java.on_page
        "permissions": ["android.permission.INTERNET"],
        "libs": "android",                                a folder with lock.txt and keep.pro: Java libraries, by checksum and address, and what must stay in them
        "facts": { "com.google.android.gms.games.APP_ID": "play_games" },     Android's manifest gets this name with what the game's app.json says for "play_games"
        "frameworks": ["StoreKit"],                       of the iPhone
        "rights": { "com.apple.developer.game-center": true }                 what the iPhone app is signed with. Switch it on for the app at Apple too
    }
