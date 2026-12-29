#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

fetchRvpPatchBundle() {
  [ $prereleases == false ] && requestURL="https://api.revanced.app/v5/patches" || requestURL="https://api.revanced.app/v5/patches/prerelease"
  patchBundleJson=$(curl -sL "$requestURL")
  versionWOv=$(jq -r '.version | sub("^v"; "")' <<< "$patchBundleJson")
  description=$(jq -r '.description' <<< "$patchBundleJson")
  assetsUrl=$(jq -r '.download_url' <<< "$patchBundleJson")
  #signDlUrl=$(jq -r '.signature_download_url' <<< "$patchBundleJson")
  assetsName="patches-$versionWOv.rvp"
  assetsPath="$sourceDir/$assetsName"
  localFilePath=$(find "$sourceDir" -type f -name "patches-*.rvp" -print -quit)
  localFileName=$(basename "$localFilePath" 2>/dev/null)
  if [ "$assetsName" != "$localFileName" ]; then
    [ -f "$localFilePath" ] && { echo -e "$notice diffs: $assetsName ~ $localFileName"; rm -f "$findFile"; }
    patchesUpdated=true; patchesVersion="$versionWOv"; cat <<< "$description" > "$sourceDir/CHANGELOG.md"
    dl "curl" "$assetsUrl" "$assetsPath"
  fi
}

fetchMppPatchBundle() {
  [ $prereleases == false ] && bundlejson=$(sed -E 's/(list)/bundle/g' <<< "$patchesjson") || bundlejson=$(sed -E 's/(list)/bundle/g; s/(main)/dev/g' <<< "$patchesjson")
  patchBundleJson=$(curl -sL "$bundlejson")
  description=$(jq -r '.description' <<< "$patchBundleJson")
  assetsUrl=$(jq -r '.download_url' <<< "$patchBundleJson")
  versionWOv=$(jq -r '.version | sub("^v"; ""; "i")' <<< "$patchBundleJson")
  assetsName=$(basename "$assetsUrl" 2>/dev/null)
  dlSizeM=$(curl -sIL $assetsUrl | grep -i Content-Length | tail -1 | awk '{ printf "%.f\n", $2 / 1024 / 1024 }')
  [ $dlSizeM -lt 25 ] && dlUtil="curl" || dlUtil="aria2"
  assetsNamePattern=$(sed "s/$versionWOv/*/g" <<< "$assetsName")
  assetsPath="$sourceDir/$assetsName"
  localFilePath=$(find "$sourceDir" -type f -iname "$assetsNamePattern" -print -quit)
  localFileName=$(basename $localFilePath 2>/dev/null)
  if [ "$assetsName" != "$localFileName" ]; then
    [ -n "$localFileName" ] && echo -e "$notice diffs: $assetsName ~ $localFileName"
    [ -f "$localFilePath" ] && rm -f "$localFilePath"
    dl "$dlUtil" "$assetsUrl" "$assetsPath"
    patchesUpdated=true; patchesVersion="$versionWOv"; cat <<< "$description" > $sourceDir/CHANGELOG.md
  fi
}

fetchReseamPatchBundle() {
  patchBundleJson=$(curl -sL "https://api.reseam.app/patches.json" | jq -r --argjson pre "$prereleases" '(.releases | del(.[].patches) | map(select(.prerelease == $pre)))[0]')
  version=$(jq -r '.version' <<< "$patchBundleJson")
  description=$(jq -r '.description' <<< "$patchBundleJson")
  assetsUrl=$(jq -r '.download_url' <<< "$patchBundleJson")
  assetsName="patches-${version}.reseam"
  dlSizeM=$(curl -sIL $assetsUrl | grep -i Content-Length | tail -1 | awk '{ printf "%.f\n", $2 / 1024 / 1024 }')
  [ $dlSizeM -lt 25 ] && dlUtil="curl" || dlUtil="aria2"
  assetsPath="$sourceDir/$assetsName"
  localFilePath=$(find "$sourceDir" -type f -iname "*patches-*.reseam" -print -quit)
  localFileName=$(basename $localFilePath 2>/dev/null)
  if [ "$assetsName" != "$localFileName" ]; then
    [ -n "$localFileName" ] && echo -e "$notice diffs: $assetsName ~ $localFileName"
    [ -f "$localFilePath" ] && rm -f "$localFilePath"
    dl "$dlUtil" "$assetsUrl" "$assetsPath"
    patchesUpdated=true; patchesVersion="$version"; cat <<< "$description" > $sourceDir/CHANGELOG.md
  fi
}

fetchAssets() {
  if [ "$cliv" != "null" ]; then
    repositorySlugs=($cli $patches $patches $integrations)
    exts=(".jar" ".jar" ".json" ".apk")
    [ "$cliv" == "3.1.4" ] && dlUrl="https://github.com/inotia00/revanced-cli/releases/download/v3.1.4/revanced-cli-3.1.4-all.jar" || dlUrl="https://github.com/inotia00/revanced-cli/releases/download/v4.6.2/revanced-cli-4.6.2-all.jar"
    assetsPath="$cliDir/$(basename "$dlUrl" 2>/dev/null)"
    [ ! -f "$assetsPath" ] && dl "aria2" "$dlUrl" "$assetsPath"
    assetsPaths=("$assetsPath") && unset assetsPath
  else
    if [ "$cli" == "inotia00/revanced-cli-arsclib" ]; then
      repositorySlugs=($cli $patches $patches $integrations)
      exts=(".jar" ".jar" ".json" ".apk")
    else
      repositorySlugs=($cli $patches)
      if [ "$cli" == "MorpheApp/morphe-desktop" ]; then
        exts=(".jar" ".mpp")
      elif [[ "$cli" == */[Rr]eseam* ]]; then
        if [ "$cli" == "Reseam/reseam" ]; then
          cli_ext="reseam-linux-x64"
        elif [[ "$cli" == arghya339/[Rr]eseam* ]]; then
          if [ $isMacOS == true ]; then
            [ $(uname -m) == "x86_64" ] && cli_ext="reseam-*-macos-x86_64" || cli_ext="reseam-*-macos-arm64"
          else
            [ $(uname -m) == "x86_64" ] && cli_ext="reseam-*-linux-x86_64" || cli_ext="reseam-*-linux-aarch64"
          fi
        else
          if [ $isMacOS == true ]; then
            [ $(uname -m) == "x86_64" ] && cli_ext="reseam-macos-x64" || cli_ext="reseam-macos-arm64"
          else
            [ $(uname -m) == "x86_64" ] && cli_ext="reseam-linux-x64" || cli_ext="reseam-linux-arm64"
          fi
        fi
        exts=("${cli_ext/\*/.\*}" ".reseam")
      elif [ "$cli" == "ReVanced/revanced-cli" ] || [ "$cli" == "inotia00/revanced-cli" ]; then
        exts=(".jar" ".rvp")
      fi
    fi
    case "$CliRelChl" in
      Auto) pre_rel_cli="$prereleases" ;;
      Latest) pre_rel_cli=false ;;
      Pre-release) pre_rel_cli=true ;;
    esac
    [ "$cli" == "ReVanced/revanced-cli" ] && dlgh "${repositorySlugs[0]}" "true" "${exts[0]}" "$cliDir" || dlgh "${repositorySlugs[0]}" "$pre_rel_cli" "${exts[0]}" "$cliDir"
    assetsPaths=("$assetsPath") && unset assetsPath
  fi
  for ((i=1; i<${#repositorySlugs[@]}; i++)); do
    if [ "${repositorySlugs[i]}" == "$patches" ]; then
      if [ "$patches" == "ReVanced/revanced-patches" ]; then
        fetchRvpPatchBundle
      elif [ "$cli" == "MorpheApp/morphe-desktop" ] && [ "$MppBundleFetchMethod" == "PATCH_BUNDLE" ]; then
        fetchMppPatchBundle
      elif [ "$patches" == "Reseam/patches" ] && [ "$ReseamBundleFetchMethod" == "PATCH_BUNDLE" ]; then
        fetchReseamPatchBundle
      else
        case "$dn" in
          "github.com") dlgh "${repositorySlugs[i]}" "$prereleases" "${exts[i]}" "$sourceDir" ;;
          "gitlab.com") dlglab "${repositorySlugs[i]}" "${exts[i]}" "$sourceDir" ;;
          "codeberg.org") dlcb "${repositorySlugs[i]}" "$prereleases" "${exts[i]}" "$sourceDir" ;;
          "gitea.com") dlgt "${repositorySlugs[i]}" "$prereleases" "${exts[i]}" "$sourceDir" ;;
        esac
      fi
    else
      dlgh "${repositorySlugs[i]}" "$prereleases" "${exts[i]}" "$sourceDir"
    fi
    assetsPaths+=("$assetsPath") && unset assetsPath
  done
  if [ "$cliv" != "null" ] || [ "$cli" == "inotia00/revanced-cli-arsclib" ]; then
    cliPath="${assetsPaths[0]}"
    patchesPath="${assetsPaths[1]}"
    patchesJsonPath="${assetsPaths[2]}"
    integrationsPath="${assetsPaths[3]}"
  else
    cliPath="${assetsPaths[0]}"
    patchesPath="${assetsPaths[1]}"
  fi
  patchesJson="$sourceDir/patches.json"
  if [ "$cliv" == "null" ] && [ "$cli" != "inotia00/revanced-cli-arsclib" ]; then
    if [ "$cli" == "inotia00/revanced-cli" ]; then
      java -jar $cliPath patches $patchesPath -p $patchesJson
    elif [[ "$cli" == */[Rr]eseam* ]]; then
      [ -x "$cliPath" ] || chmod +x $cliPath
      if [ $isMacOS == true ] && [ "$cli" == "Reseam/reseam" ]; then
        limactl shell ubuntu -- $cliPath bundle list $patchesPath --json | jq -r '.patches' > $patchesJson
      elif [ $isAndroid == true ]; then
        proot-distro login ubuntu -- bash -c "$cliPath bundle list $patchesPath --json" | jq -r '.patches' > $patchesJson
      else
        $cliPath bundle list $patchesPath --json | jq -r '.patches' > $patchesJson
      fi
    else
      [ "$prereleases" == true ] && patchesjson=$(sed -E 's/(main|revanced-extended|arsclib-old|stable)/dev/g' <<< "$patchesjson")  # replace main, revanced-extended, arsclib-old, or stable with dev
      curl -sL "$patchesjson" | jq -r '.patches' > $patchesJson
      jq 'map(.compatiblePackages |= (if . == null then null else to_entries | map({name: .key, versions: .value}) end))' "$patchesJson" > "tmp.json" && mv "tmp.json" "$patchesJson"  # convert compatiblePackages into array of objects (containing name & versions) instead of a dictionary
    fi
  fi
}

findAssets() {
  if [ "$cliv" != "null" ]; then
    filePattern=("revanced-cli-*-all.jar" "revanced-patches-*.jar" "revanced-integrations-*.apk")
    [ "$cliv" == "3.1.4" ] && assetsPaths=("$cliDir/revanced-cli-3.1.4-all.jar") || assetsPath=("$cliDir/revanced-cli-4.6.2-all.jar")
  else
    if [ "$cli" == "inotia00/revanced-cli-arsclib" ]; then
      filePattern=("revanced-cli-*-all.jar" "revanced-patches-*.jar" "revanced-integrations-*.apk")
    else
      if [ "$cli" == "MorpheApp/morphe-desktop" ]; then
        filePattern=("morphe-desktop-*-all.jar" "patches-*.mpp")
      elif [[ "$cli" == */[Rr]eseam* ]]; then
        filePattern=("reseam-*" "*patches-*.reseam")
      elif [ "$cli" == "ReVanced/revanced-cli" ] || [ "$cli" == "inotia00/revanced-cli" ]; then
        filePattern=("revanced-cli-*-all.jar" "patches-*.rvp")
      fi
    fi
    assetsPaths=("$(find "$cliDir" -type f -name "${filePattern[0]}" -print -quit)")
  fi
  for ((i=1; i<${#filePattern[@]}; i++)); do
    assetsPaths+=("$(find "$sourceDir" -type f -name "${filePattern[i]}" -print -quit)")
  done
  if [ "$cliv" != "null" ] || [ "$cli" == "inotia00/revanced-cli-arsclib" ]; then
    cliPath="${assetsPaths[0]}"
    patchesPath="${assetsPaths[1]}"
    integrationsPath="${assetsPaths[2]}"
  else
    cliPath="${assetsPaths[0]}"
    patchesPath="${assetsPaths[1]}"
  fi
}
