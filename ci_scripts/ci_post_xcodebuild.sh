#Source: https://sowenjub.me/writes/how-to-upload-dsyms-files-to-sentry-with-xcode-cloud/

set -e

if [ ! -d "$CI_ARCHIVE_PATH" ]; then
  echo "Archive does not exist, skipping Sentry upload"
  exit 0
fi

# This is necessary in order to have sentry-cli
# install locally into the current directory
export INSTALL_DIR=$PWD

if [[ $(command -v sentry-cli) == "" ]]; then
  echo "Installing Sentry CLI"
  curl -sL https://sentry.io/get-cli/ | bash
fi

if [ -z "${SENTRY_AUTH_TOKEN:-}" ] || [ -z "${SENTRY_ORG:-}" ] || [ -z "${SENTRY_PROJECT:-}" ]; then
  echo "Error: SENTRY_AUTH_TOKEN, SENTRY_ORG, and SENTRY_PROJECT must be set. Cannot upload files to Sentry."
  exit 1
fi

echo "Authenticate to Sentry"
sentry-cli login --auth-token "$SENTRY_AUTH_TOKEN"

echo "Uploading dSYM to Sentry"
sentry-cli debug-files upload -o "$SENTRY_ORG" -p "$SENTRY_PROJECT" "$CI_ARCHIVE_PATH"
