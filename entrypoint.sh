#!/bin/bash
set -ex

# Install Additional Fonts
GOOGLE_NOTO_COLOR_EMOJI_VERSION="2.042"
# sha256 of fonts/NotoColorEmoji.ttf at the tag above; update both together.
GOOGLE_NOTO_COLOR_EMOJI_SHA256="c2f19f6a404baa7da7a710b018c2892d7b51386983ddca146811f76aea0b6861"

mkdir -p ~/.fonts

# Solution found in https://stackoverflow.com/questions/50662388/running-headless-chrome-puppeteer-with-no-sandbox

# Install Noto Color Emoji.
# GitHub occasionally answers with an error or rate-limit page instead of the font. Without --fail
# and a checksum, that page was saved as the .ttf and the step only failed later at `fc-list | grep`.
# Fetch straight from raw.githubusercontent.com, verify the checksum, and retry with a backoff.
NOTO_COLOR_EMOJI_URL="https://raw.githubusercontent.com/googlefonts/noto-emoji/v${GOOGLE_NOTO_COLOR_EMOJI_VERSION}/fonts/NotoColorEmoji.ttf"
for attempt in 1 2 3 4 5; do
  if curl --fail --location --silent --show-error -o ~/.fonts/NotoColorEmoji.ttf "${NOTO_COLOR_EMOJI_URL}" \
    && echo "${GOOGLE_NOTO_COLOR_EMOJI_SHA256}  ${HOME}/.fonts/NotoColorEmoji.ttf" | sha256sum --check --strict; then
    break
  fi
  if [ "${attempt}" -eq 5 ]; then
    echo "Failed to download a valid NotoColorEmoji.ttf from ${NOTO_COLOR_EMOJI_URL}" >&2
    exit 1
  fi
  sleep $((attempt * 5))
done

# Rebuild the font cache
fc-cache -f -v
fc-list | grep -i emoji

# Install dependencies
npm install --no-fund option 

# Generate screenshot
node main.js
