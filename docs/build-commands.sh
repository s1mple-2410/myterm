#!/usr/bin/env bash
# docs/build-commands.sh - rebuilds docs/COMMANDS.md from the --help text
# at the top of every script in bin/ (the lines starting with "#?").
# run it after you add or change a command:  bash docs/build-commands.sh
cd "$(dirname "$0")/.." || exit 1
group_of() {
  case "$1" in
    myterm|learn|run|langs|tools|shortcut) echo "0|Start here" ;;
    welcome|art|theme|font|style|seticon|setframe|setpill|myname|wallpaper) echo "1|Look & feel" ;;
    files|search|bigfiles|disk|extract|backup|replace|checksum|encrypt|decrypt|note) echo "2|Files" ;;
    copyfile|pastefile|runcopied) echo "3|Clipboard" ;;
    share|webterm|myip|sshserver) echo "4|Network" ;;
    settings|getapk|phone|mirror) echo "6|Android only" ;;
    *) echo "5|System" ;;
  esac
}
{
  echo "# Every command"
  echo
  echo "This file is made from each command's \`--help\` text, so it always matches the code."
  echo "Rebuild it with \`bash docs/build-commands.sh\`."
  echo
  echo "**Tip:** you don't have to remember any of this. Type \`myterm\` (or press \`alt+m\`) for a menu."
  echo "On Windows the same commands exist in PowerShell and CMD (minus the Android-only ones)."
  echo
  for f in bin/*; do n=$(basename "$f"); echo "$(group_of "$n")|$n"; done | sort -t'|' -k1,1n -k3,3 | \
  while IFS='|' read -r num title name; do
    if [ "$title" != "${last:-}" ]; then echo "## $title"; echo; last="$title"; fi
    echo "### \`$name\`"; echo
    echo '```'
    sed -n 's/^#? \{0,1\}//p' "bin/$name"
    echo '```'
    echo
  done
  echo "## Old names still work"
  echo
  echo "Typed an old name from muscle memory? It still runs the new command."
  echo
  echo "| old | now |"
  echo "| :-- | :-- |"
  sed -n '/# old names from the first version/,$p' shells/zsh/aliases.zsh | grep -oE "alias [a-z]+='[a-z]+'" | sed -E "s/alias ([a-z]+)='([a-z]+)'/| \\\`\\1\\\` | \\\`\\2\\\` |/"
  echo
  echo "## Shortcuts (aliases)"
  echo
  echo "Defined in \`shells/zsh/aliases.zsh\`, \`shells/fish/aliases.fish\`, \`shells/pwsh/profile.ps1\` and \`shells/cmd/aliases.doskey\`."
  echo
  echo '```'
  bash bin/myterm help 2>/dev/null | sed -n '/shortcuts/,$p' | sed 's/\x1b\[[0-9;]*m//g' | sed '/full guide/d'
  echo '```'
} > docs/COMMANDS.md
echo "wrote docs/COMMANDS.md"
