#!/bin/bash
# Source: https://sowenjub.me/writes/how-to-upload-dsyms-files-to-sentry-with-xcode-cloud/

set -e

if [ ! -d "$CI_ARCHIVE_PATH" ]; then
  echo "Archive does not exist, skipping Sentry upload"
  exit 0
fi

if [ -z "${SENTRY_AUTH_TOKEN:-}" ] || [ -z "${SENTRY_ORG:-}" ] || [ -z "${SENTRY_PROJECT:-}" ]; then
  echo "Error: SENTRY_AUTH_TOKEN, SENTRY_ORG, and SENTRY_PROJECT must be set. Cannot upload files to Sentry."
  exit 1
fi

# Install into the current directory and make sure it's on PATH
export INSTALL_DIR=$PWD
export PATH="$INSTALL_DIR:$HOME/.local/bin:$PATH"

if ! command -v sentry >/dev/null 2>&1; then
  echo "Installing Sentry CLI"
  curl -fsS https://cli.sentry.dev/install | bash
fi

if ! command -v sentry >/dev/null 2>&1; then
  echo "Error: sentry CLI not found after install"
  exit 1
fi

sentry --version

echo "Uploading dSYM to Sentry"
# Org/project/token are read from SENTRY_ORG / SENTRY_PROJECT / SENTRY_AUTH_TOKEN
sentry debug-files upload "$CI_ARCHIVE_PATH"