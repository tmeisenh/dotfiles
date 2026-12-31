#!/bin/zsh
# Z shell configuration file
#
# Author: Travis Meisenheimer <travis@indexoutofbounds.com>
#
# Works on zsh versions > 4.0.9.
#********************************************************************

# Usage: killport <port number>
# Description: kills the process listening on the given port
killport() {
  local pids=$(lsof -t -iTCP:"$1" -sTCP:LISTEN 2>/dev/null)
  
  if [[ -n "$pids" ]]; then
    echo "Killing processes on port $1: $pids"
    kill -9 ${=pids} 2>/dev/null
  else
    echo "No process found listening on port $1"
  fi
}

# Usage: smartextract <file>
# Description: extracts archived files
smartextract() {
  if [[ ! -f "$1" ]]; then
    echo "'$1' is not a valid file."
    return 1
  fi

  case "${1:l}" in  # Convert to lowercase for case-insensitive matching
    *.tar|*.tar.gz|*.tgz)
      # bsdtar and GNU tar both auto-detect compression on extract
      tar --verbose --extract --file "$1" ;;
    *.zip)
      unzip "$1" ;;
    *)
      echo "'$1' cannot be extracted via smartextract()."
      return 1 ;;
  esac
}

# Usage: showarchive <archive>
# Description: view archive without unpack
showarchive() {
  if [[ ! -f "$1" ]]; then
    echo "'$1' is not a valid archive"
    return 1
  fi

  case "${1:l}" in  # Convert to lowercase for case-insensitive matching
    *.tar|*.tar.gz|*.tgz)
      # bsdtar and GNU tar both auto-detect compression on list
      tar --list --file "$1" ;;
    *.zip)
      unzip -l "$1" ;;
    *)
      echo "'$1' cannot be shown via showarchive"
      return 1 ;;
  esac
}

# Setup SSH key-based authentication with a remote host
# This works if the remote host allows password authentication
# Usage: ssh-automate-login <user@hostname>
ssh-automate-login() {
  local remote_host="$1"
  local key_type="ed25519"
  local key_path="$HOME/.ssh/id_${key_type}"

  if [[ -z "$remote_host" ]]; then
    echo "Error: No remote host specified"
    echo "Usage: ssh-automate-login <user@hostname>"
    return 1
  fi

  echo "Checking for existing ${key_type} key..."

  if [[ ! -f "$key_path" ]]; then
    echo "No ${key_type} key found, generating one."
    ssh-keygen -t "$key_type" -f "$key_path"
  else
    echo "Found existing SSH key at $key_path, using that."
  fi

  echo "Copying public key to $remote_host..."
  ssh-copy-id -i "${key_path}.pub" "$remote_host" || return 1

  echo "Done! You should now be able to connect without a password."
  echo "Try: ssh $remote_host"
}

unix_timestamp_to_date() {
  # Use native date command instead of perl for better portability
  if [[ "$(uname)" == "Darwin" ]]; then
    # macOS date command
    date -r "$1"
  else
    # Linux date command
    date -d "@$1"
  fi
}

import_gpg_keys_from_usb() {
  local gpg_path="${1:-/mnt/usb/gnugpg}"
  
  # Import public keys
  find "$gpg_path" -type f -name '*_pub.gpg' -exec gpg --import '{}' \;
  
  # Import secret keys
  find "$gpg_path" -type f -name '*_sec.gpg' -exec gpg --import '{}' \;
}

delete_remote_git_tag() {
  local tag_name="$1"
  local remote="${2:-origin}"
  
  # Delete local tag
  git tag -d "$tag_name"
  # Delete remote tag
  git push "$remote" ":refs/tags/$tag_name"
}

strip_spaces_from_files() {
  local target_dir="${1:-.}"

  # Use null-delimited find to handle special characters safely
  find "$target_dir" -type f -name "* *" -print0 | while IFS= read -r -d '' file; do
    normalize_filename "$file"
  done
}

normalize_filename() {
  local file="$1"
  local new_name="${file:h}/${${file:t}// /_}"

  [[ "${file:t}" == *" "* ]] || return 0
  if [[ -e "$new_name" ]]; then
    echo "Skipping '$file': '$new_name' already exists" >&2
    return 1
  fi
  mv -- "$file" "$new_name"
}
