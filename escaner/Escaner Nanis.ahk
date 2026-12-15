; ============================================================
;  Escáner Nanis  (AutoHotkey v2)
;  Se queda escuchando en segundo plano. Cuando el escáner lee
;  una etiqueta, abre el inventario de Nanis y muestra en grande
;  las tallas disponibles de ese producto. Lo leído NO se escribe
;  en ninguna otra ventana.
;
;  Requisito: el escáner tiene que enviar el prefijo "~" antes de
;  cada lectura (se configura una sola vez con el manual).
;
;  Para usarlo: doble clic a este archivo. Aparece una "H" verde
;  junto al reloj. Para apagarlo: clic derecho a la "H" > Exit.
; ============================================================
#Requires AutoHotkey v2.0
#SingleInstance Force
SetTitleMatchMode 2

; Programas como TikTok LIVE Studio corren "como administrador" y Windows no deja
; que un programa normal escuche el teclado cuando ellos están al frente.
; Por eso el escáner se inicia también como administrador.
if !A_IsAdmin {
    try Run '*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"'
    ExitApp
}

PAGINA := "https://agustingciro-ops.github.io/Inventario-Nanis/"
TITULO := "Inventario Nanis"   ; título de la pestaña del inventario

A_IconTip := "Escáner Nanis: escuchando"
TrayTip "Listo. Acerca una etiqueta al escáner.", "Escáner Nanis", 1

; El escáner manda "~" (Shift + la tecla de la izquierda del 1) antes de cada
; lectura. Se usa la tecla física para que funcione con teclado en inglés o en español.
+SC029:: {
    ; Sin la opción V: todo lo que llega hasta el Enter queda atrapado aquí
    ; y no se escribe en el escritorio, el chat, Excel ni ninguna otra ventana.
    ih := InputHook("T3 L150", "{Enter}{NumpadEnter}{Tab}")
    ih.Start()
    ih.Wait()
    texto := Trim(RegExReplace(ih.Input, "\s+", " "))
    if (texto != "")
        MostrarProducto(texto)
}

MostrarProducto(texto) {
    url := PAGINA "#codigo=" CodificarURL(texto)
    if WinExist(TITULO) {      ; la página ya está abierta: se trae al frente y se cambia el producto
        WinActivate
        if !WinWaitActive(TITULO, , 2) {
            Run url
            return
        }
        Sleep 120
        Send "^l"
        Sleep 80
        SendText url
        Send "{Delete}{Enter}"
    } else {
        Run url                ; no está abierta: se abre en el navegador
    }
}

CodificarURL(s) {
    out := ""
    b := Buffer(StrPut(s, "UTF-8"))
    StrPut(s, b, "UTF-8")
    loop b.Size - 1 {
        c := NumGet(b, A_Index - 1, "UChar")
        if (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c = 45 || c = 46 || c = 95
            out .= Chr(c)
        else
            out .= Format("%{:02X}", c)
    }
    return out
}
