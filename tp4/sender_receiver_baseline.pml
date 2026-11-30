mtype = { REQ, ACK };

typedef Msg {
    byte a[2];
    mtype tp;
};

chan toR = [1] of { Msg };
chan toS = [1] of { Msg };

proctype Sender()
{
    byte sent = 0;
    byte seq;
    Msg m;
    Msg ack;

    do
    :: sent < 5 ->
        seq = sent;
        m.a[0] = seq;
        m.a[1] = _pid;
        m.tp = REQ;
        toR ! m;
        printf("Sender: send REQ for data %d\n", m.a[0]);

        do
        :: toS ? ack ->
            if
            :: ack.tp == ACK && ack.a[0] == seq ->
                printf("Sender: receive ACK for data %d\n", ack.a[0]);
                sent++;
                break
            :: else ->
                printf("Sender: receive unexpected message\n")
            fi
        od
    :: else -> break
    od
}

proctype Receiver()
{
    byte received = 0;
    Msg m;
    Msg ack;

    do
    :: received < 5 ->
        toR ? m;
        printf("Receiver: receive REQ for data %d\n", m.a[0]);

        ack.a[0] = m.a[0];
        ack.a[1] = _pid;
        ack.tp = ACK;
        toS ! ack;
        printf("Receiver: send ACK for data %d\n", ack.a[0]);
    
        received++
    :: else -> break
    od
}

init
{
    run Sender();
    run Receiver();
}