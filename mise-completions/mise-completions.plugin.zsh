# mise-completions: load the zsh completions that mise-completions-sync
# (`misecompsync`) generates for mise-managed tools.
#
# misecompsync only writes the completion files (on its own, or from a mise
# postinstall hook); this puts them on $fpath. Its README says to do that
# before compinit, but oh-my-zsh sources plugins after compinit has already
# scanned $fpath, so we also register each file the way compinit would have,
# from its #compdef / #autoload line.
#
# The directory follows misecompsync's own overrides:
#   MISE_COMPLETIONS_SYNC_ZSH_DIR, else $MISE_COMPLETIONS_SYNC_HOME/zsh,
#   else ${XDG_DATA_HOME:-~/.local/share}/mise-completions/zsh

() {
  emulate -L zsh -o extended_glob

  local dir=${MISE_COMPLETIONS_SYNC_ZSH_DIR:-${MISE_COMPLETIONS_SYNC_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/mise-completions}/zsh}
  [[ -d $dir ]] || return 0

  # Prepended, as misecompsync's README asks, so a synced _foo is the one that
  # autoloads even when zsh or omz ships an older function of the same name.
  (( ${fpath[(Ie)$dir]} )) || fpath=($dir $fpath)

  # Without compinit (completion disabled) there is nothing to register with.
  (( $+functions[compdef] )) || return 0

  # Same as compinit: -n keeps any binding made already (e.g. a user's own
  # completion in $ZSH_CUSTOM/completions), and -a autoloads the function.
  local file
  local -a line
  for file in $dir/_*~*.zwc(N-.); do
    line=()
    read -rA line < $file  # nonzero without a trailing newline, but still reads
    case $line[1] in
      ('#compdef') compdef -na ${file:t} ${line[2,-1]} ;;
      ('#autoload') autoload -Uz ${line[2,-1]} ${file:t} ;;
    esac
  done
}
