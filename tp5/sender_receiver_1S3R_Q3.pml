mtype = { REQ, ACK, SENDER, RECEIVER };

typedef Msg { byte a[2]; mtype tp; };

chan toR = [1] of { Msg };
chan toS = [1] of { Msg };

mtype turn = SENDER;
byte last_id = 255;

proctype Sender()
{
    Msg m1; Msg m2; byte cnt = 0;
    do
    :: cnt < 10 -> turn = SENDER;
        m1.a[0] = cnt; m1.a[1] = _pid; m1.tp = REQ;
        toR ! m1;
        printf("Sender: send REQ seq=%d\n", m1.a[0]);
        toS ? m2;
        if
        :: m2.tp == ACK && m2.a[0] == cnt -> cnt++;
        fi
    :: else -> cnt = 0;
    od
}

proctype Receiver(byte id)
{
    Msg m1;
    Msg m2;

    do
    :: (id != last_id) -> toR ? m1 -> last_id = id; turn = RECEIVER;
        if
        :: m1.tp == REQ ->
            m2.a[0] = m1.a[0]; m2.a[1] = id; m2.tp = ACK;
            toS ! m2;
            printf("Receiver-%d: send ACK seq=%d\n", id, m2.a[0]);
        fi
    od
}

init { run Sender(); run Receiver(0); run Receiver(1); run Receiver(2); }

#define r (turn == RECEIVER)
#define s (turn == SENDER)
#define rep(k) ((r && last_id == k) -> (r W (s W (r && last_id != k))))

ltl Q1 {[] (rep(0) && rep(1) && rep(2))}

ltl Q3 {[]<>(last_id == 0 && r) && []<>(last_id == 1 && r) && []<>(last_id == 2 && r) }