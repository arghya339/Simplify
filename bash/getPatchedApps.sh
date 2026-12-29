#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

dlPatchedAppsJson() {
  [ ! -f "$simplifyNext/dlPatchedApps.json" ] && echo "[]" > $simplifyNext/dlPatchedApps.json
  NEW_DATA=$(cat <<EOF
{
  "name": "$name",
  "repo": "$repo",
  "assets": "$assets_name",
  "package": "$package",
  "versionName": "$versionName",
  "versionCode": $versionCode,
  "installed": $installed,
  "patched": "$patched",
  "date": "$updated_at"
}
EOF
)

  jq --argjson newApp "$NEW_DATA" '[$newApp, .[]] | unique_by(.name, .assets)' "$simplifyNext/dlPatchedApps.json" > tmp.json && mv tmp.json "$simplifyNext/dlPatchedApps.json"
}

dlApps() {
  dlURL="https://github.com/${repo}/releases/download/all/${assets_name}"
  [ -f "$simplifyNext/dlPatchedApps.json" ] && date=$(jq -r --arg name "$name" --arg assets "$assets_name" '.[] | select(.name == $name and .assets == $assets) | .date' "$simplifyNext/dlPatchedApps.json")
  responseJson=$(curl -sL ${ghAuthH} "https://api.github.com/repos/${repo}/releases/tags/all")
  updated_at=$(jq -r --arg n "$assets_name" '.assets[] | select(.name == $n) | .updated_at' <<< "$responseJson")
  if [ "$date" != "$updated_at" ]; then
    dlSizeM=$(jq -r --arg n "$assets_name" '.assets[] | select(.name == $n) | .size' <<< "$responseJson" | head -1 | awk '{ printf "%.0f\n", $1 / 1024 / 1024 }')
    patched="$Download/$assets_name"
    [ $dlSizeM -lt 25 ] && dl "curl" "$dlURL" "$patched" || dl "aria2" "$dlURL" "$patched"
    if [ -f "$patched" ]; then
      appInfo=$($aapt2 dump badging "$patched" 2>/dev/null)
      package=$(awk -F"'" '/package/ {print $2}' <<< "$appInfo" | head -1)
      appName=$(awk -F"'" '/application-label:/ {print $2}' <<< "$appInfo")
      versionName=$(sed -n "s/.*versionName='\([^']*\)'.*/\1/p" <<< "$appInfo")
      versionCode=$(sed -n "s/.*versionCode='\([^']*\)'.*/\1/p" <<< "$appInfo")
      installed=false
      if [ $isAndroid == true ] || [ -n "$serial" ]; then
        pButtons=("<Install>" "<Cancel>"); confirmPrompt "Do you want to install patched $appName v$versionName APK?" "pButtons" && response="Install" || response="Cancel"
        if [ "$response" == "Install" ]; then
          installed=true
          [ $isAndroid == true ] && apkInstall "$patched"
          [ $isAndroid == false ] && adbInstall "$patched"
        fi
      fi
    fi
    dlPatchedAppsJson
  else
    echo -e "$notice $name is already uptodate!"
  fi
  echo; read -p "Press Enter to continue..."
  [ "$rmPatchedApk" == true ] && { rm -f "$patched"; patched=null; }
}

dlPatchedApps() {
  checkInternet && curl -sL -o "$simplifyNext/dl.json" "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/next/dl.json"
  [ $HideOutdatedGetPatched == false ] && mapfile -t names < <(jq -r '.[].name' $simplifyNext/dl.json) || mapfile -t names < <(jq -r --argjson iod false '.[] | select(.isOutdated == $iod) | .name' $simplifyNext/dl.json)
  selected_pre_patched_app=0
  while true; do
    menu names bButtons "" "" "$selected_pre_patched_app" && selected_pre_patched_app=$selected_option_idx || break
    name="${names[selected_pre_patched_app]}"
    channels=($(jq -r --arg n "$name" '.[] | select(.name==$n) | .assets | to_entries[] | select(.value | length > 0) | .key' $simplifyNext/dl.json))
    selected_channel=0
    if menu channels bButtons "" "" "$selected_channel"; then
      selected_channel=$selected_option_idx
      channel="${channels[selected_channel]}"
      archs=($(jq -r --arg n "$name" --arg c "$channel" '.[] | select(.name==$n) | .assets[$c] | to_entries[] | select(.value != null) | .key' $simplifyNext/dl.json))
      assets_names=($(jq -r --arg n "$name" --arg c "$channel" '.[] | select(.name==$n) | .assets[$c] | to_entries[] | select(.value != null) | .value' $simplifyNext/dl.json))
      if [ ${#archs[@]} -gt 1 ]; then
        for ((i=0; i<${#archs[@]}; i++)); do [ "${archs[i]}" == "$cpuAbi" ] && { selected_arch=$i; archs[i]="${archs[i]} (Recommended)"; }; done
      else
        selected_arch=0
      fi
      if menu archs bButtons "" "" "$selected_arch"; then
        selected_arch=$selected_option_idx
        #arch="${archs[selected_arch]}"
        #assets_name=$(jq -r --arg n "$name" --arg c "$channel" --arg a "$arch" '.[] | select(.name==$n) | .assets[$c][$a]' $simplifyNext/dl.json)
        assets_name="${assets_names[selected_arch]}"
        repo=$(jq -r --arg n "$name" '.[] | select(.name==$n) | .repo' $simplifyNext/dl.json)
        checkInternet && dlApps
      fi
    fi
  done
}

viewDlPatchedApps() {
  if [ -f "$simplifyNext/dlPatchedApps.json" ] && [ $(jq '. | length' $simplifyNext/dlPatchedApps.json) -gt 0 ]; then
    mapfile -t names < <(jq -r '.[].name' "$simplifyNext/dlPatchedApps.json")
    repos=($(jq -r '.[].repo' "$simplifyNext/dlPatchedApps.json"))
    assets=($(jq -r '.[].assets' "$simplifyNext/dlPatchedApps.json"))
    packages=($(jq -r '.[].package' "$simplifyNext/dlPatchedApps.json"))
    mapfile -t versionNames < <(jq -r '.[].versionName' "$simplifyNext/dlPatchedApps.json")
    versionCodes=($(jq -r '.[].versionCode' "$simplifyNext/dlPatchedApps.json"))
    installeds=($(jq -r '.[].installed' "$simplifyNext/dlPatchedApps.json"))
    patcheds=($(jq -r '.[].patched' "$simplifyNext/dlPatchedApps.json"))
    dates=($(jq -r '.[].date' "$simplifyNext/dlPatchedApps.json"))
    options=("Download Patched Apps" "Manage Downloaded Apps")
    if menu options bButtons; then
      option="${options[selected_option_idx]}"
      case "$option" in
        "Download Patched Apps") dlPatchedApps ;;
        "Manage Downloaded Apps")
          while true; do
            menu names bButtons packages || break
            name="${names[selected_option_idx]}"
            repo="${repos[selected_option_idx]}"
            assets_name="${assets[selected_option_idx]}"
            package="${packages[selected_option_idx]}"
            versionName="${versionNames[selected_option_idx]}"
            versionCode="${versionCodes[selected_option_idx]}"
            installed="${installeds[selected_option_idx]}"
            patched="${patcheds[selected_option_idx]}"
            date="${dates[selected_option_idx]}"
            appsOptions=("App Info")
            if { [ $isAndroid == false ] && [ -n "$serial" ]; } || { [ $isAndroid == true ] && { [ $su == true ] || rish -c "id" &>/dev/null || adb -s $(adb devices 2>/dev/null | grep "device$" | awk '{print $1}' | tail -1) shell "id" &>/dev/null; }; }; then
              [ $installed == true ] && appsOptions+=(Open)
            fi
            [ $isAndroid == true ] && appsOptions+=(Share)
            [[ "$patched" != "null" && "$installed" == false && ($isAndroid == true || -n "$serial") ]] && appsOptions+=(Install)
            [[ "$patched" != "null" && "$installed" == true && ($isAndroid == true || -n "$serial") ]] && appsOptions+=(Reinstall)
            [[ $installed == true && ($isAndroid == true || -n "$serial") ]] && appsOptions+=(Update Uninstall)
            [ $patched != "null" ] && appsOptions+=(Delete)
            if menu appsOptions bButtons; then
              appsOption="${appsOptions[selected_option_idx]}"
              case "$appsOption" in
                "App Info") echo -e "name: $name\npackage: $package\nversion: $versionName ($versionCode)\ndate: $date" ;;
                Share)
                  dlURL="https://github.com/${repo}/releases/download/all/${assets_name}"
                  [ "$patched" != "null" ] && termux-open --send "$patched" || am start -a android.intent.action.SEND -t text/plain --es android.intent.extra.TEXT "$dlURL" > /dev/null
                  ;;
                Open) shellCmd "monkey -p $package -c android.intent.category.LAUNCHER 1" &>/dev/null ;;
                Install|Reinstall)
                  installed=true
                  jq --arg pkg "$package" --arg assets "$assets_name" --argjson stat true 'map(if (.package == $pkg and .assets == $assets) then .installed = $stat else . end)' $simplifyNext/dlPatchedApps.json > tmp.json && mv tmp.json $simplifyNext/dlPatchedApps.json
                  [ $isAndroid == true ] && apkInstall "$patched"
                  [ $isAndroid == false ] && adbInstall "$patched"
                  ;;
                Delete)
                  rm -f "$patched"
                  patched=null
                  jq --arg pkg "$package" --arg assets "$assets_name" --argjson v null 'map(if (.package == $pkg and .assets == $assets) then .patched = $v else . end)' $simplifyNext/dlPatchedApps.json > tmp.json && mv tmp.json $simplifyNext/dlPatchedApps.json
                  ;;
                Uninstall)
                  installed=false
                  jq --arg pkg "$package" --arg assets "$assets_name" --argjson stat false 'map(if (.package == $pkg and .assets == $assets) then .installed = $stat else . end)' $simplifyNext/dlPatchedApps.json > tmp.json && mv tmp.json $simplifyNext/dlPatchedApps.json
                  if [ $isAndroid == false ]; then
                    shellCmd "pm uninstall $package" &>/dev/null
                  else
                    if [ $su == true ] || rish -c "id" &>/dev/null || adb -s $(adb devices 2>/dev/null | grep "device$" | awk '{print $1}' | tail -1) shell "id" &>/dev/null; then
                      shellCmd "pm uninstall $package" &>/dev/null
                    else
                      am start -a android.intent.action.UNINSTALL_PACKAGE -d package:"$package" &>/dev/null
                      sleep 6
                      am start -a android.settings.APPLICATION_DETAILS_SETTINGS -d package:"$package" &>/dev/null
                    fi
                  fi
                  ;;
                Update) checkInternet && dlApps ;;
              esac
              if [ $installed == false ] && [ "$patched" == "null" ]; then
                jq --arg pkg "$package" --arg assets "$assets_name" 'del(.[] | select(.package == $pkg and .assets == $assets))' $simplifyNext/dlPatchedApps.json > tmp.json && mv tmp.json $simplifyNext/dlPatchedApps.json
                break
              fi
              echo; read -p "Press Enter to continue..."
            fi
          done
          ;;
      esac
    fi
  else
    dlPatchedApps
  fi
}
