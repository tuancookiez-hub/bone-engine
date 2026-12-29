# mood

What a guard does next: moods that change with the news, as a table that a game steps through. For longer plans see `games/plan.blood`.

    @derive(Copy, Eq) enum Mind { Idle, Chase, Search }
    @derive(Copy, Eq) enum News { Sees, Lost, Tired }

    let rules: games.Moods<Mind, News> = games.Moods.new()                       // one for all guards
    rules.when(.Idle, .Sees, .Chase)
    rules.when(.Chase, .Lost, .Search)
    rules.always(.Tired, .Idle)                                                  // from any other mood
    rules.after(.Search, 5.0, .Idle)                                             // by itself, after five seconds

    let mood = games.Mood.new(Mind.Idle)                                         // one for each guard; Copy, so it fits into `games.Parts`
    mood.step(rules, step)
    if sees { mood.hear(rules, .Sees) }
    if mood.entered(.Chase) { shout() }
    match mood.now { .Idle => ..., .Chase => ..., .Search => ... }

A change counts at the next `step`, so all that is asked in between fits together.


```blood
pub struct Moods<S: std.Copy + std.Eq, N: std.Copy + std.Eq> {, N>> }
```

```blood
pub fn Moods.new<S: std.Copy + std.Eq, N: std.Copy + std.Eq>() -> Moods<S, N>
```

In this mood, this news leads to that one. The rule that was given first counts.

```blood
pub fn Moods.when<S: std.Copy + std.Eq, N: std.Copy + std.Eq>(mut m: Moods<S, N>, from: S, news: N, to: S)
```

The same from every mood but the one it leads to.

```blood
pub fn Moods.always<S: std.Copy + std.Eq, N: std.Copy + std.Eq>(mut m: Moods<S, N>, news: N, to: S)
```

This mood lasts so many seconds, unless something happens before.

```blood
pub fn Moods.after<S: std.Copy + std.Eq, N: std.Copy + std.Eq>(mut m: Moods<S, N>, from: S, secs: f32, to: S)
```

```blood
pub struct Mood<S: std.Copy + std.Eq> {
    pub now: S
    pub before: S
    /// Seconds in this mood.
    pub time: f32 = 0.0
}
```

```blood
pub fn Mood.new<S: std.Copy + std.Eq>(first: S) -> Mood<S>
```

Time goes on. Once for each step of the game, before anything is asked.

```blood
pub fn Mood.step<S: std.Copy + std.Eq, N: std.Copy + std.Eq>(mut m: Mood<S>, rules: Moods<S, N>, seconds: f32)
```

Tells the news. True when a rule was waiting for it.

```blood
pub fn Mood.hear<S: std.Copy + std.Eq, N: std.Copy + std.Eq>(mut m: Mood<S>, rules: Moods<S, N>, news: N) -> bool
```

Changes without a rule.

```blood
pub fn Mood.go<S: std.Copy + std.Eq>(mut m: Mood<S>, to: S)
```

True during the first step in a mood.

```blood
pub fn Mood.entered<S: std.Copy + std.Eq>(m: Mood<S>, which: S) -> bool
```

True during the first step after a mood.

```blood
pub fn Mood.left<S: std.Copy + std.Eq>(m: Mood<S>, which: S) -> bool
```

In [`games/mood.blood`](../../games/mood.blood).
