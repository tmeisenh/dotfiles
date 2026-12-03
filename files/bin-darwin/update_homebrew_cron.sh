#!/usr/bin/env bash

# Apple Silicon only: Homebrew lives in /opt/homebrew
export PATH=/opt/homebrew/bin:/opt/homebrew/sbin:/usr/bin:/usr/sbin:/bin:/sbin
export NONINTERACTIVE=1

if [ ! -f "$(which brew)" ]; then
  echo "homebrew is not installed"
  exit 1
fi

echo "Starting at $(date)"
(
  brew update && brew upgrade
  brew upgrade --cask
  brew doctor
  brew cleanup
  brew autoremove
)
echo "Finished at $(date)"
echo "--------------------------------------------------------------------------------"
