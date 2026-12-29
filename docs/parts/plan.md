# plan

Plans for longer things (behaviour trees): what to try first, what to do one after the other. A plan is data, one for all who have it; the game does the single steps itself.

    @derive(Copy, Eq) enum Do { Hungry, SeesFood, GoToFood, Eat, Wander }

    let plan: games.Plan<Do> = games.Plan.new()
    plan.first()                                   // tries one after the other until one does not fail
        plan.all()                                 // does all in order, and fails with the first that fails
            plan.act(.Hungry)
            plan.act(.SeesFood)
            plan.act(.GoToFood)
            plan.act(.Eat)
        plan.end()
        plan.act(.Wander)
    plan.end()

    let mind = games.Mind.new()                    // one for each animal; Copy
    mind.step(clock.size)
    while mind.next(plan) is .Some(what) {         // the plan asks for one thing after the other
        mind.answer(match what {
            .Hungry => games.done(a.food < 0.3f32)            // a question: done or failed
            .GoToFood => if there { .Done } else { go(); .Busy }
            ...
        })
    }

`.Busy` ends the round: it goes on there next time, unless something further up in a `first` works now. Every round begins at the top, so urgent things come first.

An `all` that is busy goes on with that very thing: the questions before it are not asked again. Let the thing itself fail when it no longer makes sense.

Also: `plan.wait(2.0)`, `plan.rest(5.0)` in front of something that may only begin every five seconds, `plan.not()` in front of something turns done and failed around, `plan.again(3)` does the next
thing three times, 0 for ever, `plan.any()` like `first` in an order that changes.


```blood
pub enum Answer { Done, Failed, Busy }
```

An answer to a question.

```blood
pub fn done(yes: bool) -> Answer
```

```blood
pub struct Plan<A: std.Copy> {}
```

What one animal remembers of a plan: up to 24 places in it, and 12 levels.

```blood
pub struct Mind {
}
```

```blood
pub fn Plan.new<A: std.Copy>() -> Plan<A>
```

```blood
pub fn Plan.first<A: std.Copy>(mut p: Plan<A>)
```

```blood
pub fn Plan.all<A: std.Copy>(mut p: Plan<A>)
```

```blood
pub fn Plan.any<A: std.Copy>(mut p: Plan<A>)
```

The end of `first`, `all` or `any`.

```blood
pub fn Plan.end<A: std.Copy>(mut p: Plan<A>)
```

Something that the game does or answers.

```blood
pub fn Plan.act<A: std.Copy>(mut p: Plan<A>, what: A)
```

```blood
pub fn Plan.wait<A: std.Copy>(mut p: Plan<A>, secs: f32)
```

The next thing fails unless so many seconds have gone by since it was over.

```blood
pub fn Plan.rest<A: std.Copy>(mut p: Plan<A>, secs: f32)
```

```blood
pub fn Plan.not<A: std.Copy>(mut p: Plan<A>)
```

```blood
pub fn Plan.again<A: std.Copy>(mut p: Plan<A>, times: u32)
```

`dice`: another number for each, so that not all choose the same in `any`.

```blood
pub fn Mind.new(dice: u32 = 1) -> Mind
```

Time goes on, and the next round begins.

```blood
pub fn Mind.step(mut m: Mind, seconds: f32)
```

Forgets what it was at.

```blood
pub fn Mind.forget(mut m: Mind)
```

```blood
pub fn Mind.answer(mut m: Mind, a: Answer)
```

The next thing that the plan wants to have done or answered in this round. None when the round is over.

```blood
pub fn Mind.next<A: std.Copy>(mut m: Mind, plan: Plan<A>) -> Option<A>
```

In [`games/plan.blood`](../../games/plan.blood).
