# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Settings ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

setopt globdots
setopt appendhistory
setopt sharehistory

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ ENVs ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
FPATH="$HOME/.docker/completions:$FPATH"
DOTFILES="$HOME/.dotfiles"

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ FZF-TAB ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Ensure colors match by using FZF_DEFAULT_OPTS.
zstyle ":fzf-tab:*" use-fzf-default-opts yes

# complete `ls` / `cat` / etc
zstyle ':fzf-tab:complete:(|/|*/)(ls|gls|bat|cat|cd|rm|cp|mv|ln|vim|code|open|tail|tree|source):*' \
  fzf-preview \
  '[[ -d $realpath ]] && ls --color=always "$realpath" ||
  bat --color=always --style=numbers --bind shift-up:preview-up,shift-down:preview-down "$realpath" 2>/dev/null'

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Plugins ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

plugins=(git mise direnv fzf-tab kubectl poetry-env pre-commit
asdf encode64 fast-syntax-highlighting zsh-autosuggestions colorize )

source $ZSH/oh-my-zsh.sh
source <(fzf --zsh)

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Aliases ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

alias aws-poetry-login="$DOTFILES/scripts/aws-poetry-login"
alias path="$DOTFILES/scripts/path"

function poetry() {
  if [[ "$1" == "install" || "$1" == "update" || "$1" == "lock" ]]; then
    echo "🔐 Running aws-poetry-login before poetry $1..."
    aws-poetry-login
  fi

  command poetry "$@"
}

function y() {
    local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
    command rm -f -- "$tmp"
}

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Path ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Add custom paths after mise activation to ensure proper order
path=(
  $HOME/.local/bin
  $HOME/bin
  $HOME/.rd/bin
  $HOME/.local/share/mise/shims
  $HOME/.antigravity/antigravity/bin
  /Applications/PyCharm.app/Contents/MacOS
  $path
)

# Remove duplicates and non-existent directories
typeset -U path
path=($^path(N-/))
export PATH

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Completions ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

eval "$(mise activate zsh)"

# Generate uv completions (now that uv is in PATH)
eval "$(uv generate-shell-completion zsh)"

autoload -Uz compinit
compinit

### MANAGED BY RANCHER DESKTOP START (DO NOT EDIT)
export PATH="/Users/d.gorbachevskyy/.rd/bin:$PATH"
export PATH="/Users/d.gorbachevskyy/.local/share/mise/installs/npm-ccstatusline/2.0.23/bin:$PATH"

# sentry
fpath=("/Users/d.gorbachevskyy/.local/share/zsh/site-functions" $fpath)

# Added by Antigravity CLI installer
export PATH="/Users/d.gorbachevskyy/.local/bin:$PATH"

# nvim as the default editor
alias v='nvim'
alias vi='nvim'
alias vim='nvim'
export EDITOR=nvim
export VISUAL=nvim

# opencode
export PATH=/Users/d.gorbachevskyy/.opencode/bin:$PATH

# orca: on cd, register the git root (or the plain directory) as a project, then focus its terminal (create one only if none)
orca_auto_project() {
  [[ -n "$ORCA_TERMINAL_HANDLE" ]] || return
  local root kind
  if root=$(git rev-parse --show-toplevel 2>/dev/null); then
    kind=git
  else
    root=$PWD
    kind=folder
  fi
  [[ "$root" == "$HOME" || "$root" == "/" ]] && return
  [[ "$root" == "${_orca_last_root:-}" ]] && return
  _orca_last_root=$root
  [[ "${ORCA_WORKTREE_ID##*::}" == "$root" ]] && return
  {
    local id selector
    id=$(orca repo list --json 2>/dev/null | jq -r --arg p "$root" '.result.repos[] | select(.path == $p) | .id' | head -n1)
    if [[ -z "$id" ]]; then
      orca repo add --path "$root" --kind "$kind" --json >/dev/null 2>&1
      id=$(orca repo list --json 2>/dev/null | jq -r --arg p "$root" '.result.repos[] | select(.path == $p) | .id' | head -n1)
    fi
    [[ -n "$id" ]] || return
    local handle
    handle=$(orca terminal list --json 2>/dev/null | jq -r --arg p "$root" '[.result.terminals[] | select(.worktreePath == $p)] | first | .handle // empty')
    if [[ -n "$handle" ]]; then
      orca terminal switch --terminal "$handle" --json >/dev/null 2>&1
      return
    fi
    selector="path:$root"
    [[ "$kind" == folder ]] && selector="folder:$id"
    orca terminal create --worktree "$selector" --focus --json >/dev/null 2>&1
  } &!
}
autoload -Uz add-zsh-hook
add-zsh-hook chpwd orca_auto_project

# herdr-app: remember the last dev command of each terminal, to restore it with cmd-shift-t
if [[ -n "$HC_TERMINAL_ID" ]]; then
  _herdr_track_command() {
    case "${1%% *}" in
      npm|pnpm|yarn|bun|node|uv|python|python3|mise|make|tilt|docker|pytest|uvicorn|flask|cargo|go|tail|kubectl|stern|codex) ;;
      *) return ;;
    esac
    (umask 077; mkdir -p "$HOME/.config/herdr-app/terminal-state"; print -r -- "$1" > "$HOME/.config/herdr-app/terminal-state/$HC_TERMINAL_ID.cmd")
  }
  autoload -Uz add-zsh-hook
  _herdr_clear_command() { rm -f "$HOME/.config/herdr-app/terminal-state/$HC_TERMINAL_ID.cmd" }
  add-zsh-hook preexec _herdr_track_command
  add-zsh-hook precmd _herdr_clear_command
fi
