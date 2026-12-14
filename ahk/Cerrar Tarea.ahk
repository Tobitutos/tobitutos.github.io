#Requires AutoHotkey v2.0
^!k::
{
    pid := WinGetPID("A")
    if (pid) {
        try Run('taskkill /PID ' . pid . ' /F', "", "Hide")
    }
}