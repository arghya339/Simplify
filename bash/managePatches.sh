#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

managePatches() {
  mapfile -t patchNames < <(jq -r --arg pkg "$package" '.[] | select((.hidden != true) and (any(.compatibility.packages[]?; .package == $pkg) or any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end))) | .name' $sourceDir/patches-$patchesVersion.json)
  mapfile -t patchDescriptions < <(jq -r --arg pkg "$package" '.[] | select((.hidden != true) and (any(.compatibility.packages[]?; .package == $pkg) or any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end))) | (.description | tostring | gsub("\n"; " "))' $sourceDir/patches-$patchesVersion.json)
  mapfile -t compatibleVersions < <(jq -c --arg pkg "$package" '.[] | select((.hidden != true) and (any(.compatibility.packages[]?; .package == $pkg) or any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end))) | ([.compatibility.packages[]? | select(.package == $pkg) | .versions // []] + [.compatiblePackages[]? | select(if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end) | (if .versions? and (.versions|type)=="array" then .versions else .versions.targets? // [] | map(.version) end)]) | flatten' $sourceDir/patches-$patchesVersion.json)
  if [ "$cliv" == "3.1.4" ] || [ "$cli" == "inotia00/revanced-cli-arsclib" ]; then
    mapfile -t excludeds < <(jq -r --arg pkg "$package" '.[] | select(.compatiblePackages[]?.name == $pkg) | .excluded' $sourceDir/patches-$patchesVersion.json)
    patchUses=()
    for ((i=0; i<${#excludeds[@]}; i++)); do
      [ "${excludeds[$i]}" == "false" ] && patchUse=true || patchUse=false
      patchUses+=($patchUse)
    done
  else
  mapfile -t patchUses < <(jq -r --arg pkg "$package" '.[] | select((.hidden != true) and (any(.compatibility.packages[]?; .package == $pkg) or any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end))) | (if .enabled_by_default != null then .enabled_by_default elif .use != null then .use else .default end)' $sourceDir/patches-$patchesVersion.json)
  fi

  if [ "$ShowUniversalPatches" == "true" ]; then
    mapfile -t uPatchNames < <(jq -r '.[] | select((if .compatibility != null then .compatibility.kind == "universal" else .compatiblePackages == null end) and (.hidden != true)) | .name' $sourceDir/patches-$patchesVersion.json)
    mapfile -t uPatchDescriptions < <(jq -r '.[] | select((if .compatibility != null then .compatibility.kind == "universal" else .compatiblePackages == null end) and (.hidden != true)) | .description' $sourceDir/patches-$patchesVersion.json)
    if [ "$cliv" == "3.1.4" ] || [ "$cli" == "inotia00/revanced-cli-arsclib" ]; then
      mapfile -t uExcludeds < <(jq -r '.[] | select(.compatiblePackages == null) .excluded' $sourceDir/patches-$patchesVersion.json)
      uPatchUses=()
      for ((i=0; i<${#uExcludeds[@]}; i++)); do
        [ "${uExcludeds[i]}" == "false" ] && patchUse=true || patchUse=false
        uPatchUses+=($patchUse)
      done
    else
    mapfile -t uPatchUses < <(jq -r '.[] | select((if .compatibility != null then .compatibility.kind == "universal" else .compatiblePackages == null end) and (.hidden != true)) | (if .enabled_by_default != null then .enabled_by_default elif .use != null then .use else .default end)' $sourceDir/patches-$patchesVersion.json)
    fi
  fi

  declare -gA itemsStates
  declare -A itemsDescriptions
  declare -A itemsVersions
  for ((i=0; i<${#patchNames[@]}; i++)); do
    [ "${patchUses[i]}" == "true" ] && patchStates=1 || patchStates=0
    itemsStates["${patchNames[i]}"]=$patchStates
    itemsDescriptions["${patchNames[i]}"]=${patchDescriptions[i]}
    itemsVersions["${patchNames[i]}"]=${compatibleVersions[i]}
  done

  if [ "$ShowUniversalPatches" == "true" ]; then
    for ((i=0; i<${#uPatchNames[@]}; i++)); do
      patchName="${uPatchNames[i]}"
      [ "${uPatchUses[i]}" == "true" ] && patchStates=1 || patchStates=0
      itemsStates["$patchName"]=$patchStates
      itemsDescriptions["$patchName"]="${uPatchDescriptions[i]}"
      itemsVersions["$patchName"]="null"
      patchNames+=("$patchName")
    done
  fi

  declare -A defaultItemsStates
  for key in "${!itemsStates[@]}"; do
    defaultItemsStates["$key"]=${itemsStates["$key"]}
  done

  selectedItems=()
  toggleMenu patchNames itemsStates itemsDescriptions itemsVersions selectedItems || return 1

  for ((i=0; i<${#patchNames[@]}; i++)); do
    patchName="${patchNames[i]}"
    state="${itemsStates["$patchName"]}"
    defaultState="${defaultItemsStates["$patchName"]}"
    [ "$state" -eq "$defaultState" ] && continue
    [ $state -eq 1 ] && { patchStateB=true; excluded=false; } || { patchStateB=false; excluded=true; }
    if [ "$cliv" == "3.1.4" ] || [ "$cli" == "inotia00/revanced-cli-arsclib" ]; then
      patchKey="excluded"; value="$excluded"
    elif [ "$cli" == "MorpheApp/morphe-desktop" ]; then
      patchKey="default"; value="$patchStateB"
    elif [ "$cli" == "Reseam/reseam" ]; then
      patchKey="enabled_by_default"; value="$patchStateB"
    else  # cli_v4.6.2, rv-cli, rvx-cli
      patchKey="use"; value="$patchStateB"
    fi
    isUniversal=$(jq -r --arg pn "$patchName" '[.[] | select(.name == $pn) | if .compatibility != null then .compatibility.kind == "universal" elif .compatiblePackages == null then true else false end] | any' $sourceDir/patches-$patchesVersion.json)
    if [ $isUniversal == true ]; then
      jq --arg pn "$patchName" --arg key "$patchKey" --argjson v "$value" 'map(if .name == $pn and ((if .compatibility != null then .compatibility.kind == "universal" else .compatiblePackages == null end)) then if .compatibility != null then .[$key] = $v elif .use != null then .[$key] = $v else .default = $v end else . end)' "$sourceDir/patches-$patchesVersion.json" > tmp.json && mv tmp.json "$sourceDir/patches-$patchesVersion.json"
    else
      jq --arg pkg "$package" --arg pn "$patchName" --arg key "$patchKey" --argjson v "$value" 'map(if .name == $pn and (any(.compatibility.packages[]?; .package == $pkg) or any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end)) then if .compatibility != null then .[$key] = $v elif .use != null then .[$key] = $v else .default = $v end else . end)' "$sourceDir/patches-$patchesVersion.json" > tmp.json && mv tmp.json "$sourceDir/patches-$patchesVersion.json"
    fi
  done
  return 0
}
