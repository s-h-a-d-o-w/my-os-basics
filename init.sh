#!/bin/bash

# If `no-zsh` is supplied, we assume that zsh/oh-my-zsh are already installed!

NO_DIRENV=false
NO_NVM=false
NO_ZSH=false
HIDE_USER_HOST_IN_PROMPT=false
for arg in "$@"; do
  if [[ "$arg" == "no-direnv" ]]; then
    NO_DIRENV=true
  fi
  if [[ "$arg" == "no-nvm" ]]; then
    NO_NVM=true
  fi
  if [[ "$arg" == "no-zsh" ]]; then
    NO_ZSH=true
  fi
  if [[ "$arg" == "no-user-host-in-prompt" ]]; then
    HIDE_USER_HOST_IN_PROMPT=true
  fi
done

sudo apt update
sudo apt upgrade -y

## common tools
sudo apt install -y vim git ripgrep
if ! $NO_DIRENV; then
  sudo apt install -y direnv
fi

## install zsh
if ! $NO_ZSH; then
  sudo apt install -y zsh
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
  git clone https://github.com/zsh-users/zsh-history-substring-search ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-history-substring-search
  # git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
  if $NO_DIRENV; then
    sed -i 's/^plugins=(.*)/plugins=(git kubectl zsh-autosuggestions zsh-history-substring-search)/' ~/.zshrc
  else
    sed -i 's/^plugins=(.*)/plugins=(git direnv kubectl zsh-autosuggestions zsh-history-substring-search)/' ~/.zshrc
  fi
  echo "Installed zsh"
fi

## my custom aliases
curl -fsSL https://raw.githubusercontent.com/s-h-a-d-o-w/my-os-basics/refs/heads/main/aliases.zsh -o ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/aliases.zsh
echo "Installed custom aliases"

## pm - package manager script
mkdir -p "$HOME/bin"
curl -fsSL https://gist.githubusercontent.com/s-h-a-d-o-w/fdc69a5ecc44b8e49b4ddc456297a89b/raw/f7ff953994553e947e0dd5f8324b4005ee0929a5/pm.sh -o "$HOME/bin/pm"
chmod +x "$HOME/bin/pm"
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.zshrc
echo "Installed pm"

## nvm
if ! $NO_NVM; then
  # Migrated to "n" but others depending on this will still supply NO_NVM, at least for now.
  # Use `\n` to use it, since `n` is already used by my node alias.
  curl -L https://raw.githubusercontent.com/mklement0/n-install/stable/bin/n-install | SHELL=zsh bash -s -- -y
  echo "Installed n"
fi

## pure prompt
git clone https://github.com/sindresorhus/pure.git "$HOME/.zsh/pure"
cat >> ~/.zshrc << 'EOF'

# pure prompt
fpath+=($HOME/.zsh/pure)
autoload -U promptinit; promptinit
prompt pure
prompt_newline='%666v' # Single line mode
EOF
if $HIDE_USER_HOST_IN_PROMPT; then
  echo "psvar[13]= # Don't show user@host in prompt" >> ~/.zshrc
fi
echo "Installed pure prompt"

## enable oh-my-zsh auto update but with 10 day cooldown
sed -i "s/^# \(zstyle ':omz:update' mode auto\)/\1/" ~/.zshrc
sed -i "1izstyle ':omz:update' cooldown 10" ~/.zshrc

## zsh mods
cat >> ~/.zshrc << 'EOF'

# history substring search
HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=true
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey "${terminfo[kcuu1]}" history-substring-search-up
bindkey "${terminfo[kcud1]}" history-substring-search-down

# misc
export LS_COLORS="ow=30;101:tw=30;101" # red background for directories with dangerous permissions
EOF
echo "Installed zsh mods"

## CMake / VSCodium AppImage compatibility fix
if ! grep -qF 'unset ARGV0' ~/.zshrc; then
  cat >> ~/.zshrc << 'EOF'

# Fix CMake issues when running VSCodium AppImage
[[ -n $APPIMAGE ]] && unset ARGV0
EOF
fi

## change default shell to zsh (HAS TO BE LAST, MIGHT PROMPT!)
echo "Change default shell to zsh..."
sudo chsh -s "$(which zsh)" "$(id -un)"
