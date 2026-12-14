#Requires AutoHotkey v2.0

; Obtiene la carpeta donde está este script
carpeta := A_ScriptDir

; Recorre todos los archivos .ahk en esa carpeta (sin entrar en subcarpetas)
Loop Files, carpeta "\*.ahk"
{
    ; Compara el archivo actual con el nombre de este script para no ejecutarse a sí mismo
    if (A_LoopFileName != A_ScriptName)
    {
        ; Ejecuta el otro script
        Run A_LoopFileFullPath
    }
}

; Espera un momento (opcional, para dar tiempo a que se abran los otros)
Sleep 500

; Cierra este script maestro
ExitApp