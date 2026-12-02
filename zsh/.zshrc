setopt EXTENDED_GLOB NOMATCH NOTIFY
unsetopt AUTO_CD BEEP
unsetopt CLOBBER

HISTFILE=~/.zsh_history
HISTSIZE=1000000
SAVEHIST=1000000
#HISTORY_IGNORE="(ls|cd|nvim|vim)"
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_DUPS
setopt SHARE_HISTORY
setopt EXTENDED_HISTORY
setopt HIST_SAVE_NO_DUPS
setopt PRINT_EXIT_VALUE

bindkey -e

# The following lines were added by compinstall
zstyle :compinstall filename '/home/yuma/.zshrc'

autoload -Uz compinit
compinit
# End of lines added by compinstall

### Added by Zinit's installer
if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    print -P "%F{33} %F{220}Installing %F{33}ZDHARMA-CONTINUUM%F{220} Initiative Plugin Manager (%F{33}zdharma-continuum/zinit%F{220})…%f"
    command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git" && \
        print -P "%F{33} %F{34}Installation successful.%f%b" || \
        print -P "%F{160} The clone has failed.%f%b"
fi

source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# Load a few important annexes, without Turbo
# (this is currently required for annexes)
zinit light-mode for \
    zdharma-continuum/zinit-annex-as-monitor \
    zdharma-continuum/zinit-annex-bin-gem-node \
    zdharma-continuum/zinit-annex-patch-dl \
    zdharma-continuum/zinit-annex-rust

### End of Zinit's installer chunk

# シンタックスハイライト
zinit ice wait lucid
zinit light zdharma-continuum/fast-syntax-highlighting

# 履歴のサジェスト
zinit light zsh-users/zsh-autosuggestions

# まだzsh本体に取り込まれていない補完スクリプト
zinit light zsh-users/zsh-completions

# プロンプト
zinit ice compile'(pure|async).zsh' pick'async.zsh' src'pure.zsh'
zinit light sindresorhus/pure

zinit light olets/zsh-abbr
zinit light chisui/zsh-nix-shell

if type 'mise' > /dev/null; then
  eval "$(mise activate zsh)"
fi

if type 'zoxide' > /dev/null; then
  eval "$(zoxide init zsh --cmd cd)"
fi

if [ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then 
  source "$HOME/.nix-profile/etc/profile.d/nix.sh"
fi

if type 'lsd' > /dev/null; then
  alias ls=lsd
else
  alias ls="ls --color=auto"
fi

alias grep='grep --color=auto'
alias cp='cp -i'
alias mv='mv -i'
set rmstar
alias rm='printf "rm is disabled. Use \"trash ARGS\" or \"command rm ARGS\" instead.\n"'

if type 'fzf' > /dev/null; then
  function select-history() {
    BUFFER=$(history -n -r 1 | fzf --no-sort +m --query "$LBUFFER" --prompt="History > ")
    BUFFER=${BUFFER//\\n/$'\n'}
    CURSOR=$#BUFFER
  }
  zle -N select-history
  bindkey '^r' select-history
fi

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey "^K^K" kill-line
bindkey "^K^L" edit-command-line

function codex-command-line() {
  [[ $BUFFER == *[^[:space:]]* ]] || return 0
  if ! whence -p codex >/dev/null; then
    zle -M 'Codex が見つかりません'
    return 0
  fi

  local prompt="Generate a zsh command for the following request. The shell's OSTYPE is ${(qqq)OSTYPE}.
Return only the command on one line, with no Markdown or explanation. Do not use tools or execute the command.
If you cannot provide a command, return exactly NO_COMMAND.

- Prefer sd to sed, rg to grep, and fd to find.

Request:
$BUFFER"
  local suggestion

  zle -R 'Codex でコマンドを生成中…'
  if ! suggestion=$(command codex --ask-for-approval never exec \
      --model gpt-6-luna \
      --ignore-user-config --skip-git-repo-check --sandbox read-only --ephemeral \
      --disable shell_tool --disable hooks --color never \
      -c 'web_search="disabled"' -c 'project_doc_max_bytes=0' \
      -c 'model_reasoning_effort="low"' \
      "$prompt" </dev/null 2>/dev/null); then
    zle -M 'Codex によるコマンド生成に失敗しました'
    return 0
  fi

  if [[ $suggestion != *[^[:space:]]* || $suggestion == NO_COMMAND ||
        $suggestion == *[[:cntrl:]]* || $suggestion == *'```'* ]]; then
    zle -M 'Codex から単一行のコマンドを取得できませんでした'
    return 0
  fi

  BUFFER=$suggestion
  CURSOR=$#BUFFER
}
zle -N codex-command-line
bindkey "^K^J" codex-command-line

function backup() {
  if [ "$#" -ne 1 ]; then
    echo "Usage: backup <file>"
    return
  fi
  if [ ! -e "$1" ]; then
    echo "File not found: $1"
    return
  fi
  cp "$1" "$1.`date '+%Y%m%d-%H%M%S'`.bak"
}

function mk() {
  if [ "$#" -ne 1 ]; then
    echo "Usage: mk <task>"
    return
  fi

  pushd ~/repo/dotfiles/makefile
  make "$1"
  popd
}

function ntfy() {
  if [ "$#" -ne 1 ]; then
    echo "Usage: ntfy <message>"
    return
  fi

  curl -u writer:writerpass -d "$1" https://ntfy.yuma14.net/main
}

function ghq-cd() {
  local root
  local repo
  root=$(ghq root)
  repo=$(ghq list | fzf --preview "lsd --color always --icon always -1 $root/{}" --query="$1")
  if [ -n "$repo" ]; then
    cd "$root/$repo" || return
  fi
}

function wt-cd() {
  local dir
  dir=$(git wt --json | jq '.[].path' -r | fzf --query="$1")
  if [ -n "$dir" ]; then
    cd "$dir" || return
  fi
}

if [ -f "$HOME/.include.zsh" ]; then
  source "$HOME/.include.zsh"
fi

agent="$HOME/.ssh/agent_"
if [ -S "$SSH_AUTH_SOCK" ]; then
	case $SSH_AUTH_SOCK in
	/tmp/*/agent.[0-9]*)
		ln -snf "$SSH_AUTH_SOCK" "$agent"
	esac
fi
if [ -S "$agent" ]; then
	export SSH_AUTH_SOCK="$agent"
fi
