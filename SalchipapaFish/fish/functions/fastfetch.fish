# fastfetch con el protocolo de imagen correcto segun el terminal (si no, 'auto' sale pixelado
# dentro de herdr). Asi el fetch del arranque Y el manual salen nitidos.
#   - herdr (se abre en kitty): protocolo de kitty, que herdr deja pasar.
#   - foot: sixel (foot no soporta el protocolo de kitty).
#   - kitty/ghostty: el de la config (kitty-icat: 'kitten icat' anima el GIF).
# Ademas adapta la imagen al tamaño de la terminal: la achica si la ventana es estrecha o baja
# (p. ej. en mosaico con otras) y la quita si no cabe junto al texto.
function fastfetch --wraps fastfetch --description 'fastfetch con protocolo de imagen por terminal'
    # Colores del tema de Salchipapa-Shell (si hay): opciones como --color-keys, una por línea
    set -l theme_args
    test -f ~/.local/state/salchipapa-shell/fastfetch-args
    and set theme_args (string match -v '' < ~/.local/state/salchipapa-shell/fastfetch-args)

    set -l logo_args
    if test "$HERDR_ENV" = 1
        set logo_args --logo-type kitty
    else if string match -qr '^foot' -- "$TERM"
        set logo_args --logo-type sixel
    end

    # Adaptarse a la ventana (solo si no se pidio otro logo o config a mano):
    #   - Ancho: una fila de imagen ocupa ~2,3 columnas (imagen cuadrada, celda ~2,3 veces más
    #     alta que ancha) y el texto necesita ~38; si no caben 7 filas de imagen, sin imagen.
    #   - Alto: la salida completa ocupa ~24 filas (+ el prompt). En terminales más bajas se usa
    #     presets/hypr-compact.jsonc (7 líneas) con la imagen a esa altura, para que no haga
    #     scroll y corte la imagen; si ni eso cabe con imagen, solo el texto. La imagen puede
    #     ser más alta que el texto (hasta 12 filas) si la ventana lo permite.
    #   - kitty-icat (kitty fuera de herdr, el que anima el GIF): fastfetch ignora la altura si
    #     no se le da también el ancho (reserva el tamaño original de la imagen, ~44x19, y el
    #     texto y el prompt se descuadran), y no deja hueco bajo la imagen: solo cuenta las
    #     líneas de texto. Así que se pasa el ancho y, en la compacta, la imagen no pasa de 7.
    #   - Ventanas diminutas (< 40 columnas o < 10 filas): no se muestra nada, porque ni la
    #     versión compacta cabe (fastfetch a secas; con opciones sí se ejecuta).
    if not string match -qr -- '^(-l|--logo|-c|--config)' $argv
        set -l cols (tput cols 2>/dev/null; or echo 80)
        set -l rows (tput lines 2>/dev/null; or echo 24)
        if test (count $argv) -eq 0; and begin; test $cols -lt 40; or test $rows -lt 10; end
            return 0
        end
        # Sin --logo-type propio queda el de la config: kitty-icat
        set -l icat (test (count $logo_args) -eq 0; and echo 1; or echo 0)
        set -l max 18
        set -l compact ~/.config/fastfetch/presets/hypr-compact.jsonc
        if test $rows -lt 28; and test -f $compact
            set -p logo_args -c $compact
            set max (test $icat = 1; and echo 7; or echo 12)
            test $rows -lt 12; and set max 0
        end
        set -l h (math -s0 "min($max, ($cols - 38) * 10 / 23, $rows - 4)")
        if test $h -lt 7
            set -a logo_args --logo-type none
        else
            set -a logo_args --logo-height $h --logo-width (math -s0 "ceil($h * 23 / 10)")
        end
    end

    command fastfetch $logo_args $theme_args $argv
end

# Redibujar el fetch del arranque si la ventana cambia de tamaño (al abrir otra terminal en
# mosaico Hyprland parte esta, y foot re-parte el texto encima de la imagen ya dibujada).
# Solo mientras no se haya ejecutado ningún comando: config.fish pone __fastfetch_redraw_size
# y el primer comando la borra. Espera un poco para dejar terminar la animación de Hyprland
# y solo redibuja si la medida cambió de verdad (las señales repetidas se ignoran).
function __fastfetch_redraw --on-signal WINCH
    set -q __fastfetch_redraw_size; or return
    sleep 0.2
    set -l size (tput cols)x(tput lines)
    test "$size" = "$__fastfetch_redraw_size"; and return
    set -g __fastfetch_redraw_size $size
    clear
    # kitty: borrar también las imágenes (las del protocolo de kitty sobreviven a 'clear')
    if test "$TERM" = xterm-kitty; or test "$HERDR_ENV" = 1
        printf '\e_Ga=d\e\\'
    end
    fastfetch
    # Si no cupo nada (ventana diminuta), sin línea en blanco extra
    test (tput cols) -ge 40; and test (tput lines) -ge 10; and echo
    commandline -f repaint
end

function __fastfetch_redraw_stop --on-event fish_preexec
    set -e __fastfetch_redraw_size
    functions -e __fastfetch_redraw __fastfetch_redraw_stop
end
