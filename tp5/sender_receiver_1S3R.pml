mtype = { REQ, ACK, SENDER, RECEIVER};

typedef Msg {
    byte  a[2];
    mtype tp;
};

chan toR = [1] of { Msg };
chan toS = [1] of { Msg };

mtype turn = SENDER;

byte last_id= 255;
bool fresh_rcv = false;

proctype Sender()
{
    Msg m1;
    Msg m2;
    byte cnt = 0;

    do
    :: cnt < 10 -> turn = SENDER;
        m1.a[0] = cnt; m1.a[1] = _pid; m1.tp = REQ;
        toR ! m1;
        fresh_rcv = false;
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
    :: toR ? m1 -> turn = RECEIVER;
        if
        :: m1.tp == REQ -> 
            m2.a[0] = m1.a[0]; m2.a[1] = id; m2.tp = ACK;
            last_id = id;
            fresh_rcv = true;
            toS ! m2;
            printf("Receiver-%d: send ACK seq=%d\n", id, m2.a[0]);
        fi
    od
}

init
{
    run Sender();
    run Receiver(0);
    run Receiver(1);
    run Receiver(2);
}
//Q1: verify with LTL that it never happen that the same receiver consumes twice in a row.
ltl Q1 {
    [](((last_id == 0 && fresh_rcv) -> (!(last_id == 0 && fresh_rcv) W ((last_id == 1 && fresh_rcv) || (last_id == 2 && fresh_rcv)))) &&
       ((last_id == 1 && fresh_rcv) -> (!(last_id == 1 && fresh_rcv) W ((last_id == 0 && fresh_rcv) || (last_id == 2 && fresh_rcv)))) &&
       ((last_id == 2 && fresh_rcv) -> (!(last_id == 2 && fresh_rcv) W ((last_id == 0 && fresh_rcv) || (last_id == 1 && fresh_rcv)))))
}

