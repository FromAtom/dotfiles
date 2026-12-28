# Interactive git add with peco
function peco-select-git-add() {
    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return

    local selected
    selected="$(git -c core.quotepath=false -c color.status=false status --short | \
                peco --query "$LBUFFER")"
    if [[ -n "$selected" ]]; then
        local -a files=()
        local line file
        for line in "${(@f)selected}"; do
            [[ -z "$line" ]] && continue
            file="${line[4,-1]}"
            if [[ "$line[1,2]" == (R|C)* && "$file" == *" -> "* ]]; then
                file="${file##* -> }"
            fi
            if [[ "$file" == \"*\" ]]; then
                file="${file[2,-2]}"
                file="${file//\\\"/\"}"
                file="${file//\\\\/\\}"
            fi
            files+=("$file")
        done

        if (( ${#files} > 0 )); then
            BUFFER="git add -- ${(j: :)${(@q)files}}"
            CURSOR=$#BUFFER
            zle accept-line
        fi
    fi
    zle clear-screen
}
zle -N peco-select-git-add
