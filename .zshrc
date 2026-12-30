typeset -U path PATH

#  PATH 
export BUN_INSTALL="$HOME/.bun"
export PNPM_HOME="$HOME/Library/pnpm"
export PATH="$HOME/.vscode-dotnet-sdk/.dotnet:$PATH"
export PATH="/opt/homebrew/bin:$PATH"
export PATH="/opt/homebrew/opt/curl/bin:$PNPM_HOME/bin:$HOME/.grok/bin:$BUN_INSTALL/bin:$PATH"

#  Tool environments 
. "$HOME/.config/vite-plus/env"
. "$HOME/.config/laravel-cli/env.sh"
if [ -x "$HOME/.dotnetup/dotnetup" ]; then
  eval "$("$HOME/.dotnetup/dotnetup" env script --shell zsh --dotnet --dotnetup)"
fi
eval "$(perl -I$HOME/perl5/lib/perl5 -Mlocal::lib=$HOME/perl5)"

# SDKMAN (uncomment only if you still use it)
# export SDKMAN_DIR="$HOME/.sdkman"
# [[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"


export PATH="$PATH:$HOME/go/bin"

# mise (after the other PATH changes)
eval "$("$HOME/.local/bin/mise" activate zsh)"

#  Completions 
fpath=(
  /opt/homebrew/share/zsh-completions
  /opt/homebrew/share/zsh/site-functions
  $HOME/.docker/completions
  $HOME/.grok/completions/zsh
  $fpath
)
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select                          # arrow-key menu on Tab
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'      # case-insensitive
if [[ -s "$HOME/.grok/completions/zsh/_gork" ]]; then
  autoload -Uz _gork && compdef _gork gork
fi
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

#  Aliases and functions 
alias zshconfig="nvim ~/.zshrc"
alias lg='lazygit'
alias nu='nvim --headless "+Lazy! sync" "+TSUpdate" "+qa"'

chpwd() ls

git-fzf() {
  git ls-files | fzf --style full \
    --border --padding 1,2 \
    --border-label ' Demo ' --input-label ' Input ' --header-label ' File Type ' \
    --preview 'fzf-preview.sh {}' \
    --bind 'result:transform-list-label:
        if [[ -z $FZF_QUERY ]]; then
          echo " $FZF_MATCH_COUNT items "
        else
          echo " $FZF_MATCH_COUNT matches for [$FZF_QUERY] "
        fi
        ' \
    --bind 'focus:transform-preview-label:[[ -n {} ]] && printf " Previewing [%s] " {}' \
    --bind 'focus:+transform-header:file --brief {} || echo "No file selected"' \
    --bind 'ctrl-r:change-list-label( Reloading the list )+reload(sleep 2; git ls-files)' \
    --color 'border:#aaaaaa,label:#cccccc' \
    --color 'preview-border:#9999cc,preview-label:#ccccff' \
    --color 'list-border:#669966,list-label:#99cc99' \
    --color 'input-border:#996666,input-label:#ffcccc' \
    --color 'header-border:#6699cc,header-label:#99ccff'
}

miseup() {
  mise self-update &&
  mise outdated --bump &&                 # preview only
  mise upgrade --bump --interactive &&    # pick what to upgrade
  mise lock --global &&
  mise prune --dry-run &&                 # check what would go
  if read -q "?Prune these versions? [y/N] "; then
    echo
    mise prune
  else
    echo
  fi
}

eval "$(zoxide init zsh)"
eval "$(thefuck --alias)"

#  Prompt (themes: https://ohmyposh.dev/docs/themes) 
if [ "$TERM_PROGRAM" != "Apple_Terminal" ]; then
  BUILTIN_THEMES=(
    1_shell M365Princess agnoster.minimal agnoster agnosterplus aliens amro
    atomic atomicBit avit blue-owl blueish bubbles bubblesextra bubblesline
    capr4n catppuccin catppuccin_frappe catppuccin_latte catppuccin_macchiato
    catppuccin_mocha cert chips cinnamon clean-detailed cloud-context
    cloud-native-azure cobalt2 craver darkblood devious-diamonds di4am0nd
    dracula easy-term emodipt-extend emodipt fish free-ukraine froczh
    glowsticks gmay grandpa-style gruvbox half-life honukai hotstick.minimal
    hul10 hunk huvix if_tea illusi0n iterm2 jandedobbeleer jblab_2021
    jonnychipz json jtracey93 jv_sitecorian kali kushal lambda
    lambdageneration larserikfinholt lightgreen marcduiker markbull material
    microverse-power mojada montys mt multiverse-neon negligible neko
    night-owl nordtron nu4a onehalf.minimal paradox pararussel patriksvensson
    peru pixelrobots plague poshmon powerlevel10k_classic powerlevel10k_lean
    powerlevel10k_modern powerlevel10k_rainbow powerline probua.minimal pure
    quick-term remk robbyrussell rudolfs-dark rudolfs-light sim-web slim
    slimfat smoothie sonicboom_dark sonicboom_light sorin space spaceship star
    stelbent-compact.minimal stelbent.minimal takuya the-unnamed thecyberden
    tiwahu tokyo tokyonight_storm tonybaloney uew unicorn velvet wholespace
    wopian xtoys ys zash
  )
  RANDOM_THEME=${BUILTIN_THEMES[$((RANDOM % ${#BUILTIN_THEMES[@]} + 1))]}
  echo " 🎨 Using Oh My Posh theme: $RANDOM_THEME"
  eval "$(oh-my-posh init zsh --config "$RANDOM_THEME")"
else
  eval "$(oh-my-posh init zsh)"
fi

test -e "$HOME/.iterm2_shell_integration.zsh" && source "$HOME/.iterm2_shell_integration.zsh"

#  Keep these last 
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh