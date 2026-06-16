#!/bin/bash
# Sostituisci YOUR_GITHUB_USERNAME con il tuo username GitHub
USERNAME="YOUR_GITHUB_USERNAME"

cd "$(dirname "$0")"

git init
git add .
git commit -m "feat: add marelli-numeric-input skill"

# Con GitHub CLI (consigliato):
gh repo create marelli-skills --public --source=. --push

# Oppure manualmente:
# git remote add origin https://github.com/$USERNAME/marelli-skills.git
# git branch -M main
# git push -u origin main

echo ""
echo "✅ Pubblicata! Chiunque può installarla con:"
echo "   npx skills add $USERNAME/marelli-skills --all -g"
