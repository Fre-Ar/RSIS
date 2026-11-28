mtype = { REQ, ACK };

typedef Msg {
    byte  a[2];
    mtype tp;
};

chan toR = [1] of { Msg };

proctype Sender()
{
    Msg m;
    byte seq = 0;

    m.a[0] = seq; m.a[1] = _pid; m.tp = REQ;
    toR ! m;
}

proctype Receiver()
{
    Msg m;

    toR ? m;
}

init
{
    run Sender();
    run Receiver();
}
