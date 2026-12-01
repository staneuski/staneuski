if [[ ! $(uname -m) =~ ^mips.* ]]; then
  eval -- "$(starship init bash --print-full-init)"
fi
