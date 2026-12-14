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

global buf := "", ultimo := 0, suma := 0, pasos := 0, finEnter := false, ignorar := false
REGISTRO := A_ScriptDir "\escaner-registro.txt"

ih := InputHook("V")           ; V = no bloquea nada, solo escucha
ih.KeyOpt("{Enter}{NumpadEnter}{Tab}", "N")
ih.OnChar := AlEscribir
ih.OnKeyDown := AlTecla
ih.Start()

AlEscribir(ih, ch) {
    if (ch = "`r" || ch = "`n" || ch = "`t")
        return
    Agregar(ch, false)
}

AlTecla(ih, vk, sc) {
    Agregar(" ", true)         ; Enter: fin de la lectura (o salto de línea dentro de la etiqueta)
}

; Reloj de alta precisión, en milisegundos
Ms() {
    static f := 0
    if !f
        DllCall("QueryPerformanceFrequency", "Int64*", &f)
    c := 0
    DllCall("QueryPerformanceCounter", "Int64*", &c)
    return c * 1000 / f
}

; El escáner escribe muchísimo más rápido que una persona y termina con Enter.
; Cuenta como lectura si termina en Enter y, en promedio, las letras llegan
; a menos de 50 ms una de otra (una persona no puede escribir tan rápido).
Agregar(ch, esEnter) {
    global buf, ultimo, suma, pasos, finEnter, ignorar
    if ignorar
        return
    ahora := Ms()
    pausa := ahora - ultimo
    ultimo := ahora
    if (pausa > 150) {
        buf := "", suma := 0, pasos := 0
    } else {
        suma += pausa, pasos += 1
    }
    buf .= ch
    finEnter := esEnter
    SetTimer Revisar, -150
}

Revisar() {
    global buf, suma, pasos, finEnter, ignorar, REGISTRO
    texto := Trim(RegExReplace(buf, "\s+", " "))
    prom := pasos ? suma / pasos : 999
    esEscaner := (finEnter && StrLen(texto) >= 3 && prom <= 50)
    buf := "", suma := 0, pasos := 0
    if (finEnter && StrLen(texto) >= 3) {
        try FileAppend FormatTime(, "yyyy-MM-dd HH:mm:ss") " | promedio " Round(prom) " ms | "
            . (esEscaner ? "ESCÁNER: " texto : "teclado (" StrLen(texto) " letras)") "`n", REGISTRO, "UTF-8"
    }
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
