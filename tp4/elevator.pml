bool button_pressed = false;
byte assigned_elevator = 0; /* 0 means not yet assigned */
proctype User()
{
 button_pressed = true;
 printf("User presses the button\n")
}
proctype Elevator(byte id)
{
 button_pressed; /* wait for the user */
 atomic {
    if
    :: assigned_elevator == 0 ->
    assigned_elevator = id;
    printf("Elevator %d moving and serving the request\n", id)
    :: else ->
    printf("Elevator %d is not selected\n", id)
    fi
 }
}
init
{
 run Elevator(1);
 run Elevator(2);
 run User()
}