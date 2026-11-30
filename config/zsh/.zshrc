#!/usr/bin/env zsh
# shellcheck shell=bash
# shellcheck disable=SC2312,SC2154,SC2296,SC2076

########################################
### System
########################################

is_linux=false
is_macos=false

is_kde=false
is_gnome=false

case $(uname -s) in
Linux)
	is_linux=true

	if [[ "${XDG_CURRENT_DESKTOP:-}" = *KDE* ]]; then
		is_kde=true
	fi
	if [[ "${XDG_CURRENT_DESKTOP:-}" = *GNOME* ]]; then
		is_gnome=true
	fi
	;;
Darwin)
	is_macos=true
	;;
*) ;;
esac

########################################
### Solanum
########################################

if [[ -s "${HOME}/.solanum" ]]; then
	# shellcheck source=config/zsh/.solanum
	source "${HOME}/.solanum"
fi

########################################
### Environment
########################################

# shellcheck disable=SC2034
typeset -U PATH path # keeps PATH free of duplicates when re-sourced

export LANG=en_US.UTF-8
export EDITOR="code -w"

export GOPATH="${HOME}/.golang/"

export BAT_THEME="base16"

########################################
### History
########################################

HISTFILE="${HOME}/.zsh/history"
HISTSIZE=500000 # should be plenty
# shellcheck disable=SC2034
SAVEHIST=500000 # should be plenty

setopt INC_APPEND_HISTORY_TIME
setopt HIST_IGNORE_ALL_DUPS

setopt INTERACTIVE_COMMENTS

########################################
### Hooks
########################################

autoload -Uz add-zsh-hook

_auto_title() {
	if [[ "${TITLE_MANUALLY_SET}" != true ]]; then
		echo -ne "\033]0;""$(basename "${PWD}")""\007"
	fi
}

_precmd_title() {
	_auto_title
}

_preexec_title() {
	_auto_title
}

add-zsh-hook precmd _precmd_title
add-zsh-hook preexec _preexec_title

########################################
### Managers
########################################

### Homebrew
if [[ "${is_linux}" = true ]]; then
	if [[ -s /home/linuxbrew/.linuxbrew/bin/brew ]]; then
		eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
	fi
fi
if [[ "${is_macos}" = true ]]; then
	if [[ -s /opt/homebrew/bin/brew ]]; then
		eval "$(/opt/homebrew/bin/brew shellenv)"
	fi
fi

### Node Version Manager
export NVM_DIR="${HOME}/.nvm"

# shellcheck source=/dev/null
if [[ -s "${NVM_DIR}/nvm.sh" ]] && \. "${NVM_DIR}/nvm.sh"; then
	# shellcheck source=/dev/null
	[[ -s "${NVM_DIR}/bash_completion" ]] && \. "${NVM_DIR}/bash_completion"

	autoload -U add-zsh-hook # place after initialization!

	load-nvmrc() {
		local nvmrc_path
		nvmrc_path="$(nvm_find_nvmrc)"

		if [[ -n "${nvmrc_path}" ]]; then
			local nvmrc_node_version
			nvmrc_node_version=$(nvm version "$(cat "${nvmrc_path}")")

			if [[ "${nvmrc_node_version}" = "N/A" ]]; then
				nvm install
			elif [[ "${nvmrc_node_version}" != "$(nvm version)" ]]; then
				nvm use
			fi
		elif [[ -n "$(PWD=${OLDPWD} nvm_find_nvmrc)" ]] && [[ "$(nvm version)" != "$(nvm version default)" ]]; then
			echo "Reverting to nvm default version"
			nvm use default
		fi
	}

	add-zsh-hook chpwd load-nvmrc
	load-nvmrc
fi

### Miniconda
# shellcheck source=/dev/null
[[ -s "${HOME}/.miniconda/etc/profile.d/conda.sh" ]] && \. "${HOME}/.miniconda/etc/profile.d/conda.sh"

### RustUp
# shellcheck source=/dev/null
[[ -s "${HOME}/.cargo/env" ]] && source "${HOME}/.cargo/env"

### jEnv
if command -v jenv >/dev/null 2>&1; then
	eval "$(jenv init -)"
fi

########################################
### Colors
########################################

export CLICOLOR=1
if command -v vivid >/dev/null 2>&1 && [[ -s "${HOME}/.config/vivid/themes/solanum.yml" ]]; then
	LS_COLORS="$(vivid generate solanum)"
	export LS_COLORS
fi

########################################
### Completion
########################################

# Prevent bare escape and alt from waiting for the next key and swallowing the input
function do-nothing() { true; }
zle -N do-nothing
bindkey '^[' do-nothing # escape

# shellcheck disable=SC2034
KEYTIMEOUT=1 # 10ms

bindkey "^[^?" backward-kill-word # alt + backspace

_first_tab_inserted=false

first-tab() {
	# shellcheck disable=SC2193
	if [[ $#BUFFER == 0 ]]; then
		# shellcheck disable=SC2034
		BUFFER="cd "
		# shellcheck disable=SC2034
		CURSOR=3

		_first_tab_inserted=false

		zle list-choices
		if [[ "${_first_tab_inserted}" == true && "${BUFFER}" == "cd " ]]; then
			# shellcheck disable=SC2034
			BUFFER=""
			# shellcheck disable=SC2034
			CURSOR=0
		fi
	else
		zle expand-or-complete
	fi
}

_first_tab_observe() {
	[[ "${BUFFER}" != "cd " ]] && _first_tab_inserted=true
}

autoload -Uz add-zle-hook-widget
add-zle-hook-widget line-pre-redraw _first_tab_observe

zle -N first-tab
bindkey "^I" first-tab               # tab
bindkey "^[[Z" reverse-menu-complete # shift + tab
bindkey "^[^M" autosuggest-accept    # alt + enter

zmodload zsh/complist
bindkey -M menuselect "h" vi-backward-char
bindkey -M menuselect "l" vi-forward-char

# j/k move down/up one line at a time, navigating long completion
# menus works like scrolling a pager
bindkey -M menuselect "j" vi-down-line-or-history
bindkey -M menuselect "k" vi-up-line-or-history

# j/k cycle forward/backward through the completion candidates
# bindkey -M menuselect "j" menu-complete
# bindkey -M menuselect "k" reverse-menu-complete

bindkey -M menuselect "^[" send-break # escape

if [[ "${is_linux}" = true ]]; then
	fpath+=(/usr/share/zsh/site-functions)
fi

autoload -Uz compinit && compinit -d "${HOME}/.zsh/compdump-${ZSH_VERSION}"
autoload -U +X bashcompinit && bashcompinit

mkdir -p "${HOME}/.zsh/cache/"
zstyle ":completion:*" use-cache yes
zstyle ":completion:*" cache-path ~/.zsh/cache

zstyle ":completion:*" menu yes select
zstyle ":completion:*" group-name ""

zstyle ":completion:*" complete-options true

zstyle ":completion:*:default" list-colors "${LS_COLORS}"

zstyle ":completion:*:*:*:*:descriptions" format "%F{green}-- %d --%f"
zstyle ":completion:*:messages" format " %F{purple} -- %d --%f"
zstyle ":completion:*:warnings" format " %F{red}-- no matches found --%f"

########################################
### Highlights
########################################

if [[ -s "${HOME}/.highlights" ]]; then
	# shellcheck source=config/zsh/.highlights
	source "${HOME}/.highlights"
fi

########################################
### FZF
########################################

# https://vitormv.github.io/fzf-themes/
export FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS}
  --color=fg:#babec4,fg+:#dadee5,bg:#0f1216,bg+:#212429
  --color=hl:#81aefa,hl+:#3dc6b1,info:#c3cf71,marker:#83ca85
  --color=prompt:#f08e8e,spinner:#ba9cef,pointer:#ba9cef,header:#eaa55e
  --color=gutter:#0f1216,border:#3f4348,label:#babec4,query:#dadee5
  --border='sharp' --border-label='' --preview-window='border-sharp' --prompt=' '
  --marker='❯' --pointer='❯' --separator='─' --scrollbar='│'"

if command -v fzf >/dev/null 2>&1; then
	# shellcheck source=/dev/null
	source <(fzf --zsh)
fi

########################################
### Path
########################################

export PATH="${HOME}/.local/bin:${PATH}"
export PATH="${HOME}/.jenv/bin:${PATH}"
export PATH="${HOME}/.opencode/bin:${PATH}"

if [[ "${is_macos}" = true ]]; then
	export PATH="/Applications/Visual Studio Code.app/Contents/Resources/app/bin:${PATH}"
fi

if [[ "${is_linux}" = true ]]; then
	if [[ -d "${HOME}/.wvm/bin" ]]; then
		export PATH="${HOME}/.wvm/bin:${PATH}"
	fi
fi

########################################
### Helper
########################################

# Set the terminal title to the given text ("auto" for working directory)
# Usage: title <title> | title auto
title() {
	if [[ "auto" == "$1" ]]; then
		TITLE_MANUALLY_SET=false
	else
		echo -ne "\033]0;""$*""\007" && TITLE_MANUALLY_SET=true
	fi
}
_title() {
	_arguments \
		'*:title:(auto)'
}
compdef _title title

# Open a file in VS Code, creating a backup copy (<file>.backup) first
# Usage: codebk <file>
codebk() {
	local file="$1"
	echo "You are making a backup copy of ${file} before you are opening it. Press enter to continue:"
	read -r _null
	local timestamp
	timestamp=$(date +%Y-%m-%dT%H:%M:%S)
	cp "${file}" "${file}.backup-${timestamp}"
	code -w "${file}"
}
_codebk() {
	_arguments \
		'1:file:_files'
}
compdef _codebk codebk

# Save a website (mirrored) to ~/Websave/<domain>; re-run anytime to update it
# Usage: websave <url> [--ignore-robots]
#   --ignore-robots  tell wget to ignore robots.txt restrictions (any position)
websave() {
	local start_dir
	start_dir=$(pwd)
	mkdir -p "${HOME}/Websave"
	cd "${HOME}/Websave" || return 1
	local -a ignore_robots=()
	local url=""
	while [[ $# -gt 0 ]]; do
		case "$1" in
		--ignore-robots)
			ignore_robots=(-e robots=off)
			shift
			;;
		*)
			url="$1"
			shift
			;;
		esac
	done
	if [[ -z "${url}" ]]; then
		echo "websave: no URL given" >&2
		return 1
	fi
	wget --wait 3 --random-wait --continue --mirror --page-requisites --adjust-extension --convert-links --no-parent "${ignore_robots[@]}" "${url}"
	cd "${start_dir}" || return 1
}
_websave() {
	_arguments \
		'(-*)--ignore-robots[Tell wget to ignore robots.txt restrictions]' \
		'1:URL:_urls'
}
compdef _websave websave

# Recursively delete macOS metadata files from the current directory
# Usage: dotcleaner
dotcleaner() {
	while true; do
		echo -n "Delete all .DS_Store and ._* files recursively? (y/n): "
		read -r yn
		case ${yn} in
		[Yy]*)
			find . -type f -name '.DS_Store' -delete -print

			if [[ "${is_linux}" = true ]]; then
				find . -type f -name '._*' -delete -print
			fi
			if [[ "${is_macos}" = true ]]; then
				dot_clean -m -v .
			fi
			break
			;;
		[Nn]*) break ;;
		*) echo "Please answer yes or no." ;;
		esac
	done
}

if [[ "${is_linux}" = true ]]; then
	# Remove Steam app entries from the desktop app menu, confirming each one
	# Usage: steamcleaner
	steamcleaner() {
		for f in ~/.local/share/applications/*.desktop; do
			if grep -q '^Exec=steam' "${f}"; then
				while true; do
					echo -n "Delete ${f}? (y/n): "
					read -r yn
					case ${yn} in
					[Yy]*)
						rm "${f}"
						break
						;;
					[Nn]*) break ;;
					*) echo "Please answer yes or no." ;;
					esac
				done

				if [[ "${is_kde}" = true ]]; then
					kbuildsycoca6
				fi
				if [[ "${is_gnome}" = true ]]; then
					update-desktop-database "${HOME}/.local/share/applications/"
				fi
			fi
		done
	}

	# Remove Wine app entries from the desktop app menu, confirming each one
	# Usage: winecleaner
	winecleaner() {
		if find ~/.local/share/applications/wine/Programs/ -mindepth 1 -maxdepth 1 | read -r; then
			for f in ~/.local/share/applications/wine/Programs/*.desktop; do
				while true; do
					echo -n "Delete ${f}? (y/n): "
					read -r yn
					case ${yn} in
					[Yy]*)
						rm "${f}"
						break
						;;
					[Nn]*) break ;;
					*) echo "Please answer yes or no." ;;
					esac
				done

				if [[ "${is_kde}" = true ]]; then
					kbuildsycoca6
				fi
				if [[ "${is_gnome}" = true ]]; then
					update-desktop-database "${HOME}/.local/share/applications/"
				fi
			done
		else
			echo "Nothing to clean"
		fi
	}

	# Force-kill any running gamescope instances
	# Usage: killgamescope
	killgamescope() {
		pkill -9 gamescope
	}
fi

if [[ "${is_gnome}" = true ]]; then
	# Categorize the GNOME app grid into folders
	# Usage: sortapps
	# https://github.com/7up4/gnome-app-grid-categorizer
	sortapps() {
		# [folder_id] = "name_base|categories|translate"
		# name_base  → value for `name` key (must match .directory filename)
		# categories → comma-separated list in ['A', 'B']
		# translate  → 'true' or 'false'
		declare -A folders=(
			["utility"]="Utility.directory|['Utility']|true"
			["web-applications"]="X-GNOME-WebApplications.directory|['chrome-apps', 'WebApps', 'X-GNOME-WebApplication']|true"
			["game"]="Game.directory|['Game']|true"
			["graphics"]="Graphics.directory|['Graphics', 'Photography']|true"
			["network"]="Network.directory|['Network', 'WebBrowser', 'Email']|true"
			["office"]="Office.directory|['Office']|true"
			["development"]="Development.directory|['Development']|true"
			["education"]="Education.directory|['Science']|true"
			["audio-video"]="AudioVideo.directory|['AudioVideo', 'Audio', 'Video']|true"
			["system-tools"]="System-Tools.directory|['System', 'Settings']|true"
			["utility-accessibility"]="Utility-Accessibility.directory|['Accessibility']|true"
			["waydroid"]="waydroid.directory|['Waydroid', 'X-WayDroid-App']|true"
			["wine"]="Wine|['Wine', 'X-Wine', 'Wine-Programs-Accessories']|false"
		)

		local folder_ids=( # folders in overview
			utility
			web-applications
			game
			graphics
			network
			office
			development
			education
			audio-video
			system-tools
			utility-accessibility
			waydroid
			wine
		)

		local base_path="/org/gnome/desktop/app-folders/"
		dconf reset -f "${base_path}"

		local folder_array
		folder_array=$(printf "'%s'," "${folder_ids[@]}")
		folder_array="[${folder_array%,}]" # ['utility', 'web-applications', ...]

		dconf write "${base_path}folder-children" "${folder_array}"

		for folder_id in "${folder_ids[@]}"; do
			IFS='|' read -r name_base categories translate <<<"${folders[${folder_id}]}"
			local folder_path="${base_path}folders/${folder_id}/"

			dconf write "${folder_path}name" "'${name_base}'"
			dconf write "${folder_path}translate" "${translate}"
			dconf write "${folder_path}categories" "${categories}"
		done

		sudo update-desktop-database
	}
fi

if [[ "${is_macos}" = true ]]; then
	# Check whether Spotlight is indexing (counts running mdworker processes)
	# Usage: spotlightstatus
	spotlightstatus() {
		local processes
		# shellcheck disable=SC2009
		processes=$(ps -ceo command | grep -c '[m]dworker')
		echo "Number of spotlight workers: ${processes}"
		if [[ "${processes}" -le "1" ]]; then
			echo "Indexing finished"
		else
			echo "Indexing in progress"
		fi
	}

	# Toggle macOS sleep behavior when the lid is closed
	# Usage: lidsleep <enable|disable|status>
	lidsleep() {
		case "$1" in
		enable)
			sudo pmset -a disablesleep 0 && echo "Lid sleep is ENABLED. The system will sleep when the lid is closed."
			;;
		disable)
			sudo pmset -a disablesleep 1 && echo "Lid sleep is DISABLED. The system will stay awake when the lid is closed."
			;;
		status)
			if [[ "$(pmset -g | grep SleepDisabled)" =~ SleepDisabled[[:space:]]+1 ]]; then
				echo "Lid sleep is DISABLED. The system will stay awake when the lid is closed."
			else
				echo "Lid sleep is ENABLED. The system will sleep when the lid is closed."
			fi
			;;
		*)
			echo "Usage: lidsleep <enable|disable|status>"
			;;
		esac
	}
	_lidsleep() {
		# shellcheck disable=SC2034
		local -a actions=(
			'enable:The system will sleep when the lid is closed.'
			'disable:The system will stay awake when the lid is closed.'
			'status:Show current sleep behavior when the lid is closed.'
		)
		if ((CURRENT == 2)); then
			_describe -t lidsleep "Action" actions
		fi
	}
	compdef _lidsleep lidsleep
fi

# Show the custom functions defined in this file
# Usage: myfunctions
myfunctions() {
	local file="${(%):-%x}"
	local line name description
	local -a docs
	sed -n '/^### Helper$/,/^### Aliases$/p' "${file}" | while IFS= read -r line; do
		if [[ "${line}" =~ '^[[:space:]]?# (.*)$' ]]; then
			docs+=("${match[1]}")
		elif [[ "${line}" =~ '^[[:space:]]*([A-Za-z][A-Za-z0-9_-]*)\(\) \{' ]]; then
			name="${match[1]}"
			if ((${+functions[${name}]} && ${#docs})); then
				printf '\033[1;35m%-16s\033[0m %s\n' "${name}" "${docs[1]}"
				for description in "${docs[@]:1}"; do
					printf '%-16s %s\n' '' "${description}"
				done
			fi
			docs=()
		else
			docs=()
		fi
	done
}

# Show the custom aliases defined in this file
# Usage: myaliases
myaliases() {
	local file="${(%):-%x}"
	local line name value comment
	sed -n '/^### Aliases$/,/^### Invoke$/p' "${file}" | while IFS= read -r line; do
		[[ "${line}" =~ '^[[:space:]]*alias ([^=]+)=(.*)$' ]] || continue
		name="${match[1]}"
		value="${match[2]}"
		comment=""
		if [[ "${value}" == *' # '* ]]; then
			comment="${value##* # }"
			value="${value%% # *}"
		fi
		[[ "${name}" == 'sudo' ]] && continue
		((${+aliases[${name}]})) || continue
		if [[ "${value}" == \"*\" || "${value}" == \'*\' ]]; then
			value="${value[2,-2]}"
		fi
		printf '\033[1;35m%-14s\033[0m %s\n' "${name}" "${comment:-${value}}"
	done
}

########################################
### Aliases
########################################

unalias -m "*" # remove all previously set aliases

alias sudo="sudo " # make sudo alias-friendly

alias ..="cd .."
alias ..2="cd ../.."
alias ..3="cd ../../.."
alias ..4="cd ../../../.."
alias ..5="cd ../../../../.."
alias ..6="cd ../../../../../.."
alias ..7="cd ../../../../../../.."
alias ..8="cd ../../../../../../../.."
alias ..9="cd ../../../../../../../../.."

alias ls="eza --color=always"        # show regular ls
alias lt="eza --color=always --tree" # show file tree

alias ll="eza -lbF --git --color=always --time-style=long-iso --sort=name --group-directories-first" # show list, sorted by name
alias llm="eza -lbF --git --color=always --time-style=long-iso --sort=modified"                      # show list, sorted by modified date
alias llt="eza -lbF --git --color=always --time-style=long-iso --sort=type"                          # show list, sorted by file type
alias lls="eza -lbF --git --color=always --time-style=long-iso --sort=size"                          # show list, sorted by file size

alias la="eza -labF --git --color=always --time-style=long-iso --sort=name --group-directories-first" # show list, including hidden files, sorted by name
alias lam="eza -labF --git --color=always --time-style=long-iso --sort=modified"                      # show list, including hidden files, sorted by modified date
alias lat="eza -labF --git --color=always --time-style=long-iso --sort=type"                          # show list, including hidden files, sorted by file type
alias las="eza -labF --git --color=always --time-style=long-iso --sort=size"                          # show list, including hidden files, sorted by file size

alias lx="eza -lbhHigUmuSa@ --git --color=always --time-style=long-iso" # show everything

alias less="bat"
alias cat="bat --paging=never"

alias fetch="fastfetch"
alias top="btop"
alias df="duf"
alias vi="nvim"

alias yt-dlp="noglob yt-dlp"

alias editorconfig='cp "${HOME}/.config/templates/.editorconfig" .'
alias gitignore='cp "${HOME}/.config/templates/.gitignore" .'

alias reload='source "${HOME}/.zshrc"'

if [[ "${is_macos}" = true ]]; then
	alias icloudactivity="brctl log -w --shorten --local-timezone --dark-mode"
	alias hidefile="chflags hidden"
	alias unhidefile="chflags nohidden"
fi

if [[ "${is_linux}" = true ]]; then
	alias gitte="flatpak run de.wwwtech.gitte"
fi

########################################
### Invoke
########################################

if command -v zoxide >/dev/null 2>&1; then
	eval "$(zoxide init zsh)"
fi

if command -v starship >/dev/null 2>&1; then
	eval "$(starship init zsh)"
fi

if [[ "${is_linux}" = true ]]; then
	if [[ -s /etc/profile.d/vte.sh ]]; then
		# shellcheck source=/dev/null
		source /etc/profile.d/vte.sh
	fi
fi

if [[ "${is_macos}" = true ]]; then
	if [[ -s "${HOME}/.iterm2.zsh" ]]; then
		# shellcheck source=/dev/null
		source ~/.iterm2.zsh
	fi
fi

########################################
### Zinit
########################################

if [[ -s "${HOME}/.zinit/bin/zinit.zsh" ]]; then
	# shellcheck source=/dev/null
	source "${HOME}/.zinit/bin/zinit.zsh"

	zinit light zsh-users/zsh-autosuggestions
	zinit light zsh-users/zsh-completions
	zinit light zsh-users/zsh-syntax-highlighting
fi

### --- END OF MANUAL CONFIGURATION ---
