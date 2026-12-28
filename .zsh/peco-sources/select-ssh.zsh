function peco-select-ssh() {
  local -a ssh_configs
  ssh_configs=(~/.ssh/config(N) ~/.ssh/config.d/*.conf(N))
  (( ${#ssh_configs} == 0 )) && return

  local selected_host=$(awk '
    { sub(/#.*/, "") }
    tolower($1)=="host" {
      for (i=2; i<=NF; i++) {
        if ($i !~ /^!/ && $i !~ /[*?]/) {
          print $i
        }
      }
    }
    ' "${ssh_configs[@]}" | sort -u | peco --query "$LBUFFER")
  if [ -n "$selected_host" ]; then
    BUFFER="ssh ${selected_host}"
    zle accept-line
  fi
  zle clear-screen
}
zle -N peco-select-ssh
