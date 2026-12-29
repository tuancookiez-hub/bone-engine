# net_line

The line to one other computer: which packets arrived, what has to be sent again, and messages in their order. Only calculates, `games/net.blood` does the sending.

A packet carries several messages. Each packet tells which ones of the other side have come. Quick messages are sent once: they come soon or never. Safe ones are sent until the other side has
them, and come out in the order they went in; long ones are cut into pieces. Nothing that comes in is believed before its length was checked.


The longest safe message, and the longest quick one.

```blood
pub const NET_MOST: u64
```

```blood
pub const NET_QUICK_MOST: u64
```

In [`games/net_line.blood`](../../games/net_line.blood).
