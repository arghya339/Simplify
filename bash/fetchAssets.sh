#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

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
      elif [ "$cli" == "Reseam/reseam" ]; then
        exts=("reseam-linux-x64" ".reseam")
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
    if [ "${repositorySlugs[i]}" == "ReVanced/revanced-patches" ]; then
      [ $prereleases == false ] && requestURL="https://api.revanced.app/v5/patches" || requestURL="https://api.revanced.app/v5/patches/prerelease"
      patchesRelease=$(curl -sL "$requestURL")
      version=$(jq -r '.version | sub("^v"; "")' <<< "$patchesRelease")
      description=$(jq -r '.description' <<< "$patchesRelease")
      downloadURL=$(jq -r '.download_url' <<< "$patchesRelease")
      #signatureDownloadURL=$(jq -r '.signature_download_url' <<< "$patchesRelease")
      fileName=$(basename "$downloadURL")
      assetsName="patches-$version.rvp"
      assetsPath="$sourceDir/$assetsName"
      findFile=$(find "$sourceDir" -type f -name "patches-*.rvp" -print -quit)
      fileBaseName=$(basename "$findFile" 2>/dev/null)
      if [ "$assetsName" != "$fileBaseName" ]; then
        [ -f "$findFile" ] && { echo -e "$notice diffs: $assetsName ~ $fileBaseName"; rm -f "$findFile"; }
        patchesUpdated=true; patchesVersion="$version"; cat <<< "$description" > "$sourceDir/CHANGELOG.md"
        dl "curl" "$downloadURL" "$assetsPath"
      fi
    else
      if [ "${repositorySlugs[i]}" == "$patches" ]; then
        case "$dn" in
          "github.com") dlgh "${repositorySlugs[i]}" "$prereleases" "${exts[i]}" "$sourceDir" ;;
          "gitlab.com") dlglab "${repositorySlugs[i]}" "${exts[i]}" "$sourceDir" ;;
          "codeberg.org") dlcb "${repositorySlugs[i]}" "$prereleases" "${exts[i]}" "$sourceDir" ;;
          "gitea.com") dlgt "${repositorySlugs[i]}" "$prereleases" "${exts[i]}" "$sourceDir" ;;
        esac
      else
        dlgh "${repositorySlugs[i]}" "$prereleases" "${exts[i]}" "$sourceDir"
      fi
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
    elif [ "$cli" == "Reseam/reseam" ]; then
      chmod +x $cliPath
      if [ $isMacOS == true ]; then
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
      elif [ "$cli" == "Reseam/reseam" ]; then
        filePattern=("reseam-*" "patches-*.reseam")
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
