#!/usr/bin/env bash
# Forked from https://gist.github.com/0atman/1a5133b842f929ba4c1e195ee67599d5
# A rebuild script that commits on a successful build
set -eo pipefail

host_name=$(hostname)

# Parse optional arguments
while [[ $# -gt 0 ]]; do
	case "$1" in
	--flake)
		shift
		if [[ -n "$1" ]]; then
			host_name="$1"
			shift
		else
			echo "Error: --flake requires a value."
			exit 1
		fi
		;;
	--) # end of options
		shift
		break
		;;
	-*) # unknown option
		echo "Unknown option: $1"
		exit 1
		;;
	*) # positional argument (file)
		break
		;;
	esac
done

# assert host_name is nonempty
if ! [ -n "$host_name" ]; then
	echo "Empty hostname"
	exit 1
fi

# cd to the config dir
# Use NIXOS_CONFIG_PATH env var if set, otherwise default to /etc/nixos
export CONFIG_DIR="${NIXOS_CONFIG_PATH:-/etc/nixos}"
echo "using CONFIG_DIR=$CONFIG_DIR"
pushd "$CONFIG_DIR"

# ------------ START OF FUNCTION DEFINITIONS ------------

# Early return if no changes were detected (thanks @singiamtel!)
assert_changes() {
	if git diff --quiet HEAD; then
		echo "No changes detected, exiting."
		popd
		exit 0
	fi
}

spinner() {
	printf "\n"
	local pid=$!
	local delay=0.75
	local spinstr='|/-\'
	while [ "$(ps a | awk '{print $1}' | grep $pid)" ]; do
		local temp=${spinstr#?}
		printf " [%c]  " "$spinstr"
		local spinstr=$temp${spinstr%"$temp"}
		sleep $delay
		printf "\b\b\b\b\b\b"
	done
	printf "    \b\b\b\b"
}

# Autoformat your nix files
format() {
	echo "formatting nixutil.sh ..."
	shfmt -w nixutil.sh
	for file in $(find . -name "*.nix"); do
		if [ -f "$file" ]; then
			echo "formatting $file ..."
			alejandra "$file" &>/dev/null || (alejandra "$file" && echo "Formatting failed!" && popd && exit 1)
		fi
	done
}

rebuild() {
	# Check if at least one file is provided as an argument
	if ! [ $# -eq 0 ]; then
		# open each file in the default editor
		for file in "$@"; do
			if [ -f "$file" ]; then
				echo "Editing file: $file"
				$EDITOR "$file"
			else
				echo "Skipping non-existent or invalid file: $file"
			fi
		done
	fi

	assert_changes

	format

	# Adds and shows your changes
	git add .
	git diff -U0 HEAD

	buildonly

	# Get current generation metadata
	current=$(nixos-rebuild list-generations | grep True | cut -c 1-93 || (($? == 1)) )

	# Commit all changes with the generation metadata
	git commit -aqm "$host_name $current"

	# Allow the user to write a custom commit message
	git commit --amend

	# Notify all OK!
	notify-send -e "NixOS Rebuilt OK!" --icon=software-update-available
}

build() {
	buildonly

	# Notify all OK!
	notify-send -e "NixOS Rebuilt OK!" --icon=software-update-available
}

buildonly() {
	echo "NixOS Rebuilding..."

	# Rebuild & log traceback while displaying a spinner
	sudo nixos-rebuild switch --flake "$CONFIG_DIR#$host_name" &>"$log_file" &
	spinner

	# Output simplified errors
	export GREP_COLORS='ms=01;31' # display errors in red
	error_message=$(cat "$log_file" | grep -A 4 --color='always' -i "error:" || (($? == 1)) )
	if [ -n "$error_message" ]; then
		echo "nixos-rebuild switch --flake $CONFIG_DIR#$host_name failed with message:"
		echo "$error_message"
		exit 1
	fi

	# Output warnings if there are no errors
	export GREP_COLORS='ms=01;34' # display warnings in blue
	warning_message=$(cat "$log_file" | grep --color='always' -i "evaluation warning" || (($? == 1)) )
	echo "$warning_message"
	tail -n 1 "$log_file"
	echo "" # newline

	# Get current generation metadata
	current=$(nixos-rebuild list-generations | grep True | cut -c 1-93 || (($? == 1)) )

	# Commit all changes with the generation metadata
	git commit -aqm "$host_name $current"

	# Allow the user to write a custom commit message
	git commit --amend
}

update() {
	# Early return if changes were detected
	if ! git diff --quiet HEAD; then
		echo "Changes detected, exiting."
		popd
		exit 0
	fi

	echo "Updating NixOS flake..."

	# do update
	nix flake update &>"$log_file" || (cat "$log_file" | grep --color error && exit 1) &
	spinner

	assert_changes

	# Get current generation metadata
	current=$(nixos-rebuild list-generations | grep True || (($? == 1)) )

	# Commit all changes with the generation metadata
	git commit -aqm "$host_name $current"

	# Allow the user to write a custom commit message
	git commit --amend

	# Notify all OK!
	notify-send -e "NixOS Updated OK!" --icon=software-update-available
}
# ------------ END OF FUNCTION DEFINITIONS ------------

if [[ "$1" = "format" ]]; then
	shift
	format "$@"
elif [[ "$1" = "build" ]]; then
	shift
	log_file=nixos-switch.log
	build "$@"
elif [[ "$1" = "rebuild" ]]; then
	shift
	log_file=nixos-switch.log
	rebuild "$@"
elif [[ "$1" = "update" ]]; then
	shift
	log_file=nixos-update.log
	update "$@"
else
	echo "usage: [--flake <flake>] <command>"
	echo "Commands include:"
	echo "  format   Formats all files in $CONFIG_DIR, recursively"
	echo "  build    Rebuilds the current configuration"
	echo "  rebuild  Opens provided files in $editor, rebuilds, and commits the result"
	echo "  update   Updates nix packages and commits the result"
fi

# Back to where you were
popd
