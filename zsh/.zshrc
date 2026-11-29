# vim:fileencoding=utf-8:foldmethod=marker:ts=2:sw=2:sts=2:expandtab

#: Source global definitions {{{
[ -f "${HOME}/.zshenv" ] && (( ! $+functions[opt-load] )) &&
  source "${HOME}/.zshenv"
#: }}}

#: Environment {{{
[ ! -z ${HOMEBREW_PREFIX+x} ] && [ -z ${HOMEBREW_CELLAR+x} ] && [ -f "${HOMEBREW_PREFIX/bin/brew}" ] &&
  eval "$($HOMEBREW_PREFIX/bin/brew shellenv)"

#: Plugin manager (zinit)
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [ ! -d "${ZINIT_HOME}" ]; then
  mkdir -p "$(dirname ${ZINIT_HOME})"
  git clone https://github.com/zdharma-continuum/zinit.git "${ZINIT_HOME}"
fi
source "${ZINIT_HOME}/zinit.zsh"

zinit lucid id-as for \
  zdharma-continuum/zinit-annex-bin-gem-node \
  zdharma-continuum/zinit-annex-binary-symlink \
  zdharma-continuum/zinit-annex-linkman
#: }}}

#: Functions {{{
#: https://sheerun.net/2014/03/21/how-to-boost-your-vim-productivity/ (VII)
function fancy-ctrl-z() {
  if [[ $#BUFFER -eq 0 ]]; then
    BUFFER="fg"
    zle accept-line
  else
    zle push-input
    zle clear-screen
  fi
}
#: }}}

#: Intergrations {{{
#: History settings
setopt appendhistory
setopt sharehistory # share command history data
setopt hist_ignore_space # ignore commands that start with space
setopt hist_ignore_all_dups # ignore duplicated commands history list
setopt hist_ignore_dups
setopt hist_save_no_dups
setopt hist_find_no_dups

setopt extendedglob
export HISTORY_IGNORE='([b,f]g|clear|cd[, ~, -, ..]|l[,a,s,l]|l[f,g]|h[,istory]|hx|exit|pwd|q[stat,ueue,yaml]|[,n]vi[,m])'
function zshaddhistory() {
  emulate -L zsh
  [[ $1 != ${~HISTORY_IGNORE} ]]
}

#: Prevent complete path deletions
autoload -U select-word-style
select-word-style bash

#: Open buffer line in editor
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^Xe' edit-command-line
bindkey '^X^E' edit-command-line
#: }}}

#: prompt, cd, ls {{{
#: Terminal tab
[[ $(uname -s) == 'Linux' ]] &&
  export PROMPT_COMMAND='echo -ne "\033]0;${HOSTNAME}:${PWD}\007"'

zinit lucid as'null' from'gh-r' id-as for \
    atclone'
      ./starship init zsh >init.zsh
      ./starship completions zsh >_starship
    ' atpull'%atclone' \
    src'init.zsh' \
    lbin'!starship' completions \
  starship/starship
# https://github.com/ajeetdsouza/zoxide/issues/175#issuecomment-841470951
zinit wait'1a' lucid as'null' from'gh-r' id-as for \
    atclone'./zoxide init --cmd=cd zsh >init.zsh' \
    atpull'%atclone' \
    src'init.zsh' \
    atload'dq () { command zoxide query --list "$@" | head -1 }' \
    mv'completions/_zoxide -> _zoxide' \
    lbin'!zoxide' lman'man/man1/*.1' completions \
  ajeetdsouza/zoxide
#: }}}

#: CLIs, plugins {{{
zinit wait'1b' lucid as'null' id-as for \
    from'gh-r' extract'!' \
    lbin'!fd' lman'fd.1' completions \
  @sharkdp/fd \
    if'(( $+commands[fzf] ))' \
    atclone'fzf --zsh >init.zsh' atpull'%atclone' \
    atload"
      export FZF_DEFAULT_OPTS_FILE=~/.config/fzf/fzfrc
      bindkey '^[r' fzf-history-widget
      bindkey '^Xr' fzf-history-widget
    " src'init.zsh' id-as'fzf' \
  @zdharma-continuum/null \
    from'gh-r' extract'!' \
    atclone'./rclone completion zsh _rclone' atpull'%atclone' \
    lbin'!rclone' lman'rclone.1' completions \
  rclone/rclone \
    if'(( $+commands[rg] ))' \
    atload"alias -g RG='| rg'" \
  @zdharma-continuum/null \
    from'gh-r' \
    mv'yq* -> yq' \
    atclone'./yq completion zsh >_yq' atpull'%atclone' \
    lbin'!yq' completions \
  mikefarah/yq

# Load atuin after fzf to overwrite key bindings
zinit wait'1c' lucid as'null' from'gh-r' id-as for \
    if'[[ $(uname -s) == "Linux" ]]' \
    bpick"atuin-$(uname -m)*${$(uname -s):l}*.tar.gz" extract'!' \
    atclone'
      ./atuin init zsh >init.zsh
      ./atuin gen-completions --shell zsh >_atuin
    ' atpull'%atclone' \
    src'init.zsh' \
    lbin'!atuin' completions \
  atuinsh/atuin
zinit wait'1b' lucid light-mode for \
  zsh-users/zsh-autosuggestions \
  zsh-users/zsh-completions \
  zdharma-continuum/fast-syntax-highlighting \
  MichaelAquilina/zsh-you-should-use
#: }}}

#: TUIs, package managers {{{
zinit wait'2' lucid as'null' from'gh-r' id-as for \
    ver'v2.4.2' bpick"opencode-${$(uname -s):l}-$(uname -m | sed 's|86_||;s|arch|rm|').tar.gz" \
    atclone'./opencode --completions zsh >_opencode' atpull'%atclone' \
    atload"alias oc='opencode'" \
    lbin'!opencode' completions \
  anomalyco/opencode \
    atclone'
      curl -sLo _lf https://github.com/gokcehan/lf/raw/refs/heads/master/etc/lf.zsh
      curl -sLO https://github.com/gokcehan/lf/raw/refs/heads/master/lf.1
    ' atpull'%atclone' \
    lbin'!lf' lman'lf.1' completions \
  gokcehan/lf \
    atclone'lazygit completion zsh >_lazygit' atpull'%atclone' \
    atload"alias lg='lazygit'" \
    lbin'!lazygit' completions \
  jesseduffield/lazygit \
    bpick"*${$(uname -s):l}*$(uname -m | sed 's|86_||;s|arch|rm|').tar.xz" extract'!' \
    atclone'
      ./bin/mise activate zsh >init.zsh
      ./bin/mise completion zsh >_mise
    ' atpull'%atclone' \
    src'init.zsh' \
    lbin'!bin/mise' lman'share/man/man*/*' completions \
  jdx/mise \
    bpick"*$(uname -s)*$(uname -m)*.tar.gz" extract'!' \
    lbin'!nvim' lman'share/man/man1/nvim.1' \
    id-as'neovim' \
  neovim/neovim \
    if'! (( $+commands[yazi] ))' \
    extract'!' \
    atpull'./ya pkg upgrade' \
    lbin'!ya{,zi}' completions \
  sxyazi/yazi \
    if'! (( $+commands[uv] ))' extract'!' \
    atclone'./uv generate-shell-completion zsh >_uv' atpull'%atclone' \
    lbin'!uv*' completions \
  @astral-sh/uv
#: }}}

#: aliases, completions, docs, key-bindings {{{
#: Completions
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
# Load completions
autoload -Uz compinit && compinit
zinit cdreplay -q

#: Key-bindings
bindkey -e
bindkey '^[[3~' delete-char # https://superuser.com/a/1078653
bindkey '^[w' kill-region
zle -N fancy-ctrl-z
bindkey '^Z' fancy-ctrl-z

zinit wait'3a' lucid for \
  OMZP::common-aliases \
  OMZP::command-not-found \
  OMZP::git \
  OMZP::kitty
zinit wait'3b' lucid for \
    if"[[ $(uname) == 'Darwin' ]]" atload"
      alias cattysh='caffeinate -ims kitty +kitten ssh'
      alias tar='COPYFILE_DISABLE=1 tar'
    " \
  @zdharma-continuum/null \
    if'(( $+commands[eza] ))' \
      atinit"zstyle ':omz:plugins:eza' 'dirs-first' yes" atload"
      alias l='eza --color=always --group-directories-first -l --classify'
      alias lr='eza --color=always --group-directories-first --tree -L 2 --icons'
      alias lt='eza --color=always --group-directories-first -l -smodified'
      alias lrt='eza --color=always --group-directories-first --tree -l'
    " \
  OMZP::eza \
    if'(( $+commands[jq] ))' \
    atload"alias -g J='| jq'" \
  @zdharma-continuum/null \
    has'nvim' atload"
      export EDITOR='nvim -u \${HOME}/.vim/init.lua'
      alias vi=\"\${EDITOR}\"
    " \
  @zdharma-continuum/null \
    has'squeue' atload"
      alias qstat='squeue --format=\"%i;%j;%T;%M;%P;%.3D;%R\" --me | column -s=\";\" -t'
      alias qyaml='squeue --format=\"%i;%j;%T;%M;%S;%P;%D;%R\" --me | yq -p=csv --csv-separator=\";\" -o=yaml'
      alias qdel='scancel'
      alias qsub='sbatch'
    " \
  @zdharma-continuum/null \
    has'yq' from'gh-r' bpick'*man_page_only*' \
    as'null' extract'!' \
    atload"alias -g Y='| yq'" \
    lman'yq.1' id-as'yq/man' \
  mikefarah/yq
#: }}}
