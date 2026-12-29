#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

HighlightedButtonSymbol="$(jq -r '.HighlightedButtonSymbol' "$simplifyNextJson" 2>/dev/null)"
case "$HighlightedButtonSymbol" in
  "27A4") hl_button_symbol="➤" ;;
  "27A3") hl_button_symbol="➣" ;;
  "27A2") hl_button_symbol="➢" ;;
  "25B6") hl_button_symbol="▶" ;;
  "25B7") hl_button_symbol="▷" ;;
  "276F") hl_button_symbol="❯" ;;
  "2771") hl_button_symbol="❱" ;;
  "00AA") hl_button_symbol="»" ;;
  "2A20") hl_button_symbol="⨠" ;;
  "279C") hl_button_symbol="➜" ;;
  "279E") hl_button_symbol="➞" ;;
  "2794") hl_button_symbol="➔" ;;
  "27A0") hl_button_symbol="➠" ;;
  "27BE") hl_button_symbol="➾" ;;
  "1433") hl_button_symbol="ᐳ" ;;
esac

ToggleSymbol="$(jq -r '.ToggleSymbol' "$simplifyNextJson" 2>/dev/null)"
case "$ToggleSymbol" in
  asteriskBox) symbol0="[ ]"; symbol1="[*]" ;;
  hashBox) symbol0="[ ]"; symbol1="[#]" ;;
  plusBox) symbol0="[ ]"; symbol1="[+]" ;;
  Binary) symbol0="[0]" symbol1="[1]" ;;
  tickBox) symbol0="[ ]"; symbol1="[✓]" ;;
  checkBox) symbol0="☐"; symbol1="☑" ;;
  Regulus) symbol0=" "; symbol1="🜲" ;;
  Toggle) symbol0="〇━"; symbol1="━⚪" ;;
  radioButton) symbol0="〇"; symbol1="🔘" ;;
  Hexagon) symbol0=" "; symbol1="⬢" ;;
  Star) symbol0=" "; symbol1="★" ;;
  Sparkle) symbol0=" "; symbol1="✦" ;;
  Dymond) symbol0=" "; symbol1="⬧" ;;
  Flag) symbol0=" "; symbol1="⚑" ;;
esac

SecureSymbol="$(jq -r '.SecureSymbol' "$simplifyNextJson" 2>/dev/null)"
case "$SecureSymbol" in
  Asterisk) secureSymbol="*" ;;
  solidCircle) secureSymbol="●" ;;
  Hash) secureSymbol="#" ;;
  Multiplication) secureSymbol="×" ;;
  Star) secureSymbol="★" ;;
  Sparkle) secureSymbol="✦" ;;
  Dymond) secureSymbol="⬧" ;;
  Hexagon) secureSymbol="⬢" ;;
  Square) secureSymbol="■" ;;
  dollarSign) secureSymbol="$" ;;
esac
