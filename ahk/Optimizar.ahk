#Requires AutoHotkey v2.0
#SingleInstance Force

; ========== CONFIGURACIÓN ==========
Sleep 10000  ; Espera 10 segundos a que el sistema arranque
carpetaLogs := A_ScriptDir "\logs-clean"
diasRetencion := 30  ; Días que se conservan los logs
; ===================================

; Crear la carpeta de logs si no existe
if !DirExist(carpetaLogs)
    DirCreate(carpetaLogs)

; --- Borrar logs con más de un mes ---
BorrarLogsViejos()

; --- Preparar el archivo de log del día ---
fechaHoy := FormatTime(, "yyyy-MM-dd")
archivoLog := carpetaLogs "\clean_" fechaHoy ".log"

; Función para escribir en el log
EscribirLog("=== Inicio de limpieza: " FormatTime(, "yyyy-MM-dd HH:mm:ss") " ===")

; 1. Limpiar temporales del usuario (Borrar carpeta y recrearla)
try {
    if DirExist(A_Temp) {
        ; /s borra subcarpetas, /q no pide confirmación
        RunWait A_ComSpec ' /c rd /s /q "' A_Temp '"',, "Hide"
        DirCreate A_Temp
        EscribirLog("OK: Carpeta temporal del usuario borrada y recreada.")
    }
} catch {
    EscribirLog("AVISO: No se pudo reiniciar la carpeta temporal del usuario.")
}

; 2. Limpiar temporales de Windows (Borrar carpeta y recrearla)
try {
    if DirExist("C:\Windows\Temp") {
        RunWait A_ComSpec ' /c rd /s /q "C:\Windows\Temp"',, "Hide"
        DirCreate "C:\Windows\Temp"
        EscribirLog("OK: Carpeta temporal de Windows borrada y recreada.")
    }
} catch {
    EscribirLog("AVISO: Sin permisos para reiniciar C:\Windows\Temp.")
}

; 3. Vaciar caché DNS
try {
    RunWait A_ComSpec " /c ipconfig /flushdns",, "Hide"
    EscribirLog("OK: Caché DNS vaciada.")
} catch {
    EscribirLog("ERROR: No se pudo vaciar la caché DNS.")
}

; 4. Vaciar papelera (opcional, descomenta si lo quieres)
; try {
;     RunWait "PowerShell.exe -Command Clear-RecycleBin -Force",, "Hide"
;     EscribirLog("OK: Papelera vaciada.")
; } catch {
;     EscribirLog("AVISO: No se pudo vaciar la papelera.")
; }

EscribirLog("=== Fin de limpieza: " FormatTime(, "yyyy-MM-dd HH:mm:ss") " ===")
EscribirLog("")  ; Línea en blanco de separación

ExitApp

; ========== FUNCIONES ==========

; Escribe una línea en el archivo de log del día
EscribirLog(texto) {
    global archivoLog
    try {
        FileAppend(texto "`n", archivoLog, "UTF-8")
    }
}

; Borra los logs con más de "diasRetencion" días
BorrarLogsViejos() {
    global carpetaLogs, diasRetencion
    ahora := A_Now
    Loop Files, carpetaLogs "\*.log"
    {
        ; Obtener la fecha de modificación del archivo
        fechaMod := A_LoopFileTimeModified
        ; Calcular diferencia en días
        diferencia := DateDiff(ahora, fechaMod, "Days")
        if (diferencia > diasRetencion) {
            try {
                FileDelete A_LoopFileFullPath
            }
        }
    }
}