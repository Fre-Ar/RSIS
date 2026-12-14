mtype = { REQ, ACK, SENDER, RECEIVER };

typedef Msg { byte a[2]; mtype tp; };

chan toR = [1] of { Msg };
chan toS = [1] of { Msg };

mtype turn = SENDER;
byte last_id = 255;  
bool duplicated = false;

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
    Msg m1; Msg m2;
    do
    :: atomic {
            (id != last_id && len(toR) > 0) ->
            toR ? m1;
            if
            // should never fire, sanity check
            :: (id == last_id) -> duplicated = true   
            :: else -> skip
            fi;
            last_id = id;
            turn = RECEIVER
       };
        if
        :: m1.tp == REQ ->
            m2.a[0] = m1.a[0]; m2.a[1] = id; m2.tp = ACK;
            toS ! m2;
            printf("Receiver-%d: send ACK seq=%d\n", id, m2.a[0]);
        fi
    od
}

init { run Sender(); run Receiver(0); run Receiver(1); run Receiver(2); }

ltl Q1 { [] !duplicated }

ltl Q3 {[]<>(last_id == 0 && turn == RECEIVER) && []<>(last_id == 1 && turn == RECEIVER) && []<>(last_id == 2 && turn == RECEIVER) }