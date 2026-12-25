#!/usr/bin/env bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

shopt -s extglob

readonly good="\033[92;1m[✔]\033[0m"
readonly bad="\033[91;1m[✘]\033[0m"
readonly info="\033[94;1m[i]\033[0m"
readonly running="\033[37;1m[~]\033[0m"
readonly notice="\033[93;1m[!]\033[0m"
readonly question="\033[93;1m[?]\033[0m"

Green="\033[92m"
BoldGreen="\033[92;1m"
Red="\033[91m"
Blue="\033[94m"
Cyan="\033[96m"
White="\033[37m"
whiteBG="\e[47m\e[30m"
Yellow="\033[93m"
Reset="\033[0m"

checkInternet() {
  if ping -c 1 -W 2 8.8.8.8 >/dev/null 2>&1; then
    return
  else
    echo -e "$bad ${Red}No Internet Connection available!${Reset}"
    return 1
  fi
}

isAndroid=false; isMacOS=false; isFedora=false; isBazzite=false isDebian=false; isArchLinux=false; isOpenSUSE=false; isAlpine=false; scripts=(Utils menu confirmPrompt)
if [[ "$(uname)" == "Darwin" ]]; then
  isMacOS=true; scripts+=(macOS adbInstall)
elif [[ -d "/sdcard" ]] && [[ -d "/system" ]]; then
  isAndroid=true; scripts+=(Termux)
elif [[ -f "/etc/os-release" ]]; then
  if grep -qi "debian" /etc/os-release 2>/dev/null; then
    isDebian=true; scripts+=(Debian adbInstall)
    curl -V &>/dev/null || { echo -e "$running Installing curl package.."; sudo apt update &>/dev/null; sudo apt install curl -y &>/dev/null; }
  elif grep -qi "arch" /etc/os-release 2>/dev/null; then
    isArchLinux=true; scripts+=(Arch adbInstall)
  elif grep -qi "bazzite" /etc/os-release 2>/dev/null; then
    isBazzite=true; scripts+=(Bazzite adbInstall)
  elif grep -qi "fedora" /etc/os-release 2>/dev/null; then
    isFedora=true; scripts+=(Fedora adbInstall)
  elif grep -qi "opensuse" /etc/os-release 2>/dev/null; then
    isOpenSUSE=true; scripts+=(openSUSE adbInstall)
  elif grep -qi "alpine" /etc/os-release 2>/dev/null; then
    isAlpine=true; scripts+=(Alpine adbInstall)
    curl -V &>/dev/null || { echo -e "$running Installing curl package.."; sudo apk update &>/dev/null; sudo apk add curl &>/dev/null; }
  fi
fi

read rows cols < <(stty size)
APKM_REST_API_URL="https://www.apkmirror.com/wp-json/apkm/v1/app_exists/"
AUTH_TOKEN="YXBpLXRvb2xib3gtZm9yLWdvb2dsZS1wbGF5OkNiVVcgQVVMZyBNRVJXIHU4M3IgS0s0SCBEbmJL"
[ $isAndroid == true ] && Download="/sdcard/Download" || Download="$HOME/Downloads"
simplifyNext="$HOME/.Simplify/Next"
[ -d "$HOME/Simplify" ] && mv ~/Simplify ~/.Simplify  # Temporary: Hides script folder from $HOME
[ $isAndroid == true ] && SimplUsr="/sdcard/Simplify" || SimplUsr="$Download/Simplify"
mkdir -p $simplifyNext
[ $isAndroid == false ] && mkdir -p $SimplUsr
POST_INSTALL="$simplifyNext/POST_INSTALL"
[ $isAndroid == true ] && mkdir -p $POST_INSTALL
simplifyNextJson="$simplifyNext/simplifyNext.json"
isDevArchSuptByReseamCli=false
if [ $isAndroid == true ]; then
  [ $(getprop ro.product.cpu.abi) == "x86_64" ] && isDevArchSuptByReseamCli=true
else
  [ $(uname -m) == "x86_64" ] && isDevArchSuptByReseamCli=true
fi
eButtons=("<Select>" "<Exit>")
bButtons=("<Select>" "<Back>")
edbButtons=("<Edit>" "<Done>" "<Back>")
ebButtons=("<Edit>" "<Back>")
ynButtons=("<Yes>" "<No>")
tfButtons=("<true>" "<false>")

config() {
  key="$1"
  value="$2"
  jsonFile="$3"

  [ -z "$jsonFile" ] && jsonFile="$simplifyNextJson"

  [ ! -f "$jsonFile" ] && jq -n "{}" > "$jsonFile"
  jq --arg key "$key" --arg value "$value" '.[$key] = $value' "$jsonFile" > temp.json && mv temp.json "$jsonFile"
}

dl() {
  dlUtility=${1:-curl}
  dlUrl=$2
  filePath=$3
  fileName=$(basename $filePath 2>/dev/null)
  dirPath=$(dirname "$filePath" 2>/dev/null)

  echo -e "$running Downloading ${Red}$fileName${Reset} from ${Blue}$dlUrl${Reset}"
  while true; do
    if [ "$dlUtility" == "curl" ]; then
      curl -L ${dohArg[@]} -C - --progress-bar -o "$filePath" "$dlUrl"
      dlExitStatus=$?
    elif [ "$dlUtility" == "aria2" ]; then
      ariaCmd=(aria2c -x 16 -s 16 --console-log-level=error --summary-interval=0 --download-result=hide -c -o "$fileName" -d "$dirPath" "$dlUrl" ${ipArg[@]})
      [ $isMacOS == true ] && ariaCmd+=("--ca-certificate=\"/etc/ssl/cert.pem\"")
      eval "${ariaCmd[*]}"
      dlExitStatus=$?
      echo
    fi
    [ $dlExitStatus -eq 0 ] && break || { echo -e "$bad ${Red}Download failed! retrying in 5 seconds..${Reset}"; sleep 5; }
  done
}

scripts+=(preferences art symbol ghAuth fetchAssets dlGitHost fetchAppsInfo portSelection resetSelection viewPatches workflow APKMdl fileSelector toggleMenu managePatches editOptions editOptionsJson buildPatchCmd ieSelections patchedApps dlPatchedApps)
run() {
  if [ $isAndroid == true ]; then
    [ ! -f "$PREFIX/bin/simplifyx" ] && ln -s ~/.simplifyx.sh $PREFIX/bin/simplifyx
  elif [ $isMacOS == true ]; then
    [ ! -f "/usr/local/bin/simplifyx" ] && ln -s $HOME/.simplifyx.sh /usr/local/bin/simplifyx
  else
    [ ! -f "/usr/local/bin/simplifyx" ] && sudo ln -s $HOME/.simplifyx.sh /usr/local/bin/simplifyx
  fi
  [ ! -x $HOME/.simplifyx.sh ] && chmod +x $HOME/.simplifyx.sh

  [ $isAndroid == true ] && source $simplifyNext/apkInstall.sh
  for ((c=0; c<${#scripts[@]}; c++)); do
    script="${scripts[c]}"
    source $simplifyNext/$script.sh
  done
}

[ -f "$simplifyNext/.version" ] && localVersion=$(cat "$simplifyNext/.version") || localVersion=
checkInternet &>/dev/null && remoteVersion=$(curl -sL "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/next/bash/.version") || remoteVersion="$localVersion"
updates() {
  curl -sL -o "$simplifyNext/.version" "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/next/bash/.version"
  curl -sL -o "$simplifyNext/CHANGELOG.md" "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/next/bash/CHANGELOG.md"
  curl -sL -o "$HOME/.simplifyx.sh" "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/next/bash/simplifyx.sh"
  if [ $isAndroid == true ]; then
    [ ! -f "$PREFIX/bin/simplifyx" ] && ln -s ~/.simplifyx.sh $PREFIX/bin/simplifyx
  elif [ $isMacOS == true ]; then
    [ ! -f "/usr/local/bin/simplifyx" ] && ln -s $HOME/.simplifyx.sh /usr/local/bin/simplifyx
  else
    [ ! -f "/usr/local/bin/simplifyx" ] && sudo ln -s $HOME/.simplifyx.sh /usr/local/bin/simplifyx
  fi
  [ ! -x $HOME/.simplifyx.sh ] && chmod +x $HOME/.simplifyx.sh

  [ $isAndroid == true ] && { curl -sL -o "$simplifyNext/apkInstall.sh" "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/main/Termux/apkInstall.sh" && source $simplifyNext/apkInstall.sh; }
  for ((c=0; c<${#scripts[@]}; c++)); do
    script="${scripts[c]}"
    curl -sL -o "$simplifyNext/$script.sh" "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/next/bash/$script.sh"
    source $simplifyNext/$script.sh
  done

  curl -sL -o "$simplifyNext/apkMount.sh" "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/main/Termux/apkMount.sh"
  [ ! -f "$simplifyNext/done.mp3" ] && curl -sL -o "$simplifyNext/done.mp3" "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/next/.res/raw/done.mp3"
  [ ! -f "$simplifyNext/error.mp3" ] && curl -sL -o "$simplifyNext/error.mp3" "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/next/.res/raw/error.mp3"
}
[ -f "$simplifyNextJson" ] && AutoUpdatesScript=$(jq -r '.AutoUpdatesScript' "$simplifyNextJson" 2>/dev/null) || AutoUpdatesScript=true
if [ "$AutoUpdatesScript" == true ]; then
  [ "$remoteVersion" != "$localVersion" ] && { checkInternet && updates && localVersion="$remoteVersion"; } || run
else
  run
fi
[ ! -f "$simplifyNext/sources.json" ] && curl -sL -o "$simplifyNext/sources.json" "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/next/sources.json"

[ $isMacOS == true ] && memSize=$(sysctl -n hw.memsize | awk '{printf "%.0f\n", $1/1024^3}') || memSize=$(free | awk '/Mem:/ {printf "%.1f\n", $2/1048576}')
crVersion=$(curl -sL "https://chromiumdash.appspot.com/fetch_releases?channel=Stable&platform=Android&num=1" | jq -r '.[0].version')
USER_AGENT="Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$crVersion Mobile Safari/537.36"

APKEditorPath=$(find "$simplifyNext" -type f -name "APKEditor-*.jar" -print -quit)
if [ -f "$APKEditorPath" ]; then
  ([ $AutoUpdateAPKEditor == true ] && checkInternet &>/dev/null) && { dlgh "REAndroid/APKEditor" "false" ".jar" "$simplifyNext" && APKEditorPath="$assetsPath" && unset "$assetsPath"; }
else
  checkInternet &>/dev/null && { dlgh "REAndroid/APKEditor" "false" ".jar" "$simplifyNext" && APKEditorPath="$assetsPath" && unset "$assetsPath"; }
fi

branding() {
  base=${1:-branding}
  ([ ! -d "$SimplUsr/.$base" ] && [ ! -f "$SimplUsr/$base.zip" ]) && { checkInternet && dl "curl" "https://github.com/arghya339/Simplify/releases/download/all/$base.zip" "$SimplUsr/$base.zip"; }
  if [ -f "$SimplUsr/$base.zip" ] && [ ! -d "$SimplUsr/.$base" ]; then
    echo -e "$running Extrcting ${Red}$base.zip${Reset} to $SimplUsr dir.."
    pv "$SimplUsr/$base.zip" | bsdtar -xof - -C "$SimplUsr/" --no-same-owner --no-same-permissions
    mv "$SimplUsr/$base" "$SimplUsr/.$base"  # Rename branding dir to .branding to hide it from file Gallery
  fi
  ([ -d "$SimplUsr/.$base" ] && [ -f "$SimplUsr/$base.zip" ]) && rm -f "$SimplUsr/$base.zip"
}

if [ $isAndroid == true ] && { [ $su == true ] || rish -c "id" &>/dev/null || adb -s $(adb devices 2>/dev/null | grep "device$" | awk '{print $1}' | tail -1) shell "id" &>/dev/null; }; then
  if [ -n "$(find "$POST_INSTALL" -mindepth 1 -type f -o -type d -o -type l 2>/dev/null)" ]; then
    filePath="$(find "$POST_INSTALL" -maxdepth 1 -type f -print -quit)"
    [ $isAndroid == true ] && { apkInstall "$filePath" "" && rm -f "$filePath"; } || { adbInstall "$filePath" "" && rm -f "$filePath"; }
  fi
fi

[ $EnableStartupAnimation == true ] && { printf '\033[?25l' && printArt && sleep $StartupAnimationDuration && printf '\033[?25h'; }

selected_src=0
while true; do
  sources=($(jq -r '.[].source' $simplifyNext/sources.json))
  patches_repo=($(jq -r '.[].patches' $simplifyNext/sources.json))
  sources+=("Add Sources" Apps "Download Patched Apps" Settings); patches_repo+=("Add Custom Patches Sources" "Manage Patched Apps" "Download Patched Apps" "SimplifyNext Settings")
  menu sources eButtons patches_repo "" "$selected_src"
    selected_src=$selected_option_idx
    source="${sources[selected_src]}"
    echo "selected: $source"
    if [ "$source" == "Settings" ]; then
      configure
    elif [ "$source" == "Download Patched Apps" ]; then
      viewDlPatchedApps
    elif [ "$source" == "Apps" ]; then
      ([ -f "$simplifyNext/patchedApps.json" ] && [ $(jq '. | length' $simplifyNext/patchedApps.json) -gt 0 ]) && viewPatchedApps
    elif [ "$source" == "Add Sources" ]; then
      read -r -p "patchesSource: " -i "https://github.com/MorpheApp/morphe-patches" -e patchesSource
      woProt="${patchesSource#*://}"; ptchRepoSlug="${woProt#*/}"; dn="${woProt%%/*}"
      read -r -p "displayName: " -i "${ptchRepoSlug/\//-}" -e displayName
      displayName=$(sed 's/ /-/g' <<< "$displayName")
      cliOpt=("Reseam/reseam" "MorpheApp/morphe-desktop" "inotia00/revanced-cli" "ReVanced/revanced-cli" "inotia00/revanced-cli-4.6.2" "inotia00/revanced-cli-3.1.4" "inotia00/revanced-cli-arsclib")
      cliDesc=(latest latest latest latest v4.6.2 v3.1.4 latest)
      cliSources=("Reseam/reseam" "MorpheApp/morphe-desktop" "inotia00/revanced-cli" "ReVanced/revanced-cli" "inotia00/revanced-cli" "inotia00/revanced-cli" "inotia00/revanced-cli-arsclib")
      cliVersions=("null" "null" "null" "null" "4.6.2" "3.1.4" "null")
      if menu cliOpt bButtons cliDesc "" 1; then
        cliSource="${cliSources[selected_option_idx]}"
        cliVersion="${cliVersions[selected_option_idx]}"
      fi
      if [ "$cliVersion" == "null" ]; then
        owners=(custom)
        ([ "$cliSource" == "ReVanced/revanced-cli" ] && checkInternet) && owners+=($(curl -sL ${ghAuthH} "https://api.github.com/repos/arghya339/ReVanced-Patch-Bundles/contents/patch-bundles?ref=bundles" | jq -r '.[].name | sub("-patch-bundles$"; "")'))
        if menu owners bButtons; then
          owner="${owners[selected_option_idx]}"
          case "$owner" in
            custom)
              if [ "$cliSource" == "Reseam/reseam" ]; then
                  patchesList=null
              elif [ "$cliSource" == "ReVanced/revanced-cli" ]; then
                patchesList="https://api.revanced.app/v4/patches/list"
              elif [ "$cliSource" == "inotia00/revanced-cli" ] || [ "$cliSource" == "inotia00/revanced-cli-arsclib" ]; then
                patchesList="https://raw.githubusercontent.com/${ptchRepoSlug}/refs/heads/main/patches.json"
              else
                case "$dn" in
                  "github.com") patchesList="https://raw.githubusercontent.com/${ptchRepoSlug}/refs/heads/main/patches-list.json" ;;
                  "gitlab.com") patchesList="https://gitlab.com/${ptchRepoSlug}/-/raw/main/patches-list.json" ;;
                  "codeberg.org") patchesList="https://codeberg.org/${ptchRepoSlug}/raw/branch/main/patches-list.json" ;;
                  "gitea.com") patchesList="https://gitea.com/${ptchRepoSlug}/raw/branch/main/patches-list.json" ;;
                esac
              fi
              read -r -p "patchesjson: " -i "$patchesList" -e patchesjson ;;
            *) patchesjson="https://raw.githubusercontent.com/arghya339/ReVanced-Patch-Bundles/refs/heads/bundles/patch-bundles/${owner}-patch-bundles/${owner}-stable-patches-list.json" ;;
          esac
        fi
      else
        patchesjson=null
      fi
      [ -z "$patchesjson" ] && patchesjson=null
      if [ $cliVersion != "null" ] || [ "$cliSource" == "inotia00/revanced-cli-arsclib" ]; then
        read -r -p "integrationsSource: " -i "${ptchRepoSlug%%/*}/revanced-integrations" -e integrationsSource
      else
        integrationsSource=null
      fi
      if [ "$cliSource" == "ReVanced/revanced-cli" ]; then
        gmsSource="ReVanced/GmsCore"
      elif [ "$cliSource" == "Reseam/reseam" ]; then
        gmsSource="Reseam/gmscore"
      else
        gmsSource="MorpheApp/MicroG-RE"
      fi
      read -r -p "microgSource: " -i "$gmsSource" -e microgSource
      [ -z "$microgSource" ] && microgSource=null
      prereleases=false
      checkInternet && autoupdates=true || autoUpdates=false
      [ "$cliSource" == "inotia00/revanced-cli-arsclib" ] && arsclib=true || arsclib=false
      newSource=$(jq << EOF
  {
    "source": "$displayName",
    "cli": "$cliSource",
    "patches": "$patchesSource",
    "patchesjson": "$patchesjson",
    "integrations": "$integrationsSource",
    "microg": "$microgSource",
    "prereleases": $prereleases,
    "autoupdates": $autoupdates,
    "cliv": "$cliVersion",
    "arsclib": $arsclib
  }
EOF
)
      jq <<< "$newSource"
      if confirmPrompt "Would you like to add “${displayName}” source to sources.json?" ynButtons; then
        jq --argjson new "$newSource" 'if any(.[]; .source == $new.source) then . else . + [$new] end' $simplifyNext/sources.json > tmp.json && mv tmp.json $simplifyNext/sources.json
        echo -e "$good Source “${displayName}” has been added successfully."
      fi
      continue
    else
      autoupdates=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .autoupdates' $simplifyNext/sources.json)
      cli=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .cli' $simplifyNext/sources.json)
      patches_repo=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .patches' $simplifyNext/sources.json)
      woProt="${patches_repo#*://}"; patches="${woProt#*/}"; dn="${woProt%%/*}"
      patchesjson=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .patchesjson' $simplifyNext/sources.json)
      integrations=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .integrations' $simplifyNext/sources.json)
      microg=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .microg' $simplifyNext/sources.json)
      prereleases=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .prereleases' $simplifyNext/sources.json)
      cliv=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .cliv' $simplifyNext/sources.json)
      arsclib=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .arsclib' $simplifyNext/sources.json)
      cliDir="$simplifyNext/${cli/\//-}"
      [ "$cliv" != "null" ] && cliDir+="-$cliv"
      sourceDir="$simplifyNext/$source"
      mkdir -p $cliDir $sourceDir
      if [ "$cli" == "Reseam/reseam" ]; then
        [ $isDevArchSuptByReseamCli == true ] || continue
        if [ $isMacOS == true ]; then
          initLimaVm
          #simplGuest="/home/${USER}.guest/Simplify"
          simplGuest="$(limactl shell ubuntu -- bash -c '(cd $HOME && pwd)')/Simplify"
        elif [ $isAndroid == true ]; then
          initProotDistro
        fi
      fi
      patchesUpdated=false
      [ "$autoupdates" == "true" ] && { checkInternet && fetchAssets || findAssets; } || findAssets
      [ "$patchesUpdated" == "true" ] && fetchAppsInfo || patchesVersion=$(ls $sourceDir/patches-*.json | xargs -n 1 basename | sed -E 's/^patches-|.json$//g')
      sourceOptions=("View Changelog" "Patch App" "Use Pre-releases" "Auto Updates" "Manually Updating" "View Patches" "Display Name" "Source Code" "Delete Source")
      [ "$microg" != "null" ] && sourceOptions+=("Install MicroG")
      [ "$cliv" == "null" ] && sourceOptions+=("Import Assets")
      ([ "$cli" == "MorpheApp/morphe-desktop" ] && [ $isAndroid == false ]) && sourceOptions+=("Launch GUI")
      [ $isAndroid == false ] && sourceOptions+=("Build Patches")
      ([ "$patches" == "inotia00/revanced-patches" ] || [ "$patches" == "anddea/revanced-patches" ]) && branding
      [ "$patches" == "ReVanced/revanced-patches" ] && branding "revanced_branding"
      [ "$patches" == "MorpheApp/morphe-patches" ] && branding "morphe_branding"
      selected_src_opt=0
      while true; do
        if menu sourceOptions bButtons "" "" "$selected_src_opt"; then
          selected_src_opt=$selected_option_idx
          sourceOption="${sourceOptions[selected_src_opt]}"
          case "$sourceOption" in
            "View Changelog") glow < $sourceDir/CHANGELOG.md ;;
            "Patch App")
              if [ "$cli" == "MorpheApp/morphe-desktop" ]; then
                cliVersion=$(ls $cliDir/*-desktop-*-all.jar | xargs -n 1 basename | sed -E 's/.*-desktop-|-all\.jar$//g')
              elif [ "$cli" == "Reseam/reseam" ]; then
                cliVersion=$(ls $cliDir/reseam-* | xargs -n 1 basename | sed -E 's/reseam-*//g')
              else
                cliVersion=$(ls $cliDir/*-cli-*-all.jar | xargs -n 1 basename | sed -E 's/.*-cli-|-all\.jar$//g')
              fi
              [ "$integrations" != "null" ] && integrationsVersion=$(ls $sourceDir/revanced-integrations-*.apk | xargs -n 1 basename | sed -E 's/^revanced-integrations-|\.apk$//g')
              packages=($(jq -r '.[].package' $sourceDir/apps.json))
              mapfile -t names < <(jq -r '.[].name' $sourceDir/apps.json)
              links=($(jq -r '.[].link' $sourceDir/apps.json))
              selected_pkg=0
              while true; do
                if menu names bButtons packages "" $selected_pkg; then
                  selected_pkg=$selected_option_idx
                  package="${packages[selected_pkg]}"
                  appName="${names[selected_pkg]}"
                  link="${links[selected_pkg]}"
                  echo "selected: $appName"
                  patchingWorkflow
                else
                  break
                fi
              done
              ;;
            "Use Pre-releases")
              prereleases=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .prereleases' $simplifyNext/sources.json)
              pButtons=("<true>" "<false>"); confirmPrompt "Use Pre-releases" "pButtons" "$prereleases" && prereleases=true || prereleases=false
              jq --arg source "$source" --argjson pre "$prereleases" 'map(if .source == $source then .prereleases = $pre else . end)' $simplifyNext/sources.json > tmp.json && mv tmp.json $simplifyNext/sources.json
              checkInternet && fetchAssets
              [ "$patchesUpdated" == "true" ] && fetchAppsInfo || patchesVersion=$(ls $sourceDir/patches-*.json | xargs -n 1 basename | sed -E 's/^patches-|.json$//g')
              patchesUpdated=false
              ;;
            "Auto Updates")
              autoupdates=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .autoupdates' $simplifyNext/sources.json)
              pButtons=("<true>" "<false>"); confirmPrompt "Auto Updates" "pButtons" "$autoupdates" && autoupdates=true || autoupdates=false
              jq --arg source "$source" --argjson aup "$autoupdates" 'map(if .source == $source then .autoupdates = $aup else . end)' $simplifyNext/sources.json > tmp.json && mv tmp.json $simplifyNext/sources.json
              if [ "$autoupdates" == "true" ]; then
                checkInternet && fetchAssets
                [ "$patchesUpdated" == "true" ] && { checkInternet && fetchAppsInfo; } || patchesVersion=$(ls $sourceDir/patches-*.json | xargs -n 1 basename | sed -E 's/^patches-|.json$//g')
                patchesUpdated=false
              fi
              ;;
            "Manually Updating")
              checkInternet && fetchAssets
              [ "$patchesUpdated" == "true" ] && { checkInternet && fetchAppsInfo; } || patchesVersion=$(ls $sourceDir/patches-*.json | xargs -n 1 basename | sed -E 's/^patches-|.json$//g')
              patchesUpdated=false
              ;;
            "View Patches") viewPatches ;;
            "Install MicroG")
              microgDir="$SimplUsr/$(sed 's|/|-|g' <<< "$microg")"; mkdir -p $microgDir
              case "$microg" in
                "MorpheApp/MicroG-RE")
                  case "$cpuAbi" in
                    "arm64-v8a"|"armeabi-v7a") rgx="microg-.*-noicon-$cpuAbi.apk" ;;
                    *) rgx="microg-.*-noicon.apk" ;;
                  esac
                  ;;
                "Reseam/gmscore") rgx=".*-r2.apk" ;;
                "ReVanced/GmsCore") rgx="app.revanced.android.gms-.*[0-9]-signed.apk" ;;
                *) rgx=".apk" ;;
              esac
              case "$GmsRelChl" in
                Auto) pre_rel_gms="$prereleases" ;;
                Latest) pre_rel_gms=false ;;
                Pre-release) pre_rel_gms=true ;;
              esac
              checkInternet && dlgh "$microg" "$pre_rel_gms" "$rgx" "$microgDir" || assetsPath=$(find "$microgDir" -type f -name "*.apk" -print -quit)
              if [ -f "$assetsPath" ]; then
                [ $isAndroid == true ] && apkInstall "$assetsPath"
                [ -n "$serial" ] && adbInstall "$assetsPath"
              fi
              unset assetsPath
              ;;
            "Import Assets")
              while true; do
                importAssets=(CLI "Patch Bundles")
                menu importAssets bButtons || break
                importAsset="${importAssets[selected]}"
                case "$importAsset" in
                  CLI)
                    if fileSelector "jar"; then
                      rm -f $cliDir/revanced-cli-*-all.jar $cliDir/morphe-desktop-*-all.jar
                      cp "$filePath" "$cliDir" && unset filePath
                      jq --arg source "$source" --argjson aup false 'map(if .source == $source then .autoupdates = $aup else . end)' $simplifyNext/sources.json > tmp.json && mv tmp.json $simplifyNext/sources.json
                      findAssets
                    fi
                    ;;
                  "Patch Bundles")
                    if [ "$cli" == "Reseam/reseam" ]; then pArchiveExt="reseam"; elif [ "$cli" == "MorpheApp/morphe-desktop" ]; then pArchiveExt="mpp"; else pArchiveExt="rvp"; fi
                    if fileSelector "$pArchiveExt"; then
                      rm -f $sourceDir/patches-*.$pArchiveExt
                      cp "$filePath" "$sourceDir" && unset filePath
                      jq --arg source "$source" --argjson aup false 'map(if .source == $source then .autoupdates = $aup else . end)' $simplifyNext/sources.json > tmp.json && mv tmp.json $simplifyNext/sources.json
                      findAssets
                    fi
                    ;;
                esac
              done
              ;;
            "Launch GUI")
              ($java -jar $cliPath &>/dev/null & echo $! > $simplifyNext/pid)
              echo; read -p "Press Enter to close GUI..."
              kill $(cat $simplifyNext/pid) &>/dev/null; rm -f $simplifyNext/pid
              pgrep -f "morphe-desktop" >/dev/null && pkill -9 -f "morphe-desktop"
              ;;
            "Build Patches") BuildPatches ;;
            "Display Name")
              read -r -p "Display Name: " -i "$source" -e displayName
              displayName=$(sed 's/ /-/g' <<< "$displayName")
              if [ -n "$displayName" ]; then
                if [ "$source" != "$displayName" ]; then
                  jq --arg source "$source" --arg name "$displayName" 'map(if .source == $source then .source = $name else . end)' $simplifyNext/sources.json > tmp.json && mv tmp.json $simplifyNext/sources.json
                  mv "$sourceDir" "$simplifyNext/$displayName"
                  break
                fi
              fi
              ;;
            "Source Code") openUrl "$patches_repo" ;;
            "Delete Source")
              pButtons=("<Confirm>" "<Cancel>")
              if confirmPrompt "Are you sure you want to delete “${source}”?" "pButtons" "1"; then
                jq --arg source "$source" 'map(select(.source != $source))' $simplifyNext/sources.json > tmp.json && mv tmp.json $simplifyNext/sources.json
                rm -rf $sourceDir
              fi
              break
              ;;
          esac
          echo; read -p "Press Enter to continue..."
        else
          ([ "$cli" == "Reseam/reseam" ] && [ $isMacOS == true ]) && stopLimaVm
          break
        fi
      done
    fi
done
