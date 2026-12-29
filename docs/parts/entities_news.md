# entities_news

Who got a part, lost it, or has another value in it than the last time somebody looked:

    let news = games.PartsNews.new<Health>()
    news.look(w.healths)                                             // once for each picture, where it is needed
    for e in news.changed { redraw_bar(e) }
    for e in news.added { appear(e) }
    for e in news.removed { vanish(e) }

It keeps a copy and compares all of them, so nothing has to be told when something is changed, and only who looks pays for it.


```blood
pub struct PartsNews<T: std.Copy + std.Eq> {
    pub added: Vec<Entity>
    pub removed: Vec<Entity>
    pub changed: Vec<Entity>
}
```

```blood
pub fn PartsNews.new<T: std.Copy + std.Eq>() -> PartsNews<T>
```

```blood
pub fn PartsNews.look<T: std.Copy + std.Eq>(mut n: PartsNews<T>, now: Parts<T>)
```

In [`games/entities_news.blood`](../../games/entities_news.blood).
