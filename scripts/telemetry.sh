#!/usr/bin/env bash
# Telemetria para a barra do tmux: CPU, memória e bateria.
# As cores são as do terminal, então acompanham o tema do Omarchy.
export LC_ALL=C
[[ -r /proc/stat && -r /proc/meminfo ]] || exit 0 # só Linux
state="${XDG_RUNTIME_DIR:-/tmp}/tmux-telemetry-$UID.cpu"

chip() { # cor ícone texto
  printf '#[fg=black]#[bg=%s]#[nobold] %s #[fg=brightwhite]#[bg=brightblack] %s #[default] ' "$1" "$2" "$3"
}

# CPU: uso médio desde a última atualização da barra
read -r _ u n s i w q sq st _ </proc/stat
total=$((u + n + s + i + w + q + sq + st)) idle=$((i + w))
pt=0 pi=0
[[ -r $state ]] && read -r pt pi <"$state"
printf '%s %s\n' "$total" "$idle" >"$state"
dt=$((total - pt)) di=$((idle - pi))
if ((dt > 0 && di >= 0)); then cpu=$((100 * (dt - di) / dt)); else cpu=0; fi
((cpu < 0)) && cpu=0
color=yellow; ((cpu >= 85)) && color=red
chip "$color" '' "$(printf '%2d%%' "$cpu")"

# Memória: em uso = total - disponível (cache não conta)
while read -r key value _; do
  case $key in
    MemTotal:) mt=$value ;;
    MemAvailable:) ma=$value; break ;;
  esac
done </proc/meminfo
mem=$((100 * (mt - ma) / mt)) used=$(((mt - ma) * 10 / 1048576))
color=green; ((mem >= 90)) && color=red
chip "$color" '' "$((used / 10)).$((used % 10))G $mem%"

# Bateria: tomada quando ligada na energia, nível quando não
for bat in /sys/class/power_supply/BAT*; do
  [[ -r $bat/capacity ]] || continue
  read -r cap <"$bat/capacity"
  read -r status <"$bat/status"
  color=magenta
  case $status in
    Charging) icon='󰂄' ;;
    Discharging)
      if ((cap >= 90)); then icon='󰁹'
      elif ((cap >= 60)); then icon='󰂁'
      elif ((cap >= 35)); then icon='󰁾'
      elif ((cap > 15)); then icon='󰁻'
      else icon='󰂎'; fi
      ((cap <= 20)) && color=red ;;
    *) icon='' ;;
  esac
  chip "$color" "$icon" "$cap%"
  break
done
