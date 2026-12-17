# ~/.zshrc

# ---------- Nord palette ----------
typeset -A nord=(
  comment '#616E88'   # muted grey, readable on the Nord background
  select  '#434C5E'
  text    '#D8DEE9'
  teal    '#8FBCBB'
  cyan    '#88C0D0'
  blue    '#81A1C1'
  deep    '#5E81AC'
  red     '#BF616A'
  orange  '#D08770'
  yellow  '#EBCB8B'
  green   '#A3BE8C'
  purple  '#B48EAD'
)

# Terminals without 24-bit color get the closest match instead
#[[ $COLORTERM == (truecolor|24bit) ]] || zmodload zsh/nearcolor

# ---------- History ----------
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt INC_APPEND_HISTORY
setopt HIST_IGNORE_ALL_DUPS   # keep only the newest copy of a command
setopt HIST_IGNORE_SPACE      # leading space = don't record
setopt HIST_REDUCE_BLANKS

# ---------- Shell behavior ----------
setopt AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT 
setopt NO_BEEP

# ---------- Completion (includes git branches, subcommands, flags) ----------
autoload -Uz compinit && compinit
zmodload zsh/complist
setopt COMPLETE_IN_WORD ALWAYS_TO_END

zstyle ':completion:*' menu select                        # arrow-key menu
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'       # lowercase matches uppercase
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format "%F{$nord[blue]}-- %d --%f"
zstyle ':completion:*:warnings' format "%F{$nord[red]}no matches%f"
# File colors use the terminal's 16 colors, which kitty.conf sets to Nord
(( $+commands[dircolors] )) && eval "$(dircolors -b)"
# ma = highlighted menu entry (Nord dark text on #88C0D0)
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}" 'ma=48;2;136;192;208;38;2;46;52;64'

# ---------- Git-aware prompt ----------
autoload -Uz vcs_info add-zsh-hook
setopt PROMPT_SUBST
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr "%F{$nord[yellow]}*%f"   # unstaged changes
zstyle ':vcs_info:git:*' stagedstr "%F{$nord[green]}+%f"      # staged changes
zstyle ':vcs_info:git:*' formats " %F{$nord[purple]}(%b%f%u%c%F{$nord[purple]})%f"
zstyle ':vcs_info:git:*' actionformats " %F{$nord[purple]}(%b|%F{$nord[orange]}%a%f%u%c%F{$nord[purple]})%f"   # rebase, merge...
add-zsh-hook precmd vcs_info

# ~/code/project (main*+) ❯      the arrow turns red if the last command failed
PROMPT='%F{$nord[cyan]}%~%f${vcs_info_msg_0_} %F{$nord[green]}❯%f '

# ---------- Keys ----------
bindkey -e                              # emacs-style keys, same as bash

# Characters that count as part of a word. Empty = stop at / - . _ etc.
WORDCHARS=''

bindkey '^[[1;5D' backward-word         # Ctrl+Left
bindkey '^[[1;5C' forward-word          # Ctrl+Right
bindkey '^H'      backward-kill-word    # Ctrl+Backspace (most terminals)

bindkey '^[[3~' delete-char             # Delete
bindkey '^[[H'  beginning-of-line       # Home
bindkey '^[OH'  beginning-of-line
bindkey '^[[F'  end-of-line             # End
bindkey '^[OF'  end-of-line
bindkey '^[[Z'  reverse-menu-complete   # Shift+Tab

# Up/Down search history for commands starting with what you've typed
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# ---------- Aliases ----------
alias ls='ls --color=auto'
alias ll='ls -lah'
alias grep='grep --color=auto'
alias gs='git status'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -20'

# ---------- Plugins (skipped if not installed) ----------

typeset -gA ZSH_HIGHLIGHT_STYLES=(
  unknown-token           "fg=$nord[red]"
  command                 "fg=$nord[cyan]"
  builtin                 "fg=$nord[cyan]"
  alias                   "fg=$nord[teal]"
  function                "fg=$nord[teal]"
  precommand              "fg=$nord[cyan],underline"
  reserved-word           "fg=$nord[blue]"
  commandseparator        "fg=$nord[blue]"
  redirection             "fg=$nord[blue]"
  single-hyphen-option    "fg=$nord[blue]"
  double-hyphen-option    "fg=$nord[blue]"
  single-quoted-argument  "fg=$nord[green]"
  double-quoted-argument  "fg=$nord[green]"
  dollar-quoted-argument  "fg=$nord[green]"
  dollar-double-quoted-argument "fg=$nord[purple]"
  back-double-quoted-argument   "fg=$nord[yellow]"
  globbing                "fg=$nord[orange]"
  history-expansion       "fg=$nord[purple]"
  path                    "fg=$nord[text],underline"
  autodirectory           "fg=$nord[teal],underline"
  comment                 "fg=$nord[comment]"
)

# Syntax highlighting must stay last.
for plugin in zsh-syntax-highlighting; do
  for dir in /usr/share/zsh/plugins /usr/share; do
    if [[ -r $dir/$plugin/$plugin.zsh ]]; then
      source $dir/$plugin/$plugin.zsh
      break
    fi
  done
done
unset plugin dir
