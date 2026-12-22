# vim:fileencoding=utf-8:foldmethod=marker:ts=2:sw=2:sts=2:expandtab

#: Source global definitions {{{
[ -f "${HOME}/.zshenv" ] && (( ! $+functions[opt-load] )) &&
  source "${HOME}/.zshenv"
#: }}}

#: Environment {{{
bindkey -e

#: Plugin manager (zinit)
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
if [ ! -d "${ZINIT_HOME}" ]; then
  mkdir -p $(dirname "${ZINIT_HOME}")
  git clone https://github.com/zdharma-continuum/zinit.git "${ZINIT_HOME}"
fi
source "${ZINIT_HOME}/zinit.zsh"

# Own completion dump: /etc/zshrc (NixOS) runs compinit on ${ZDOTDIR}/.zcompdump with
# a different fpath, and sharing that file makes both rebuild it on every start
ZINIT[ZCOMPDUMP_PATH]="${XDG_CACHE_HOME:-${HOME}/.cache}/zsh/zcompdump"
[[ -d "${ZINIT[ZCOMPDUMP_PATH]:h}" ]] ||
  mkdir -p "${ZINIT[ZCOMPDUMP_PATH]:h}"

zinit lucid light-mode id-as for \
  zdharma-continuum/zinit-annex-bin-gem-node \
  zdharma-continuum/zinit-annex-binary-symlink \
  zdharma-continuum/zinit-annex-linkman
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
#: }}}

#: prompt, cd, ls {{{
zinit lucid light-mode as'null' from'gh-r' id-as for \
    bpick"*${$(uname -s):l}*$(uname -m | sed 's|86_||;s|arch|rm|').tar.xz" extract'!' \
    atclone'
      ./bin/mise activate zsh >init.zsh
      ./bin/mise completion zsh >_mise
      ./bin/mise install
    ' atpull'%atclone' \
    src'init.zsh' \
    lbin'!bin/mise' lman'share/man/man*/*' completions \
  jdx/mise
zinit lucid light-mode as'null' for \
    has'starship' \
    atclone'starship init zsh >init.zsh' atpull'%atclone' \
    src'init.zsh' id-as'starship' \
  @zdharma-continuum/null
zinit wait'1a' lucid light-mode for \
    has'zoxide' is-snippet \
    atclone'zoxide init --cmd=cd zsh >init.zsh' atpull'%atclone' \
    src'init.zsh' id-as'zoxide' \
  "${ZDOTDIR}/"*".zoxide.sh"
#: }}}

#: CLIs, plugins {{{
zinit wait'1b' lucid light-mode as'null' for \
    has'fzf' \
    atclone'fzf --zsh >init.zsh' atpull'%atclone' \
    atload'
      bindkey "^[r" fzf-history-widget
      bindkey "^Xr" fzf-history-widget
    ' src'init.zsh' id-as'fzf' \
  @zdharma-continuum/null

# Load atuin after fzf to overwrite key bindings
zinit wait'1c' lucid light-mode as'null' for \
    has'atuin' \
    atclone'atuin init zsh >init.zsh' atpull'%atclone' \
    src'init.zsh' id-as'atuin' \
  @zdharma-continuum/null
#: }}}

#: TUIs, package managers {{{
zinit wait'2b' lucid light-mode as'null' for \
  if'[ ! -z ${HOMEBREW_PREFIX+x} ] && [ -z ${HOMEBREW_CELLAR+x} ] && [ -f "${HOMEBREW_PREFIX}/bin/brew" ]' \
    atclone'${HOMEBREW_PREFIX}/bin/brew shellenv >init.zsh' atpull'%atclone' \
    src'init.zsh' id-as'homebrew' \
  @zdharma-continuum/null
#: }}}

#: aliases, completions, docs, key-bindings {{{
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zinit wait'2a' lucid light-mode for \
    blockf atpull'zinit creinstall -q .' \
  zsh-users/zsh-completions \
    atload'_zsh_autosuggest_start' \
  zsh-users/zsh-autosuggestions

zinit wait'3b' lucid light-mode for \
    is-snippet id-as'autoload' \
  "${ZDOTDIR}/"*".autoload.sh" \
  OMZP::common-aliases \
  OMZP::command-not-found \
    has'eza' \
    atinit'zstyle ":omz:plugins:eza" "dirs-first" yes' \
  OMZP::eza \
    has'eza' \
    is-snippet id-as'eza' \
  "${ZDOTDIR}/"*".eza.sh" \
    atinit'zicompinit; zicdreplay' \
  zdharma-continuum/fast-syntax-highlighting \
  OMZP::git \
    has'kitty' \
  OMZP::kitty \
    has'jq' as'null' \
    atload"alias -g J='| jq'" \
  @zdharma-continuum/null \
    has'rg' as'null' \
    atload"alias -g RG='| rg'" \
  @zdharma-continuum/null \
    has'squeue' \
    is-snippet id-as'slurm' \
  "${ZDOTDIR}/"*".squeue.sh" \
    has'yq' as'null' \
    atload"alias -g Y='| yq'" \
  @zdharma-continuum/null \
  MichaelAquilina/zsh-you-should-use
zinit wait'3c' lucid for \
    is-snippet id-as'bindkey' \
  "${ZDOTDIR}/"*".bindkey.sh"
#: }}}
