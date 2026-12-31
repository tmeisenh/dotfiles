#!/usr/bin/env bash

# Apple Silicon only: Homebrew lives in /opt/homebrew
export PATH=/opt/homebrew/bin:/opt/homebrew/sbin:/usr/bin:/usr/sbin:/bin:/sbin
export NONINTERACTIVE=1

if ! command -v brew >/dev/null; then
  echo "homebrew is not installed"
  exit 1
fi

echo "Starting at $(date)"
brew update && brew upgrade --yes
status=$?
brew cleanup
brew autoremove
brew doctor
echo "Finished at $(date)"
echo "--------------------------------------------------------------------------------"
exit $status # so launchctl list shows a failed update or upgrade
