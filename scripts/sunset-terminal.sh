#!/bin/bash

# Sunset Terminal Theme Setup
# Configures terminal with warm sunset colors for bash and other tools

set -euo pipefail

# Sunset color palette
create_sunset_theme() {
    cat > ~/.sunset-theme <<'EOF'
# Sunset Terminal Theme Colors
# Warm oranges, purples, pinks, and deep blues

# ANSI Color Codes
BLACK='\033[0;30m'
RED='\033[0;31m'      # Warm red-orange
GREEN='\033[0;32m'     # Muted green
YELLOW='\033[0;33m'    # Golden sunset
BLUE='\033[0;34m'      # Deep twilight blue
PURPLE='\033[0;35m'    # Purple dusk
CYAN='\033[0;36m'      # Sky blue
WHITE='\033[0;37m'     # Soft white

# Bright variants
BRIGHT_BLACK='\033[1;30m'
BRIGHT_RED='\033[1;31m'    # Bright coral
BRIGHT_GREEN='\033[1;32m'  # Lime
BRIGHT_YELLOW='\033[1;33m' # Bright gold
BRIGHT_BLUE='\033[1;34m'   # Sky blue
BRIGHT_PURPLE='\033[1;35m' # Hot pink
BRIGHT_CYAN='\033[1;36m'   # Turquoise
BRIGHT_WHITE='\033[1;37m'  # Pure white

# 256 Color Sunset Palette
SUNSET_ORANGE='\033[38;5;209m'
SUNSET_PINK='\033[38;5;211m'
SUNSET_PURPLE='\033[38;5;141m'
SUNSET_GOLD='\033[38;5;214m'
SUNSET_CORAL='\033[38;5;203m'
SUNSET_DEEP_PURPLE='\033[38;5;54m'
SUNSET_SKY='\033[38;5;117m'

# Background colors
BG_ORANGE='\033[48;5;209m'
BG_PURPLE='\033[48;5;54m'
BG_PINK='\033[48;5;211m'

# Reset
RESET='\033[0m'
EOF
}

# Configure bash prompt with sunset theme
setup_bash_prompt() {
    cat >> ~/.bashrc <<'EOF'

# Sunset Theme Bash Prompt
# Load color definitions
if [ -f ~/.sunset-theme ]; then
    source ~/.sunset-theme
fi

# Git branch function for prompt
git_branch() {
    git branch 2>/dev/null | grep '^*' | sed 's/* //'
}

# Sunset-themed prompt
# Format: [time] user@host:path (git-branch) $
export PS1='\[\033[38;5;214m\][\A]\[\033[0m\] \[\033[38;5;209m\]\u\[\033[38;5;141m\]@\[\033[38;5;117m\]\h\[\033[0m\]:\[\033[38;5;211m\]\w\[\033[0m\]$([[ -n $(git branch 2>/dev/null) ]] && echo " \[\033[38;5;203m\]($(git_branch))\[\033[0m\]") \[\033[38;5;214m\]❯\[\033[0m\] '

# Colorful directory listing
alias ls='ls --color=auto'
alias ll='ls -alFh --color=auto'
alias la='ls -A --color=auto'
alias l='ls -CF --color=auto'

# Grep with color
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# Sunset-themed welcome message
sunset_welcome() {
    echo -e "\033[38;5;209m╔════════════════════════════════════════╗\033[0m"
    echo -e "\033[38;5;214m║     🌅 Welcome to Cece Server 🌅      ║\033[0m"
    echo -e "\033[38;5;211m╚════════════════════════════════════════╝\033[0m"
    echo -e "\033[38;5;141m System:\033[0m $(uname -srm)"
    echo -e "\033[38;5;117m Uptime:\033[0m $(uptime -p)"
    echo -e "\033[38;5;203m   Date:\033[0m $(date '+%A, %B %d, %Y - %I:%M %p')"
    echo ""
}

# Show welcome on login
sunset_welcome
EOF
}

# Configure LS_COLORS for sunset theme
setup_ls_colors() {
    cat >> ~/.bashrc <<'EOF'

# Sunset LS_COLORS configuration
export LS_COLORS='di=38;5;141:ln=38;5;117:so=38;5;211:pi=38;5;214:ex=38;5;209:bd=38;5;203:cd=38;5;203:su=38;5;255;48;5;203:sg=38;5;255;48;5;141:tw=38;5;255;48;5;117:ow=38;5;255;48;5;54:*.tar=38;5;203:*.tgz=38;5;203:*.arc=38;5;203:*.arj=38;5;203:*.taz=38;5;203:*.lha=38;5;203:*.lz4=38;5;203:*.lzh=38;5;203:*.lzma=38;5;203:*.tlz=38;5;203:*.txz=38;5;203:*.tzo=38;5;203:*.t7z=38;5;203:*.zip=38;5;203:*.z=38;5;203:*.dz=38;5;203:*.gz=38;5;203:*.lrz=38;5;203:*.lz=38;5;203:*.lzo=38;5;203:*.xz=38;5;203:*.zst=38;5;203:*.tzst=38;5;203:*.bz2=38;5;203:*.bz=38;5;203:*.tbz=38;5;203:*.tbz2=38;5;203:*.tz=38;5;203:*.rpm=38;5;203:*.jar=38;5;203:*.war=38;5;203:*.ear=38;5;203:*.sar=38;5;203:*.rar=38;5;203:*.alz=38;5;203:*.ace=38;5;203:*.zoo=38;5;203:*.cpio=38;5;203:*.7z=38;5;203:*.rz=38;5;203:*.cab=38;5;203:*.jpg=38;5;211:*.jpeg=38;5;211:*.mjpg=38;5;211:*.mjpeg=38;5;211:*.gif=38;5;211:*.bmp=38;5;211:*.pbm=38;5;211:*.pgm=38;5;211:*.ppm=38;5;211:*.tga=38;5;211:*.xbm=38;5;211:*.xpm=38;5;211:*.tif=38;5;211:*.tiff=38;5;211:*.png=38;5;211:*.svg=38;5;211:*.svgz=38;5;211:*.mov=38;5;214:*.mpg=38;5;214:*.mpeg=38;5;214:*.m2v=38;5;214:*.mkv=38;5;214:*.webm=38;5;214:*.ogm=38;5;214:*.mp4=38;5;214:*.m4v=38;5;214:*.mp4v=38;5;214:*.vob=38;5;214:*.wmv=38;5;214:*.asf=38;5;214:*.avi=38;5;214:*.flv=38;5;214:'

# Enable color support
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
fi
EOF
}

# Configure nano with sunset colors
setup_nano() {
    cat > ~/.nanorc <<'EOF'
# Sunset theme for nano
set titlecolor brightwhite,magenta
set statuscolor brightwhite,blue
set keycolor cyan
set functioncolor green
set numbercolor yellow
set selectedcolor brightwhite,red
set stripecolor ,yellow
set scrollercolor cyan
set linenumbers
set smooth
set softwrap
EOF
}

# Configure vim with sunset theme
setup_vim() {
    mkdir -p ~/.vim/colors

    cat > ~/.vim/colors/sunset.vim <<'EOF'
" Sunset color scheme for Vim
" Warm oranges, purples, and pinks

set background=dark
hi clear
if exists("syntax_on")
  syntax reset
endif

let g:colors_name = "sunset"

" Basic highlighting
hi Normal       ctermfg=255 ctermbg=54
hi Comment      ctermfg=141
hi Constant     ctermfg=211
hi String       ctermfg=214
hi Character    ctermfg=214
hi Number       ctermfg=209
hi Boolean      ctermfg=209
hi Identifier   ctermfg=117
hi Function     ctermfg=203
hi Statement    ctermfg=209
hi PreProc      ctermfg=211
hi Type         ctermfg=141
hi Special      ctermfg=214
hi Underlined   ctermfg=117 cterm=underline
hi Error        ctermfg=255 ctermbg=203
hi Todo         ctermfg=255 ctermbg=209

" UI elements
hi LineNr       ctermfg=141
hi CursorLineNr ctermfg=214 cterm=bold
hi CursorLine   ctermbg=235 cterm=none
hi CursorColumn ctermbg=235
hi ColorColumn  ctermbg=235
hi VertSplit    ctermfg=141 ctermbg=54
hi StatusLine   ctermfg=255 ctermbg=209
hi StatusLineNC ctermfg=141 ctermbg=54
hi Visual       ctermbg=97
hi Search       ctermfg=255 ctermbg=209
hi IncSearch    ctermfg=255 ctermbg=203
hi Pmenu        ctermfg=255 ctermbg=97
hi PmenuSel     ctermfg=255 ctermbg=209
hi Directory    ctermfg=117
hi Folded       ctermfg=141 ctermbg=235
hi FoldColumn   ctermfg=141 ctermbg=235
EOF

    cat > ~/.vimrc <<'EOF'
" Vim configuration with sunset theme
syntax on
colorscheme sunset
set number
set relativenumber
set cursorline
set showcmd
set showmatch
set hlsearch
set incsearch
set ignorecase
set smartcase
set expandtab
set tabstop=4
set shiftwidth=4
set autoindent
set wrap
set linebreak
set ruler
set laststatus=2
EOF
}

# Create htop sunset configuration
setup_htop() {
    mkdir -p ~/.config/htop

    cat > ~/.config/htop/htoprc <<'EOF'
# htop sunset theme configuration
fields=0 48 17 18 38 39 40 2 46 47 49 1
sort_key=46
sort_direction=1
tree_sort_key=0
tree_sort_direction=1
hide_kernel_threads=1
hide_userland_threads=0
shadow_other_users=0
show_thread_names=0
show_program_path=0
highlight_base_name=1
highlight_megabytes=1
highlight_threads=1
highlight_changes=0
highlight_changes_delay_secs=5
find_comm_in_cmdline=1
strip_exe_from_cmdline=1
show_merged_command=0
tree_view=0
tree_view_always_by_pid=0
header_margin=1
detailed_cpu_time=0
cpu_count_from_one=0
show_cpu_usage=1
show_cpu_frequency=1
show_cpu_temperature=0
degree_fahrenheit=0
update_process_names=0
account_guest_in_cpu_meter=0
color_scheme=6
enable_mouse=1
delay=15
left_meters=AllCPUs Memory Swap
left_meter_modes=1 1 1
right_meters=Tasks LoadAverage Uptime
right_meter_modes=2 2 2
hide_function_bar=0
EOF
}

# Main installation function
main() {
    echo "🌅 Installing Sunset Terminal Theme..."

    create_sunset_theme
    setup_bash_prompt
    setup_ls_colors
    setup_nano
    setup_vim
    setup_htop

    echo ""
    echo "✨ Sunset theme installed successfully!"
    echo ""
    echo "🎨 Theme includes:"
    echo "  • Bash prompt with sunset colors"
    echo "  • Colorized ls output"
    echo "  • Nano editor theme"
    echo "  • Vim colorscheme"
    echo "  • Htop configuration"
    echo "  • Tmux sunset theme (already configured)"
    echo ""
    echo "🔄 Reload your shell to apply changes:"
    echo "   source ~/.bashrc"
    echo ""
    echo "🌅 Enjoy your sunset-themed terminal!"
}

# Run if executed directly
if [ "${BASH_SOURCE[0]}" == "${0}" ]; then
    main "$@"
fi
EOF

    chmod +x ~/.sunset-theme 2>/dev/null || true
}

main "$@"