#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

viewPatches() {
  allPackages=($(jq -r '[ (if type == "array" then . else .patches? // [] end)[] | ((.compatibility.packages[]?.package?), (.compatiblePackages[]? | if .name | type == "string" then .name else .versions | (if type == "object" then .packageName elif type == "array" then .[]?.packageName else empty end) end)) | select(type == "string" and length > 0) ] | unique[]' "$sourceDir/patches-$patchesVersion.json"))
  existsPackages=($(jq -r '.[].package' $sourceDir/apps.json))
  mapfile -t existsNames < <(jq -r '.[].name' $sourceDir/apps.json)
  for current in "${allPackages[@]}"; do
    found=false
    for exist in "${existsPackages[@]}"; do
      if [[ "$current" == "$exist" ]]; then
        found=true
        break
      fi
    done
    if [ "$found" == false ]; then
      existsPackages+=("$current")
      existsNames+=("$current")
    fi
  done
  jq -e 'any(.[]; .compatiblePackages == null or .compatibility.kind == "universal")' "$sourceDir/patches-$patchesVersion.json" >/dev/null && { existsPackages+=("null"); existsNames+=("Universal Patches"); }
  while true; do
    if menu existsNames bButtons existsPackages; then
      package="${existsPackages[selected_option_idx]}"
      if [ "$package" == "null" ]; then
        mapfile -t patchNames < <(jq -r '(if type=="array" then . else (.patches // []) end)[] | select((has("compatibility") and .compatibility.kind == "universal") or ((has("compatibility") | not) and .compatiblePackages == null)) | .name | select(startswith("app.reseam.patches.") | not)' $sourceDir/patches-$patchesVersion.json)
        mapfile -t patchDescriptions < <(jq -r '(if type=="array" then . else (.patches // []) end)[] | select((has("compatibility") and .compatibility.kind == "universal") or ((has("compatibility") | not) and .compatiblePackages == null)) | select((.name // "") | startswith("app.reseam.patches.") | not) | (.description // "" | tostring | gsub("\n"; " "))' $sourceDir/patches-$patchesVersion.json)
        decalare -ga versions
      else
        mapfile -t patchNames < <(jq -r --arg pkg "$package" '.[] | select(any(.compatiblePackages[]?; if (.name | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.packageName == $pkg) else false end end) or any(.compatibility.packages[]?; .package == $pkg)) | .name | select(startswith("app.reseam.patches.") | not)' $sourceDir/patches-$patchesVersion.json)
        mapfile -t patchDescriptions < <(jq -r --arg pkg "$package" '.[] | select((any(.compatiblePackages[]?; if (.name | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.packageName == $pkg) else false end end) or any(.compatibility.packages[]?; .package == $pkg)) and (.name | startswith("app.reseam.patches.") | not)) | (.description | tostring | gsub("\n"; " "))' $sourceDir/patches-$patchesVersion.json)
        mapfile -t versions < <(jq -c --arg pkg "$package" '.[] | ((.compatiblePackages[]? | select(if .name? and (.name|type)=="string" then .name == $pkg else if .versions? and (.versions|type)=="object" then .versions.packageName == $pkg elif .versions? and (.versions|type)=="array" then any(.versions[]?.packageName? == $pkg) else false end end) | (if .versions? and (.versions|type)=="array" then .versions else .versions.targets? // [] | map(.version) end)), (.compatibility.packages[]? | select(.package == $pkg) | .versions // []))' $sourceDir/patches-$patchesVersion.json)
      fi
      while true; do
        if menu patchNames bButtons patchDescriptions versions; then
          patchName="${patchNames[selected_option_idx]}"
          if [ "$package" == "null" ]; then
            mapfile -t optionsKeys < <(jq -r --arg pn "$patchName" '(if type == "array" then . else .patches? // [] end)[] | select(.name == $pn and (.compatiblePackages == null or .compatibility.kind == "universal")) | .options[]? | (.key // .name)' $sourceDir/patches-$patchesVersion.json)
            mapfile -t optionsTitles < <(jq -r --arg pn "$patchName" --argjson uni "$AllowUniversalPatches" '(if type == "array" then . else .patches? // [] end)[] | select(.name == $pn and ($uni | not or .compatiblePackages == null or .compatibility.kind == "universal")) | .options[]? | (.title // .key // .name)' $sourceDir/patches-$patchesVersion.json)
            mapfile -t optionsDescriptions < <(jq -r --arg pn "$patchName" '(if type == "array" then . else .patches? // [] end)[] | select(.name == $pn and (.compatiblePackages == null or .compatibility.kind == "universal")) | .options[]? | (.description | tostring | gsub("\n"; " "))' $sourceDir/patches-$patchesVersion.json)
          else
            mapfile -t optionsKeys < <(jq -r --arg pkg "$package" --arg pn "$patchName" '(if type == "array" then . else .patches? // [] end)[] | select((any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else if .versions? and (.versions|type)=="object" then .versions.packageName == $pkg elif .versions? and (.versions|type)=="array" then any(.versions[].packageName? == $pkg) else false end end) or any(.compatibility.packages[]?; .package == $pkg)) and .name == $pn) | .options[]? | (.key // .name)' $sourceDir/patches-$patchesVersion.json)
            mapfile -t optionsTitles < <(jq -r --arg pkg "$package" --arg pn "$patchName" '.[] | select((any((.compatibility.packages[]?.package?); . == $pkg)) or any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end)) | select(.name == $pn) | .options[] | (if .title then .title else .name end)' $sourceDir/patches-$patchesVersion.json)
            mapfile -t optionsDescriptions < <(jq -r --arg pkg "$package" --arg pn "$patchName" '(if type=="array" then . else .patches//[] end)[] | select(.name==$pn and (any((.compatiblePackages//[])[]; (if (.name|type)=="string" then .name else (.versions|if type=="object" then .packageName elif type=="array" then .[].packageName? else empty end) end)==$pkg) or any((.compatibility.packages//[])[]; .package==$pkg))) | (.options//[])[] | (.description//""|tostring|gsub("\n";" "))' $sourceDir/patches-$patchesVersion.json)
          fi
          if [ ${#optionsTitles[@]} -gt 0 ]; then
            while true; do
              if menu optionsTitles bButtons optionsDescriptions; then
                optionsKey="${optionsKeys[selected_option_idx]}"
                optionsTitle="${optionsTitles[selected_option_idx]}"
                if [ "$package" == "null" ]; then
                  mapfile -t pairedOptions < <(jq -r --arg pn "$patchName" '(if type=="array" then . else .patches//[] end)[] | select((.compatiblePackages==null) or (.compatibility.kind=="universal")) | select(.name==$pn) | (.options//[])[] | select((.name=="Package name") or (.key=="packageName")) | (.key // .name // .title) as $k | if .values!=null then (.values|to_entries[]|"\(.key)|\(.value)") elif has("default_value") then "\($k)|\(.default_value.value)" else "\(.default)|\(.default)" end' "$sourceDir/patches-$patchesVersion.json")
                else
                  mapfile -t pairedOptions < <(jq -r --arg pkg "$package" --arg pn "$patchName" --arg opt "$optionsKey" '(if type=="array" then . else (.patches//[]) end)[] | select(.name==$pn and (any((.compatiblePackages//[])[]; if .name? and (.name|type)=="string" then .name==$pkg else (.versions//null) as $v | if ($v|type)=="object" then $v.packageName==$pkg elif ($v|type)=="array" then any($v[]; .packageName?==$pkg) else false end end) or any((.compatibility.packages//[])[]; .package==$pkg))) | (.options//[])[] | select($opt=="" or (.key// "")==$opt or (.name// "")==$opt or (.title// "")==$opt) | (.key // .name // .title) as $k | if .values!=null then (.values|to_entries[]|"\(.key)|\(.value)") elif (.default_value? | type)=="object" and (.default_value | has("value")) then "\($k)|\(.default_value.value)" elif has("default_value") then "\($k)|default_value|null" else "\(.default)|\(.default)" end' "$sourceDir/patches-$patchesVersion.json")
                fi
                Keys=(); Values=()
                for pair in "${pairedOptions[@]}"; do
                  Keys+=("${pair%%|*}")
                  Values+=("${pair##*|}")
                done
                if [ "$package" == "null" ]; then
                  defaultValue=$(jq -r --arg pn "$patchName" --arg opt "$optionsKey" 'first((if type=="array" then . else (.patches//[]) end)[] | select((.compatiblePackages==null) or (.compatibility.kind=="universal")) | select(.name==$pn) | (.options//[])[] | select((.name// "")==$opt or (.key// "")==$opt or (.title// "")==$opt) | if has("default_value") then (.default_value.value // "null") else (.default // "null") end)' $sourceDir/patches-$patchesVersion.json)
                else
                  defaultValue=$(jq -r --arg pkg "$package" --arg pn "$patchName" --arg opt "$optionsKey" '(if type=="array" then . else (.patches//[]) end)[] | select(.name==$pn and (any((.compatiblePackages//[])[]; if .name? and (.name|type)=="string" then .name==$pkg else (.versions//null) as $v | if ($v|type)=="object" then $v.packageName==$pkg elif ($v|type)=="array" then any($v[]; .packageName?==$pkg) else false end end) or any((.compatibility.packages//[])[]; .package==$pkg))) | (.options//[])[] | select(.key==$opt) | if has("default_value") then (if .default_value.value!=null then .default_value.value else "null" end) elif .default!=null then .default else "null" end' $sourceDir/patches-$patchesVersion.json)
                fi
                if [[ "$defaultValue" == "true" || "$defaultValue" == "false" ]]; then
                  if ! printf '%s\n' "${Values[@]}" | grep -q "^true$"; then
                    Keys+=("true")
                    Values+=("true")
                  fi
                  if ! printf '%s\n' "${Values[@]}" | grep -q "^false$"; then
                    Keys+=("false")
                    Values+=("false")
                  fi
                else
                  Keys+=("Custom value")
                  Values+=("")
                fi
              keys=()
              for ((i=0; i<${#Keys[@]}; i++)); do
                [ "${Values[i]}" == "$defaultValue" ] && keys+=("${Keys[i]} (Default)") || keys+=("${Keys[i]}")
              done
              menu keys bButtons Values
              else
                break
              fi
            done
          else
            echo -e "$notice This patch has no configurable options!"; sleep 1
          fi
        else
          break
        fi
      done
    else
      break
    fi
  done
}
