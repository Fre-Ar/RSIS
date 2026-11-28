bool pending[3];
byte completed = 0;
proctype Scheduler()


{
    do
    :: completed < 3 ->
        if
        :: pending[0] ->
            pending[0] = false;
            completed++;
            printf("MAP\n")
        :: else ->
            if
            :: pending[1] ->
                pending[1] = false;
                completed++;
                printf("SENSOR\n")
            :: pending[2] ->
                pending[2] = false;
                completed++;
                printf("DIAG\n")
            fi
        fi
    :: else -> break
    od
}
init
{
    pending[0] = true; /* MAP task */
    pending[1] = true; /* SENSOR task */
    pending[2] = true; /* DIAG task */
    
    run Scheduler()
}