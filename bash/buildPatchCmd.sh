#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

buildPatchCmd() {
  if [ "$ShowUniversalPatches" == true ]; then
    mapfile -t patchesNotHaveOptions < <(jq -r --arg pkg "$package" '.[] | select((.compatiblePackages == null) or any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end)) | select(.options | length == 0) | .name' $sourceDir/patches-$patchesVersion.json)
    mapfile -t patchesContainOptions < <(jq -r --arg pkg "$package" '.[] | select((.compatiblePackages == null) or any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end)) | select(.options | length > 0) | .name' $sourceDir/patches-$patchesVersion.json)
    mapfile -t disabledPatches < <(jq -r --arg pkg "$package" '.[] | select((.compatiblePackages == null) or any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end)) | select((if .use != null then .use else .default end) == false) | .name' $sourceDir/patches-$patchesVersion.json)
  else
    mapfile -t patchesNotHaveOptions < <(jq -r --arg pkg "$package" '.[] | select(any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end)) | select(.options | length == 0) | .name' $sourceDir/patches-$patchesVersion.json)
    mapfile -t patchesContainOptions < <(jq -r --arg pkg "$package" '.[] | select(any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end)) | select(.options | length > 0) | .name' "$sourceDir/patches-$patchesVersion.json")
    mapfile -t disabledPatches < <(jq -r --arg pkg "$package" '.[] | select(any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end)) | select((if .use != null then .use else .default end) == false) | .name' $sourceDir/patches-$patchesVersion.json)
  fi

  selectedPatchesContainOptions=(); selectedPatchesNotHaveOptions=()
  for ((i=0; i<${#selectedItems[@]}; i++)); do
    selectedItem="${selectedItems[i]}"
    for ((j=0; j<${#patchesContainOptions[@]}; j++)); do
      [ "$selectedItem" == "${patchesContainOptions[j]}" ] && selectedPatchesContainOptions+=("${patchesContainOptions[j]}")
    done
    for ((k=0; k<${#patchesNotHaveOptions[@]}; k++)); do
      [ "$selectedItem" == "${patchesNotHaveOptions[k]}" ] && selectedPatchesNotHaveOptions+=("${patchesNotHaveOptions[k]}")
    done
  done

  patcherArgs=()
  for name in "${selectedPatchesNotHaveOptions[@]}"; do
    if [ "$cliv" != "null" ]; then
      patcherArgs+=("-i" "$name")
    elif [ "$cli" == "ReVanced/revanced-cli" ] || [ "$cli" == "inotia00/revanced-cli" ] || [ "$cli" == "MorpheApp/morphe-desktop" ]; then
      patcherArgs+=("-e" "$name")
    elif [ "$cli" == "Reseam/reseam" ]; then
      patcherArgs+=("--enable" "$name")
    fi
  done
  for name in "${disabledPatches[@]}"; do
    if [ "$cliv" != "null" ]; then
      patcherArgs+=("-e" "$name")
    elif [ "$cli" == "ReVanced/revanced-cli" ] || [ "$cli" == "inotia00/revanced-cli" ] || [ "$cli" == "MorpheApp/morphe-desktop" ]; then
      patcherArgs+=("-d" "$name")
    elif [ "$cli" == "Reseam/reseam" ]; then
      patcherArgs+=("--disable" "$name")
    fi
  done
  for ((i=0; i<${#selectedPatchesContainOptions[@]}; i++)); do
    patchName="${selectedPatchesContainOptions[i]}"
    if [ "$cliv" != "null" ]; then
      patcherArgs+=("-i" "$patchName")
    elif [ "$cli" == "ReVanced/revanced-cli" ] || [ "$cli" == "inotia00/revanced-cli" ] || [ "$cli" == "MorpheApp/morphe-desktop" ]; then
      patcherArgs+=("-e" "$patchName")
    elif [ "$cli" == "Reseam/reseam" ]; then
      patcherArgs+=("--enable" "$patchName")
    fi
    isUniversal=$(jq -r --arg pn "$patchName" '.[] | select(.name == $pn) | if .compatiblePackages == null then "true" else "false" end' $sourceDir/patches-$patchesVersion.json)
    if [ $ShowUniversalPatches == true ]; then
      mapfile -t keys < <(jq -r --arg pn "$patchName" '.[] | select(.name == $pn) | .options[] | (if .key then .key else .name end)' $sourceDir/patches-$patchesVersion.json)
    else
      mapfile -t keys < <(jq -r --arg pkg "$package" --arg pn "$patchName" '.[] | select(any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end)) | select(.name == $pn) | .options[] | (if .key then .key else .name end)' $sourceDir/patches-$patchesVersion.json)
    fi
    for key in "${keys[@]}"; do
      if [ $isUniversal == true ]; then
        val=$(jq -r --arg pn "$patchName" --arg k "$key" '.[] | select(.name == $pn) | .options[] | select((.name // "") == $k or (.key // "") == $k or (.title // "") == $k) | .default' $sourceDir/patches-$patchesVersion.json)
      else
        val=$(jq -r --arg pkg "$package" --arg pn "$patchName" --arg k "$key" '.[] | select(any(.compatiblePackages[]?; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end)) | select(.name == $pn) | .options[] | select((.name // "") == $k or (.key // "") == $k or (.title // "") == $k) | .default' $sourceDir/patches-$patchesVersion.json)
      fi
      if [[ "$cliv" == "null" && "$cli" =~ ^(ReVanced/revanced-cli|inotia00/revanced-cli|MorpheApp/morphe-desktop)$ ]]; then
        patcherArgs+=("-O$key=$val")
      elif [ "$cli" == "Reseam/reseam" ]; then
        patcherArgs+=("--option" "${patchName}.$key=$val")
      fi
    done
  done

  [ "$cli" != "Reseam/reseam" ] && ptchrArgs=("$java")
  [ -n "$JvmHeapSize" ] && ptchrArgs+=("-Xmx${JvmHeapSize}M")
  if [ "$cli" == "Reseam/reseam" ]; then
    if [ $isMacOS == true ]; then
      ptchrArgs=("limactl" "shell" "ubuntu" "--" "$cliPath")
    elif [ $isAndroid == true ]; then
      ptchrArgs=("proot-distro" "login" "ubuntu" "--" "$cliPath")
    else
      ptchrArgs=("$cliPath")
    fi
  else
    ptchrArgs+=("-jar" "$cliPath")
  fi
  if [ "$cliv" != "null" ]; then
    [ "$cli" == "inotia00/revanced-cli-arsclib" ] && ptchrArgs+=("-b" "$patchesPath") || ptchrArgs+=("patch" "-b" "$patchesPath")
  elif [ "$cli" == "ReVanced/revanced-cli" ] || [ "$cli" == "inotia00/revanced-cli" ] || [ "$cli" == "MorpheApp/morphe-desktop" ]; then
    ptchrArgs+=("patch" "-p" "$patchesPath")
    [ "$cli" == "ReVanced/revanced-cli" ] && ptchrArgs+=("-b")  # --bypass-verification
  elif [ "$cli" == "Reseam/reseam" ]; then
    chmod +x "$cliPath"
    if [ $isMacOS == true ]; then
      signerKey=$(limactl shell ubuntu -- $cliPath bundle list $patchesPath | grep signer | awk '{print $2}')
    elif [ $isAndroid == true ]; then
      signerKey=$(proot-distro login ubuntu -- bash -c "$cliPath bundle list $patchesPath" | grep signer | awk '{print $2}')
    else
      signerKey=$($cliPath bundle list $patchesPath | grep signer | awk '{print $2}')
    fi
    ptchrArgs+=("patch" "--bundle" "$patchesPath" "--trust" "$signerKey")
  fi
  ptchrArgs+=("${patcherArgs[@]}")
  if [ "$cli" == "inotia00/revanced-cli-arsclib" ]; then
    ptchrArgs+=("-a" "$stockAPK" "-o" "$SimplUsr" "-c" "--experimental")
  elif [ "$cli" == "Reseam/reseam" ]; then
    if [ $isMacOS == true ]; then
      ptchrArgs+=("$stockAPK" "--output" "$simplGuest/$(basename "$patchedAPK")" "--ignore-versions")
    else
      ptchrArgs+=("$stockAPK" "--output" "$patchedAPK" "--ignore-versions")
    fi
  else
    ptchrArgs+=("$stockAPK" "-o" "$patchedAPK" "-f")
  fi
  ([ "$cli" != "inotia00/revanced-cli-arsclib" ] && [ "$cli" != "MorpheApp/morphe-desktop" ] && [ "$cli" != "Reseam/reseam" ]) && ptchrArgs+=("--purge")
  [ "$cliv" != "null" ] && ptchrArgs+=("-m" "$integrationsPath" "--options" "$sourceDir/options.json")
  ([ $cli == "inotia00/revanced-cli" ] && [ -n "$ripLib" ]) && ptchrArgs+=("$ripLib")
  if [ $cli == "MorpheApp/morphe-desktop" ]; then
    [ -n "$stripLibs" ] && ptchrArgs+=("$stripLibs")
    [ $ContinueOnError == true ] && ptchrArgs+=("--continue-on-error=true")
  fi
  ([ "$cli" == "Reseam/reseam" ] && [ -n "$keepLib" ]) && ptchrArgs+=("$keepLib")
  ([ $isAndroid == true ] && [ "$cli" != "inotia00/revanced-cli-arsclib" ] && [ "$cli" != "MorpheApp/morphe-desktop" ] && [ "$cli" != "Reseam/reseam" ]) && ptchrArgs+=("--custom-aapt2-binary=$PREFIX/bin/aapt2")

  if [ -f "$simplifyNext/ks.keystore" ]; then
    if [ -f "$simplifyNext/ks.json" ]; then
      alias=$(jq -r '.alias' "$simplifyNext/ks.json")
      CN=$(jq -r '.CN' "$simplifyNext/ks.json")
      keypass=$(jq -r '.keypass' "$simplifyNext/ks.json")
      storepass=$(jq -r '.storepass' "$simplifyNext/ks.json")
      ptchrArgs+=("--keystore" "$simplifyNext/ks.keystore" "--keystore-entry-alias" "$alias" "--signer" "$CN" "--keystore-entry-password" "$keypass" "--keystore-password" "$storepass")
    else
      ptchrArgs+=("--keystore" "$simplifyNext/ks.keystore" "--keystore-entry-alias" "ReVancedKey" "--signer" "arghya339" "--keystore-entry-password" "123456" "--keystore-password" "123456")
    fi
  elif [ -f "$simplifyNext/ks.p12" ]; then
    if [ -f "$simplifyNext/ks.json" ]; then
      storepass=$(jq -r '.storepass' "$simplifyNext/ks.json")
      ptchrArgs+=(--keystore "$simplifyNext/ks.p12" --keystore-password  "$storepass")
    else
      ptchrArgs+=(--keystore "$simplifyNext/ks.p12" --keystore-password  "123456")
    fi
  fi
}
