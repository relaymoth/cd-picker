# cd-picker: type `cd` + space and an fzf directory browser pops up (Kiro-CLI style).
#
#   type to filter      fuzzy-match the subfolders of the folder you're browsing
#   Tab / →             step into the highlighted folder (keep browsing)
#   Shift-Tab / ←       go up one level (Backspace on an empty filter does too)
#   Enter               cd into the highlighted folder (or the folder you're browsing if nothing matches)
#   Esc / Ctrl-C        close the picker, leaving `cd ` on the line so you can type a path yourself
#
# Only fires when the line is exactly `cd`, so `cd -`, `cd foo`, etc. behave normally.

_cdp_list() {
  local d=$1
  local -a subs hidden
  subs=( "$d"/*(N/:t) )
  hidden=( "$d"/.*(N/:t) )
  [[ $d != / ]] && print -r -- "../"
  (( $#subs ))   && print -rl -- "${^subs[@]}/"
  (( $#hidden )) && print -rl -- "${^hidden[@]}/"
}

_cdp_pretty() {
  local p=${(D)1}
  [[ $p == */ ]] || p+=/
  print -r -- $p
}

_cdp_pick() {
  local dir=$PWD out action sel
  local -a lines
  # Keep the popup card a comfortable width on wide windows instead of spanning the whole terminal.
  local rmargin=$(( COLUMNS > 110 ? COLUMNS - 104 : 1 ))
  while true; do
    out=$(_cdp_list "$dir" | fzf \
      --height=~50% --min-height=14 --reverse --no-sort --cycle --info=inline-right \
      --margin="0,$rmargin,0,2" --style=full:rounded --no-scrollbar \
      --pointer='▌' --marker='•' --prompt='  ' \
      --input-label=" $(_cdp_pretty "$dir") " --input-label-pos=2 \
      --list-label=' ⇥ open   ⇧⇥ up   ⏎ go   esc cancel ' --list-label-pos=-2:bottom \
      --preview-label=' contents ' --preview-label-pos=2 \
      --color='bg:-1,bg+:#2a2f3a,fg:#c0caf5,fg+:#ffffff:bold,hl:#7aa2f7,hl+:#7dcfff:bold' \
      --color='border:#3b4261,input-border:#7aa2f7,list-border:#3b4261,preview-border:#3b4261' \
      --color='label:#7aa2f7:bold,list-label:#565f89,preview-label:#565f89,prompt:#7aa2f7,pointer:#7dcfff,info:#565f89' \
      --preview="ls -1p ${(q)dir}/{} 2>/dev/null | head -50" \
      --preview-window='right,45%' \
      --bind='tab:print(DOWN)+accept,right:print(DOWN)+accept' \
      --bind='btab:print(UP)+accept,left:print(UP)+accept' \
      --bind='bspace:transform:[[ -z $FZF_QUERY ]] && echo "print(UP)+accept" || echo backward-delete-char' \
      --bind='enter:print(GO)+accept') || return 1
    lines=( "${(@f)out}" )
    action=${lines[1]} sel=${lines[2]%/}
    case $action in
      DOWN) [[ -n $sel ]] && dir=${${:-${dir%/}/$sel}:A} ;;
      UP)   dir=${dir:h} ;;
      GO)   [[ -n $sel ]] && dir=${${:-${dir%/}/$sel}:A}; REPLY=$dir; return 0 ;;
      *)    return 1 ;;
    esac
  done
}

_cdp_space() {
  if [[ $LBUFFER == cd && -z $RBUFFER ]]; then
    zle -I
    local REPLY
    if _cdp_pick </dev/tty; then
      local target=$REPLY
      if [[ $target == $HOME ]]; then
        BUFFER="cd ~"
      elif [[ $target == $HOME/* ]]; then
        BUFFER="cd ~/${(q)target#$HOME/}"
      else
        BUFFER="cd ${(q)target}"
      fi
      zle reset-prompt
      zle accept-line
    else
      LBUFFER="cd "
      zle reset-prompt
    fi
  else
    zle self-insert
  fi
}

zle -N _cdp_space
bindkey ' ' _cdp_space
