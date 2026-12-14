; ============================================================
;  Escáner Nanis  (AutoHotkey v2)
;  Se queda escuchando en segundo plano. Cuando el escáner lee
;  una etiqueta, abre el inventario de Nanis y muestra en grande
;  las tallas disponibles de ese producto.
;
;  Para usarlo: doble clic a este archivo. Aparece una "H" verde
;  junto al reloj. Para apagarlo: clic derecho a la "H" > Exit.
; ============================================================
#Requires AutoHotkey v2.0
#SingleInstance Force
SetTitleMatchMode 2

PAGINA := "https://agustingciro-ops.github.io/Inventario-Nanis/"
TITULO := "Inventario Nanis"   ; título de la pestaña del inventario

A_IconTip := "Escáner Nanis: escuchando"
TrayTip "Listo. Acerca una etiqueta al escáner.", "Escáner Nanis", 1

global buf := "", ultimo := 0, rapidos := 0, ignorar := false

ih := InputHook("V")           ; V = no bloquea nada, solo escucha
ih.KeyOpt("{Enter}{NumpadEnter}{Tab}", "N")
ih.OnChar := AlEscribir
ih.OnKeyDown := AlTecla
ih.Start()

AlEscribir(ih, ch) {
    if (ch = "`r" || ch = "`n" || ch = "`t")
        return
    Agregar(ch)
}

AlTecla(ih, vk, sc) {
    Agregar(" ")               ; un salto de línea dentro de la etiqueta cuenta como espacio
}

; El escáner escribe muchísimo más rápido que una persona:
; se junta todo lo que llega en ráfaga y, tras una pausa corta, se revisa.
Agregar(ch) {
    global buf, ultimo, rapidos, ignorar
    if ignorar
        return
    ahora := A_TickCount
    if (ahora - ultimo > 120) {
        buf := "", rapidos := 0
    } else {
        rapidos += 1
    }
    ultimo := ahora
    buf .= ch
    SetTimer Revisar, -200
}

Revisar() {
    global buf, rapidos, ignorar
    texto := Trim(RegExReplace(buf, "\s+", " "))
    n := StrLen(buf)
    esEscaner := (StrLen(texto) >= 3 && rapidos >= n * 0.6)
    buf := "", rapidos := 0
    if (StrLen(texto) >= 3)
        Aviso((esEscaner ? "Escáner: " : "Teclado (no se busca): ") texto)
    if !esEscaner
        return
    if WinActive(TITULO)       ; la página ya está al frente: ella misma lo muestra
        return
    url := PAGINA "#codigo=" CodificarURL(texto)
    if WinExist(TITULO) {      ; la página ya está abierta: se trae al frente y se cambia el producto
        WinActivate
        if !WinWaitActive(TITULO, , 2)
            return Run(url)
        Sleep 150
        ignorar := true
        Send "^l"
        Sleep 80
        SendText url
        Send "{Delete}{Enter}"
        Sleep 100
        ignorar := false
    } else {
        Run url                ; no está abierta: se abre en el navegador
    }
}

Aviso(t) {
    ToolTip t
    SetTimer () => ToolTip(), -4000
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
