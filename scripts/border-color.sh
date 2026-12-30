#!/usr/bin/env bash
# Publica no tmux (@theme_border) a cor da borda da janela ativa do tema Omarchy.
# Rodado por omarchy-theme.tmux e pelo hook theme-set. Em degradês, usa a primeira cor.
# Com --print, só mostra a cor. O argumento seguinte é a pasta do tema.
print=0; [[ ${1:-} == --print ]] && { print=1; shift; }
theme="${1:-$HOME/.local/state/omarchy/current/theme}"

first_color() { # primeira cor hexadecimal da linha, sem transparência
  if [[ $1 =~ rgba?\(([0-9a-fA-F]{6}) || $1 =~ \#([0-9a-fA-F]{6}) || $1 =~ 0x[0-9a-fA-F]{2}([0-9a-fA-F]{6}) ]]; then
    printf '#%s' "${BASH_REMATCH[1]}"
  fi
}

# Ordem de preferência: borda do hyprland.lua, borda do colors.toml, accent
find_color() { # arquivo chaves
  local line color
  [[ -r $1 ]] || return 0
  while IFS= read -r line; do
    [[ $line =~ ^[[:space:]]*(--|#) ]] && continue
    [[ $line =~ (^|[^a-z_])($2)[[:space:]]*= ]] || continue
    color=$(first_color "$line")
    [[ -n $color ]] && { echo "$color"; return 0; }
  done <"$1"
}

color=$(find_color "$theme/hyprland.lua" 'active_border_color|active_border')
[[ -n $color ]] || color=$(find_color "$theme/colors.toml" hyprland_active_border)
[[ -n $color ]] || color=$(find_color "$theme/colors.toml" accent)
color="${color:-blue}"

if ((print)); then echo "$color"; else tmux set -g @theme_border "$color" 2>/dev/null || true; fi
