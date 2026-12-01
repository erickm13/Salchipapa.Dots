# herdr: nombres de pestañas. Va al principio para que el nombre aparezca al instante.
# herdr no tiene nombre por defecto: las pestañas sin nombre muestran su posicion.
# Workspace nuevo: "claude" + "nvim" (antes "shell" + "nvim", como mi layout de zellij).
# Pestañas nuevas sin nombre: adjetivo-animal aleatorio, al estilo de los nombres de zellij.
if status is-interactive; and test "$HERDR_ENV" = 1; and set -q HERDR_TAB_ID; and type -q jq
    set -l label (herdr tab get $HERDR_TAB_ID 2>/dev/null | jq -r '.result.tab.label // empty')
    if string match -qr '^[0-9]+$' -- "$label"
        set -l n_tabs (herdr tab list --workspace $HERDR_WORKSPACE_ID 2>/dev/null | jq -r '.result.tabs | length')
        if test "$n_tabs" = 1
            herdr tab rename $HERDR_TAB_ID claude >/dev/null 2>&1
            herdr tab create --workspace $HERDR_WORKSPACE_ID --label nvim >/dev/null 2>&1
        else
            set -l adj blossoming sleepy jolly cosmic fuzzy brave quiet sunny mighty gentle \
                curious dancing electric frosty golden hidden lucky misty noble rapid silent spicy
            set -l animal bee fox otter panda koala lynx owl raccoon falcon wombat \
                badger heron gecko llama marmot narwhal penguin quokka tapir walrus yak zebra
            herdr tab rename $HERDR_TAB_ID (random choice $adj)-(random choice $animal) >/dev/null 2>&1
        end
    end

    # `exit` en el ultimo panel: cerrar herdr del todo. Si no, herdr crea un workspace nuevo (con
    # "claude" + "nvim" otra vez) y la terminal nunca se cierra. Solo en el fish principal del
    # panel (su padre es herdr), no en un fish abierto dentro de otro.
    if test (ps -o comm= -p (ps -o ppid= -p $fish_pid | string trim)) = herdr
        function __herdr_cerrar_si_ultimo_panel --on-event fish_exit
            # Solo si el unico panel que queda es este (si herdr ya lo quito de la lista, p. ej.
            # al cerrarlo con Alt x, quedan otros y no se toca nada)
            set -l panes (herdr pane list 2>/dev/null | jq -r '.result.panes[].pane_id')
            if test (count $panes) = 1; and test "$panes[1]" = "$HERDR_PANE_ID"
                # Marca para que la fish de kitty borre la sesion guardada: si no, herdr restauraria
                # el ultimo estado (solo la pestaña que quedaba) en vez de empezar con claude + nvim
                mkdir -p ~/.cache/herdr; and touch ~/.cache/herdr/reset-session
                herdr server stop >/dev/null 2>&1
            end
        end
    end
end

if status is-interactive
    # Commands to run in interactive sessions can go here
    # Install Fisher if not installed
    if not functions -q fisher
        curl -sL https://git.io/fisher | source
        fisher install jorgebucaran/fisher
    end

end

# Detect Termux
set -l IS_TERMUX 0
if test -n "$TERMUX_VERSION"; or test -d /data/data/com.termux
    set IS_TERMUX 1
end

if test $IS_TERMUX -eq 1
    # Termux - use PREFIX for binaries
    set -x PATH $PREFIX/bin $HOME/.local/bin $HOME/.cargo/bin $PATH
else if test (uname) = Darwin
    # macOS - check for Apple Silicon vs Intel
    if test -f /opt/homebrew/bin/brew
        # Apple Silicon (M1/M2/M3)
        set BREW_BIN /opt/homebrew/bin/brew
    else if test -f /usr/local/bin/brew
        # Intel Mac
        set BREW_BIN /usr/local/bin/brew
    end
    set -x PATH $HOME/.local/bin $HOME/.opencode/bin $HOME/.volta/bin $HOME/.bun/bin $HOME/.nix-profile/bin /nix/var/nix/profiles/default/bin /usr/local/bin $HOME/.config $HOME/.cargo/bin /usr/local/lib/* $PATH
else
    # Linux
    set BREW_BIN /home/linuxbrew/.linuxbrew/bin/brew
    set -x PATH $HOME/.local/bin $HOME/.opencode/bin $HOME/.volta/bin $HOME/.bun/bin $HOME/.nix-profile/bin /nix/var/nix/profiles/default/bin /usr/local/bin $HOME/.config $HOME/.cargo/bin /usr/local/lib/* $PATH
end

# Only eval brew shellenv if brew is installed (not on Termux)
if test $IS_TERMUX -eq 0; and set -q BREW_BIN; and test -f $BREW_BIN
    eval ($BREW_BIN shellenv)
end

# Node y CLIs de npm con mise (despues de brew shellenv: en Debian mise viene de Homebrew)
if type -q mise
    mise activate fish | source
end

# Abrir herdr al abrir WezTerm. Solo en esa terminal (ya NO en kitty ni Ghostty), nunca en VS Code,
# Windows Terminal ni SSH, y nunca dentro de herdr o zellij. Al salir de herdr (Ctrl+g q, o exit en
# el ultimo panel) se cierra la ventana; si herdr falla al arrancar (dura menos de 2 s) se queda en esta fish.
if status is-interactive; and contains -- "$TERM_PROGRAM" WezTerm
    and not set -q HERDR_ENV; and not set -q ZELLIJ
    and type -q herdr
    set -l herdr_inicio (date +%s)
    herdr
    set -l herdr_duro (math (date +%s) - $herdr_inicio)
    # Salida normal: limpiar ya el mensaje de herdr ("server shut down…") para que no se vea
    # mientras se cierra la ventana. Si fallo al arrancar (< 2 s) el mensaje se queda visible.
    test $herdr_duro -ge 2; and clear
    # Se salio con exit en el ultimo panel: borrar la sesion guardada para que la proxima vez herdr
    # empiece de cero (con Ctrl+g q no hay marca y la sesion se conserva)
    if test -e ~/.cache/herdr/reset-session
        # En segundo plano y fuera de kitty (setsid) para que la ventana se cierre ya: esperar
        # (max 2 s) a que el servidor termine de apagarse y de guardar la sesion, y borrarla
        setsid -f fish --no-config -c '
            for i in (seq 20)
                herdr status server 2>/dev/null | string match -q "status: not running"; and break
                sleep 0.1
            end
            rm -f ~/.cache/herdr/reset-session ~/.config/herdr/session.json' >/dev/null 2>&1
    end
    # `exit` en config.fish solo deja de leer este archivo (fish sigue abierto a medias);
    # `exec true` reemplaza fish por un comando que termina al instante y la ventana se cierra
    test $herdr_duro -ge 2; and exec true
end

# fastfetch al abrir la terminal. Va antes de inicializar starship/zoxide/atuin/fzf/carapace para
# que aparezca cuanto antes (despues de brew shellenv: en Debian fastfetch viene de Homebrew).
# Nunca dentro de herdr ni zellij: cada panel nuevo lo repetía y en los paneles pequeños solo
# salía la fila de círculos de colores. A mano (`fastfetch`) sigue funcionando en herdr.
if status is-interactive
    clear
    if not set -q HERDR_ENV; and not set -q ZELLIJ; and type -q fastfetch
        # La funcion fastfetch (functions/fastfetch.fish) elige el protocolo de imagen segun el
        # terminal (herdr->kitty, foot->sixel, kitty/ghostty->auto). Asi arranque y manual son iguales.
        # Si la ventana cambia de tamaño antes del primer comando (Hyprland la parte al abrir
        # otra terminal), se redibuja a la nueva medida: functions/fastfetch.fish. La medida se
        # guarda ANTES de dibujar, por si cambia mientras fastfetch se está ejecutando.
        set -g __fastfetch_redraw_size (tput cols)x(tput lines)
        fastfetch
        # separa el fetch del primer prompt (starship ya no pone add_newline); nada si no cupo
        test (tput cols) -ge 40; and test (tput lines) -ge 10; and echo
    end
end

# Initialize tools
# Prompt: si Salchipapa-Shell dejó su copia de starship.toml (la de los dotfiles con la paleta del
# tema, p. ej. gruvbox), se usa esa. starship la relee en cada prompt: cambia al momento con el tema.
set -l themed_starship ~/.local/state/salchipapa-shell/starship.toml
test -f $themed_starship; and set -gx STARSHIP_CONFIG $themed_starship
starship init fish | source

# lazygit: colores del tema de Salchipapa-Shell encima del config.yml de los dotfiles (lazygit lee
# los dos al abrirse; desde nvim, snacks pone su propia lista).
set -l themed_lazygit ~/.local/state/salchipapa-shell/lazygit-theme.yml
test -f $themed_lazygit; and set -gx LG_CONFIG_FILE ~/.config/lazygit/config.yml,$themed_lazygit
zoxide init fish | source
fzf --fish | source

set -x PATH $HOME/.cargo/bin $PATH
# Binarios de `go install` (actionlint, hyprlang2lua…), al final para no tapar los del sistema
fish_add_path -g -a $HOME/go/bin

# Carapace completions
set -Ux CARAPACE_BRIDGES 'zsh,fish,bash,inshellisense'

if not test -d ~/.config/fish/completions
    mkdir -p ~/.config/fish/completions
end

if not test -f ~/.config/fish/completions/.initialized
    if not test -d ~/.config/fish/completions
        mkdir -p ~/.config/fish/completions
    end
    carapace --list | awk '{print $1}' | xargs -I{} touch ~/.config/fish/completions/{}.fish
    touch ~/.config/fish/completions/.initialized
end

# `carapace _carapace` tarda ~125 ms en cada arranque y siempre genera lo mismo: se cachea y solo se
# regenera cuando cambia el binario de carapace (o el cache no existe)
set -l carapace_cache ~/.cache/carapace/init.fish
set -l carapace_bin (command -s carapace)
if test -n "$carapace_bin"
    if not test -s $carapace_cache; or test $carapace_bin -nt $carapace_cache
        mkdir -p (path dirname $carapace_cache)
        carapace _carapace >$carapace_cache
    end
    source $carapace_cache
end

set -g fish_greeting ""

# Enable vi mode
fish_vi_key_bindings
# Cursor por modo vi: en inserción (lo normal en el prompt) rayita abajo que parpadea, igual que
# kitty y foot fuera de fish; si no, fish pone la rayita vertical.
set -g fish_cursor_insert underscore blink
set -g fish_cursor_external underscore blink

# fzf.fish: buscador de variables en Ctrl+Alt+E (por defecto usa Ctrl+V; Ctrl+Alt+V es de Hyprland). Asi Ctrl+V queda libre
# para el pegado de fish (fish_clipboard_paste). El historial no: lo lleva atuin. Archivos en Ctrl+T con
# _salchipapa_fzf_directory (sustituye al Ctrl+T de `fzf --fish`, que hacia lo mismo; asi Ctrl+Alt+F queda
# libre): inserta la ruta en el comando, o con la linea vacia entra en el directorio elegido.
if functions -q fzf_configure_bindings
    fzf_configure_bindings --variables=ctrl-alt-e --directory= --history=
    bind ctrl-t _salchipapa_fzf_directory
    bind -M insert ctrl-t _salchipapa_fzf_directory
end

# atuin despues de fzf y fzf.fish: si no, sus Ctrl+R le quitan el atajo. Ctrl+R y flecha arriba = atuin
atuin init fish | source

# Set nvim as default editor for opencode and other tools
set -gx EDITOR nvim
set -gx VISUAL nvim

# headroom: sin telemetria (su beacon de estadisticas viene activado por defecto)
set -gx HEADROOM_BEACON off

## alias
alias ls="eza --icons=auto"
alias ll="eza -la --icons=auto --git"
alias lt="eza --tree --icons=auto"
alias lt2="eza --tree --icons=auto --level=2"
alias lt3="eza --tree --icons=auto --level=3"
alias lt4="eza --tree --icons=auto --level=4"

# Alias for files and directories
alias ld="eza -lD --icons=auto"
alias lf="eza -la --icons=auto -f"

# Alias order for size and date
# for Date
alias lr="eza -la --icons=auto --sort=modified --reverse"
# for size
alias lS="eza -la --icons=auto --sort=size --reverse"

alias fzfbat='fzf --preview="$fzf_preview_file_cmd {}"'
alias fzfnvim='nvim (fzf --preview="$fzf_preview_file_cmd {}")'

# Abreviaturas de git (abbr, no alias): al pulsar espacio se expanden al comando real, que se ve y se
# puede editar, y el historial (atuin) guarda `git add …` y no `ga …`. gc deja el cursor entre las
# comillas del mensaje. Para cambiar de rama: fbr (functions/fbr.fish).
abbr -a gs git status
abbr -a ga git add
abbr -a gc --set-cursor 'git commit -m "%"'
abbr -a gb git branch
abbr -a gp git push
abbr -a gl git log --oneline --graph

# Paquetes (Arch). Para buscar con fzf: fpi (instalar) y fpr (quitar). prm y no pr: pr ya es un comando.
if type -q pacman
    if type -q paru
        abbr -a pi paru -S
        abbr -a pu paru -Syu
    else
        abbr -a pi sudo pacman -S
        abbr -a pu sudo pacman -Syu
    end
    abbr -a prm sudo pacman -Rns
end

# Claude Code con bypass permissions
alias cl="claude --dangerously-skip-permissions"

# Obsidian vault sync
alias obs="git -C ~/.config/obsidian add . && git -C ~/.config/obsidian commit -m 'update notes' && git -C ~/.config/obsidian push"

# Alias for navegation
# win: tu carpeta de usuario de Windows (solo en WSL)
function win --description "cd to the Windows user folder (WSL)"
    set -l winhome (cmd.exe /c "echo %USERPROFILE%" 2>/dev/null | string trim)
    test -n "$winhome"; or begin; echo "win: solo funciona en WSL" >&2; return 1; end
    z (wslpath "$winhome")
end

# Gentleman theme (backup)
# set -l foreground F3F6F9 normal
# set -l selection 263356 normal
# set -l comment 8394A3 brblack
# set -l red CB7C94 red
# set -l orange DEBA87 orange
# set -l yellow FFE066 yellow
# set -l green B7CC85 green
# set -l purple A3B5D6 purple
# set -l cyan 7AA89F cyan
# set -l pink FF8DD7 magenta
#
# # Syntax Highlighting Colors
# set -g fish_color_normal $foreground
# set -g fish_color_command $cyan
# set -g fish_color_keyword $pink
# set -g fish_color_quote $yellow
# set -g fish_color_redirection $foreground
# set -g fish_color_end $orange
# set -g fish_color_error $red
# set -g fish_color_param $purple
# set -g fish_color_comment $comment
# set -g fish_color_selection --background=$selection
# set -g fish_color_search_match --background=$selection
# set -g fish_color_operator $green
# set -g fish_color_escape $pink
# set -g fish_color_autosuggestion $comment
#
# # Completion Pager Colors
# set -g fish_pager_color_progress $comment
# set -g fish_pager_color_prefix $cyan
# set -g fish_pager_color_completion $foreground
# set -g fish_pager_color_description $comment

# Colores del resaltado. Por defecto, nombres ANSI: siguen la paleta del terminal (tematizada con
# el fondo por apply-colors.sh). Si Salchipapa-Shell deja un fish-colors.fish (temas hechos a mano,
# como gruvbox), mandan los suyos. apply-colors.sh cambia la universal `salchipapa_theme` al aplicar
# un tema: todas las fish abiertas se enteran y vuelven a cargar los colores sin reabrirlas.
function __salchipapa_fish_colors --on-variable salchipapa_theme
    set -l foreground normal
    set -l selection brblack
    set -l comment brblack
    set -l red red
    set -l orange bryellow
    set -l yellow yellow
    set -l green green
    set -l blue blue
    set -l cyan cyan
    set -l magenta magenta

    # Syntax Highlighting Colors
    set -g fish_color_normal $foreground
    set -g fish_color_command $blue
    set -g fish_color_keyword $magenta
    set -g fish_color_quote $green
    set -g fish_color_redirection $foreground
    set -g fish_color_end $cyan
    set -g fish_color_error $red
    set -g fish_color_param $foreground
    set -g fish_color_comment $comment
    set -g fish_color_selection --background=$selection
    set -g fish_color_search_match --background=$selection
    set -g fish_color_operator $cyan
    set -g fish_color_escape $green
    set -g fish_color_autosuggestion $comment

    # Completion Pager Colors
    set -g fish_pager_color_progress $foreground
    set -g fish_pager_color_prefix $blue
    set -g fish_pager_color_completion $foreground
    set -g fish_pager_color_description $comment

    # Fix valid path color (no underline)
    set -g fish_color_valid_path $blue
    # Lo que un tema puede cambiar y arriba no se define: vuelve a su valor al cambiar de tema
    set -g fish_color_option $foreground
    set -g fish_pager_color_selected_background -r
    set -e fish_pager_color_selected_completion fish_pager_color_selected_prefix fish_pager_color_selected_description

    set -l theme_colors ~/.local/state/salchipapa-shell/fish-colors.fish
    test -f $theme_colors; and source $theme_colors
end
__salchipapa_fish_colors

# Fix WSL other-writable directories (Windows folders)
# Sin `di`: el color de los directorios de eza (`ls`) lo pone ~/.config/eza/theme.yml, que escribe
# Salchipapa-Shell según el tema (eza solo lo usa si LS_COLORS no define `di`). Sin ese archivo,
# eza y ls usan su azul en negrita de siempre.
set -gx LS_COLORS "ow=01;34:ln=01;36:ex=01;32:*.tar=01;31:*.zip=01;31"

# thefuck (`fuck` corrige el último comando), solo si está instalado: el instalador no lo trae
if type -q thefuck
    thefuck --alias | source
end
