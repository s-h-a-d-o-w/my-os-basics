#!/data/data/com.termux/files/usr/bin/bash
# Run like this: `bash init-termux.sh`
# `exit` after installation to get zsh in a new session.

pkg update
pkg upgrade -y

# common tools
pkg install -y git curl android-tools

# zsh
pkg install -y zsh
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi
if [[ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-history-substring-search" ]]; then
  git clone https://github.com/zsh-users/zsh-history-substring-search ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-history-substring-search
  git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
fi
sed -i 's/^plugins=(.*)/plugins=(git zsh-autosuggestions zsh-history-substring-search)/' ~/.zshrc
echo "Installed zsh"

## enable oh-my-zsh auto update but with 10 day cooldown
sed -i "s/^# \(zstyle ':omz:update' mode auto\)/\1/" ~/.zshrc
if ! grep -q "^zstyle ':omz:update' cooldown" ~/.zshrc; then
  sed -i "1izstyle ':omz:update' cooldown 10" ~/.zshrc
fi

# my custom aliases
curl -fsSL https://raw.githubusercontent.com/s-h-a-d-o-w/my-os-basics/refs/heads/main/aliases.zsh -o ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/aliases.zsh
cat > ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/aliases-termux.zsh << 'EOF'
alias dl="cd ~/storage/downloads"
EOF
echo "Installed custom aliases"

## zsh mods
cat > ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/zsh-mods.zsh << 'EOF'
# history substring search
HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=true
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey "${terminfo[kcuu1]}" history-substring-search-up
bindkey "${terminfo[kcud1]}" history-substring-search-down
EOF
echo "Installed zsh mods"

# change default shell to zsh
chsh -s zsh

# storage access (creates ~/storage, HAS TO BE LAST, TRIGGERS PERMISSION DIALOG!)
termux-setup-storage
