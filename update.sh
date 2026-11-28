#!/bin/bash
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=========================================="
echo "🔄 Updating Hindi IME..."
echo "=========================================="
echo ""

if [ -d "$DIR/.git" ]; then
  cd "$DIR"
  echo "📥 Pulling latest changes from git..."
  git pull origin main
  ./install.sh
else
  REPO="ayushhacksethically-code/hindi-ime"
  echo "📥 Fetching latest installer..."
  curl -fsSL "https://raw.githubusercontent.com/${REPO}/main/install.sh" | bash
fi

echo ""
echo "✅ Hindi IME updated successfully!"
