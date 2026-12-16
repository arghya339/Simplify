#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

patchedAppsJson() {
  if jq -e --arg pkg "$package" '.. | (.packageName? // .name? // empty) | select(. == $pkg)' $sourceDir/patches-*.json >/dev/null; then
    if [ $ShowUniversalPatches == true ]; then
      appliedPatchesJson=$(jq --arg pkg "$package" '[.[] |
        select(
          (.use == true or .default == true) and
          (.compatiblePackages == null or any(.compatiblePackages[]?;
            .name == $pkg or
            ((.versions | type == "object") and .versions.packageName == $pkg)
          ))
        ) | {
          name: .name,
          description: .description,
          options: [.options[]? | {
              key: (.key // .name),
              default: .default,
              title: (.title // .name),
              description: .description
          }]
        }]' $sourceDir/patches-*.json)
    else
      appliedPatchesJson=$(jq --arg pkg "$package" '[.[] |
        select(
          (.use == true or .default == true) and
          (any(.compatiblePackages[]?;
            .name == $pkg or
            ((.versions | type == "object") and .versions.packageName == $pkg)
          ))
        ) | {
          name: .name,
          description: .description,
          options: [.options[]? | {
              key: (.key // .name),
              default: .default,
              title: (.title // .name),
              description: .description
          }]
        }]' $sourceDir/patches-*.json)
    fi
  else
    appliedPatchesJson=$(jq '[.[] | select(.use == true) | select(.compatiblePackages == null) | {
      name: .name,
      description: .description,
      options: [.options[]? | {
          key: .name,
          default: .default,
          title: .name,
          description: .description
      }]
    }]' $sourceDir/patches-*.json)
  fi

  [ ! -f "$simplifyNext/patchedApps.json" ] && echo "[]" > $simplifyNext/patchedApps.json && sleep 0.5
  NEW_DATA=$(cat <<EOF
{
  "source": "$source",
  "spkg": "$stockPKG",
  "ppkg": "$patchedPKG",
  "name": "$appName",
  "version": "$version",
  "patch": "$patchesVersion",
  "mounted": $mounted,
  "installed": $installed,
  "stock": "$stock",
  "patched": "$patched",
  "date": $(date +%s),
  "patchUse": $appliedPatchesJson
}
EOF
)

  jq --argjson newApp "$NEW_DATA" '[$newApp, .[]] | unique_by(.ppkg, .source)' "$simplifyNext/patchedApps.json" > tmp.json && mv tmp.json "$simplifyNext/patchedApps.json"
}

startMountLog() {
  echo "-----------------Tool Info-----------------" > "$SimplUsr/MountLog.txt"
  toolInfo >> "$SimplUsr/MountLog.txt"
  echo "----------------System Info----------------" >> "$SimplUsr/MountLog.txt"
  systemInfo >> "$SimplUsr/MountLog.txt"
  [ $isAndroid == false ] && { echo "-----------------Host Info-----------------" >> "$SimplUsr/MountLog.txt"; hostInfo >> "$SimplUsr/MountLog.txt"; }
  echo "----------------Device Info----------------" >> "$SimplUsr/MountLog.txt"
  deviceInfo >> "$SimplUsr/MountLog.txt"
  echo "-------------------Assets------------------" >> "$SimplUsr/MountLog.txt"
  echo "Source      : $source" >> "$SimplUsr/MountLog.txt"
  echo "App Name    : $name" >> "$SimplUsr/MountLog.txt"
  echo "Package Name: $spackage" >> "$SimplUsr/MountLog.txt"
  echo "Version     : $version ($source-$patch)" >> "$SimplUsr/MountLog.txt"
  echo "Stock       : $stock" >> "$SimplUsr/MountLog.txt"
  echo "Patched     : $patched" >> "$SimplUsr/MountLog.txt"
  echo "-----------------Mount Log-----------------" >> "$SimplUsr/MountLog.txt"
}

viewAppliedPatches() {
  while true; do
    mapfile -t patchNames < <(jq -r '.[].name' <<< "$appliedPatchesJson")
    mapfile -t patchDescriptions < <(jq -r '.[].description | gsub("\n"; " ")' <<< "$appliedPatchesJson")
    menu patchNames bButtons patchDescriptions || break
    patchName="${patchNames[selected_option_idx]}"
    while true; do
      mapfile -t optionsTitles < <(jq -r --arg pn "$patchName" '.[] | select(.name == $pn) | .options[].title' <<< $appliedPatchesJson)
      [ ${#optionsTitles[@]} -eq 0 ] && { echo -e "$notice This patch has no configurable options!"; sleep 1; break; }
      mapfile -t optionsDescriptions < <(jq -r --arg pn "$patchName" '.[] | select(.name == $pn) | .options[].description | gsub("\n"; " ")' <<< $appliedPatchesJson)
      mapfile -t optionsDefaults < <(jq -r --arg pn "$patchName" '.[] | select(.name == $pn) | .options[].default' <<< $appliedPatchesJson)
      menu optionsTitles bButtons optionsDescriptions optionsDefaults || break
    done
  done
}

viewPatchedApps() {
  sources=($(jq -r '.[].source' $simplifyNext/patchedApps.json))
  mapfile -t names < <(jq -r '.[].name' $simplifyNext/patchedApps.json)
  spackages=($(jq -r '.[].spkg' $simplifyNext/patchedApps.json))
  ppackages=($(jq -r '.[].ppkg' $simplifyNext/patchedApps.json))
  mapfile -t versions < <(jq -r '.[].version' $simplifyNext/patchedApps.json)
  mapfile -t patchs < <(jq -r '.[].patch' $simplifyNext/patchedApps.json)
  mapfile -t stocks < <(jq -r '.[].stock' $simplifyNext/patchedApps.json)
  mapfile -t patcheds < <(jq -r '.[].patched' $simplifyNext/patchedApps.json)
  installeds=($(jq -r '.[].installed' $simplifyNext/patchedApps.json))
  mounteds=($(jq -r '.[].mounted' $simplifyNext/patchedApps.json))
  patchedDates=($(jq -r '.[].date' $simplifyNext/patchedApps.json))
  now=$(date +%s)
  patchedAges=()
  for date in "${patchedDates[@]}"; do
    diff=$((now - date))
    if [ $diff -ge 31536000 ]; then
      dateAge=$((diff / 31536000))
      unit=year
    elif [ $diff -ge 2630000 ]; then
      dateAge=$((diff / 2630000))
      unit=month
    elif [ $diff -ge 604800 ]; then
      dateAge=$((diff / 604800))
      unit=week
    elif [ $diff -ge 86400 ]; then
      dateAge=$((diff / 86400))
      unit=day
    elif [ $diff -ge 3600 ]; then
      dateAge=$((diff / 3600))
      unit=hour
    elif [ $diff -ge 60 ]; then
      dateAge=$((diff / 60))
      unit=minute
    else
      dateAge=$diff
      unit=second
    fi
    [ $dateAge -ne 1 ] && unit="${unit}s"
    patchedAges+=("$dateAge $unit")
  done
  selected_patched_app=0
  while true; do
    menu names bButtons ppackages versions "$selected_patched_app" && selected_patched_app=$selected_option_idx || break
    spackage="${spackages[selected_patched_app]}"
    ppackage="${ppackages[selected_patched_app]}"
    source="${sources[selected_patched_app]}"
    name="${names[selected_patched_app]}"
    version="${versions[selected_patched_app]}"
    patch="${patchs[selected_patched_app]}"
    patchedDate="${patchedDates[selected_patched_app]}"
    [ $isMacOS == true ] && patchedDateH=$(date -r $patchedDate +"%a %b %-d %Y %H:%M:%S") || patchedDateH=$(date -d @$patchedDate +"%a %b %-d %Y %H:%M:%S")
    patchedAge="${patchedAges[selected_patched_app]}"
    stock="${stocks[selected_patched_app]}"
    patched="${patcheds[selected_patched_app]}"
    installed="${installeds[selected_patched_app]}"
    mounted="${mounteds[selected_patched_app]}"
    appliedPatchesJson=$(jq -r ".[$selected_patched_app].patchUse" $simplifyNext/patchedApps.json)
    while true; do
      opts=("App Info" Action)
      menu opts bButtons || break
      opt="${opts[selected_option_idx]}"
      case "$opt" in
        "App Info")
          [ $mounted == true ] && package="$spackage" || package="$ppackage"
          echo "appName: $name"
          echo "package: $package"
          echo "version: $version ($source-$patch)"
          echo "patchedDate: $patchedDateH ($patchedAge ago)"
          if [ -f "$patched" ]; then
            [ $isAndroid == true ] && AppSize=$(awk "BEGIN {printf \"%.2f MB\n\", $(stat -c%s $patched 2>/dev/null)/1000000}" 2>/dev/null) || AppSize=$(du -sk "$patched" | awk '{total_bytes = $1 * 1024; printf "%.2f MB\n", total_bytes / 1000000}')
            echo "AppSize: $AppSize"
          fi
          echo; read -p "Press Enter to continue..."
          ;;
        Action)
          echo "Please Wait!!"
          actions=("Applied Patches" "Repatch")
          if { [ $isAndroid == false ] && [ -n "$serial" ]; } || { [ $isAndroid == true ] && { [ $su == true ] || rish -c "id" &>/dev/null || adb -s $(adb devices 2>/dev/null | grep "device$" | awk '{print $1}' | tail -1) shell "id" &>/dev/null; }; }; then
            [ $installed == true ] && actions+=("Open app")
          fi
          [ "$installed" = true ] && [ "$isAndroid" = true ] && [ "$su" = false ] && [ "$rish" = false ] && [ "$adb" = false ] && actions+=("Open app supported web links settings")
          if [ $installed == true ] || [ $mounted == true ]; then
            { [ $isAndroid == false ] && [ -n "$serial" ]; } || { [ $isAndroid == true ] && ( [ $su == true ] || [ $rish == true ] || [ $adb == true ] ); } && actions+=("Configure supported web links")
          fi
          ([ $isAndroid == true ] && [ "$patched" != "null" ]) && actions+=(Share)
          [[ "$patched" != "null" && "$installed" == false && ($isAndroid == true || -n "$serial") ]] && actions+=(Install)
          [[ "$patched" != "null" && "$installed" == true && "$mounted" == false && ($isAndroid == true || -n "$serial") ]] && actions+=(Reinstall)
          ([ "$patched" != "null" ] && [ "$stock" != "null" ] && [ $su == true ] && [ $mounted == false ]) && actions+=(Mount)
          ([ "$patched" != "null" ] && [ "$stock" != "null" ] && [ $su == true ] && [ $mounted == true ]) && actions+=(Remount)
          [[ $installed == true && $mounted == false && ($isAndroid == true || -n "$serial") ]] && actions+=(Uninstall)
          ([ $su == true ] && [ $mounted == true ]) && actions+=(Unmount)
          [ "$patched" != "null" ] && actions+=(Delete)
          if [ $installed == true ] || [ $mounted == true ]; then
            { [ $isAndroid == false ] && [ -n "$serial" ]; } || { [ $isAndroid == true ] && ( [ $su == true ] || rish -c "id" &>/dev/null || adb -s $(adb devices | grep "device$" | awk '{print $1}' | tail -1) shell "id" &>/dev/null ); } && actions+=("Capture Patched App Runtime Logs")
          fi
          selected_action=0
          while true; do
            menu actions bButtons "" "" "$selected_action" && selected_action=$selected_option_idx || break
            action="${actions[selected_action]}"
            case "$action" in
              Share) termux-open --send "$patched" ;;
              "Open app")
                [ $mounted == true ] && package="$spackage" || package="$ppackage"
                shellCmd "monkey -p $package -c android.intent.category.LAUNCHER 1" &>/dev/null
                ;;
              "Open app supported web links settings") am start -a android.settings.APP_OPEN_BY_DEFAULT_SETTINGS -d "package:${ppackage}" &>/dev/null ;;
              "Configure supported web links")
                [ $mounted == true ] && package="$spackage" || package="$ppackage"
                config_opt=("Enable all" "Disable all" "Manage web links" "Open links settings")
                [ -z $selected_config_opt_idx ] && selected_config_opt_idx=0
                if menu config_opt bButtons "" "" $selected_config_opt_idx; then
                  selected_config_opt_idx=$selected_option_idx
                  case "${config_opt[selected_config_opt_idx]}" in
                    "Enable all")
                      shellCmdOut=$(shellCmd "pm get-app-links --user 0 $package")
                      grep -q "Verification link handling allowed: false" <<< "$shellCmdOut" && shellCmd "pm set-app-links-allowed --user 0 --package $package true"
                      disabledWebLinks=($(awk '/Disabled:/{flag=1; next} flag && NF{print $1}' <<< "$shellCmdOut" | xargs))
                      unset shellCmdOut
                      disabled_web_links="${disabledWebLinks[@]}"
                      shellCmd "pm set-app-links-user-selection --user 0 --package $package true $disabled_web_links"
                      ;;
                    "Disable all")
                      shellCmdOut=$(shellCmd "pm get-app-links --user 0 $package")
                      grep -q "Verification link handling allowed: true" <<< "$shellCmdOut" && shellCmd "pm set-app-links-allowed --user 0 --package $package false"
                      enabledWebLinks=($(awk '/Enabled:/{flag=1; next} /Disabled:/{flag=0} flag && NF{print $1}' <<< "$shellCmdOut" | xargs))
                      unset shellCmdOut
                      enabled_web_links="${enabledWebLinks[@]}"
                      shellCmd "pm set-app-links-user-selection --user 0 --package $package false $enabled_web_links"
                      ;;
                    "Manage web links")
                      shellCmdOut=$(shellCmd "pm get-app-links --user 0 $package")
                      webLinks=($(awk '/Domain verification state:/{d=1;next} d&&/^[[:space:]]*User [0-9]+:/{d=0} d&&NF{gsub(/:$/,"",$1);print $1;next} /^[[:space:]]*(Enabled|Disabled):/{l=1;next} l&&/^[[:space:]]+[A-Za-z0-9*.-]+/{print $1;next} {l=0}' <<< "$shellCmdOut" | xargs))
                      enabledWebLinks=($(awk '/Enabled:/{flag=1; next} /Disabled:/{flag=0} flag && NF{print $1}' <<< "$shellCmdOut" | xargs))
                      unset shellCmdOut
                      declare -gA linksStates
                      for ((i=0; i<${#webLinks[@]}; i++)); do
                        webLink="${webLinks[i]}"
                        grep -q "$webLink" <<< "${enabledWebLinks[@]}" && linkState=1 || linkState=0
                        linksStates["$webLink"]=$linkState
                      done
                      declare -A defaultLinksStates
                      for key in "${!linksStates[@]}"; do
                        defaultLinksStates["$key"]=${linksStates["$key"]}
                      done
                      if toggleMenu webLinks linksStates; then
                        for ((i=0; i<${#webLinks[@]}; i++)); do
                          webLink="${webLinks[i]}"
                          selectionState="${linksStates["$webLink"]}"
                          defaultState="${defaultLinksStates["$webLink"]}"
                          [ "$selectionState" -eq "$defaultState" ] && continue
                          [ $selectionState -eq 1 ] && linkStateBool=true || linkStateBool=false
                          shellCmd "pm set-app-links-user-selection --user 0 --package $package $linkStateBool $webLink"
                        done
                      fi
                      ;;
                    "Open links settings")
                      if [ $isAndroid == true ]; then
                        am start -a android.settings.APP_OPEN_BY_DEFAULT_SETTINGS -d "package:${package}" &>/dev/null
                      else
                        shellCmd "am start -a android.settings.APP_OPEN_BY_DEFAULT_SETTINGS -d \"package:${package}\"" &>/dev/null
                      fi
                      ;;
                  esac
                fi
                ;;
              Repatch)
                cli=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .cli' $simplifyNext/sources.json)
                patches=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .patches' $simplifyNext/sources.json)
                integrations=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .integrations' $simplifyNext/sources.json)
                cliv=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .cliv' $simplifyNext/sources.json)
                arsclib=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .arsclib' $simplifyNext/sources.json)
                clivDir="$simplifyNext/$cliv"
                sourceDir="$simplifyNext/$source"
                findAssets
                cliVersion=$(ls $clivDir/*-cli-*-all.jar | xargs -n 1 basename | sed -E 's/.*-cli-|-all\.jar$//g')
                patchesVersion=$(ls $sourceDir/patches-*.json | xargs -n 1 basename | sed -E 's/^patches-|.json$//g')
                package="$spackage"; appName="$name"; link=$(jq --arg pkg "$package" -r '.[] | select(.package == $pkg) | .link' $sourceDir/apps.json)
                patchingWorkflow
                ;;
              Install|Reinstall)
                installed=true
                jq --arg pkg "$ppackage" --arg src "$source" --argjson stat true 'map(if (.ppkg == $pkg and .source == $src) then .installed = $stat else . end)' $simplifyNext/patchedApps.json > tmp.json && mv tmp.json $simplifyNext/patchedApps.json
                [ $isAndroid == true ] && apkInstall "$patched"
                [ -n "$serial" ] && adbInstall "$patched"
                ;;
              Mount|Remount)
                mounted=true
                jq --arg pkg "$spackage" --arg src "$source" --argjson stat true 'map(if (.spkg == $pkg and .source == $src) then .mount = $stat else . end)' $simplifyNext/patchedApps.json > tmp.json && mv tmp.json $simplifyNext/patchedApps.json
                startMountLog
                if [ $isAndroid == true ]; then
                  su -mm -c "/system/bin/sh $simplifyNext/apkMount.sh \"$stock\" \"$patched\"" | tee -a "$SimplUsr/MountLog.txt"
                else
                  if checkInternet; then
                    tag_name=$(curl -sL https://api.github.com/repos/ReVanced/aapt2/releases/latest | jq -r '.tag_name')
                    ([ ! -f "$simplifyNext/aapt2-$cpuAbi" ] || [ "$tag_name" != "$(cat "$simplifyNext/.aapt2-$cpuAbi")" ]) && { rm -f $simplifyNext/aapt2-$cpuAbi && curl -L --progress-bar -C - -o $simplifyNext/aapt2-$cpuAbi https://github.com/ReVanced/aapt2/releases/download/${tag_name}/aapt2-${cpuAbi} && echo "$tag_name" > "$simplifyNext/.aapt2-$cpuAbi"; }
                  fi
                  adb -s "$serial" shell "[ ! -f '/data/local/tmp/aapt2' ]" && { adb -s "$serial" push "$simplifyNext/aapt2-$cpuAbi" /data/local/tmp/aapt2 &>/dev/null && adb -s "$serial" shell "chmod +x /data/local/tmp/aapt2"; }
                  adb -s "$serial" shell "[ ! -f '/data/local/tmp/apkMount.sh' ]" && { adb -s "$serial" push "$simplifyNext/apkMount.sh" /data/local/tmp/apkMount.sh &>/dev/null && adb -s "$serial" shell "chmod +x /data/local/tmp/apkMount.sh"; }
                  stockFileName=$(basename "$stock" 2>/dev/null)
                  patchedFileName=$(basename "$patched" 2>/dev/null)
                  adb -s $serial push "$stock" "/data/local/tmp"
                  adb -s $serial push "$patched" "/data/local/tmp"
                  adb -s $serial exec-out su -mm -c "/system/bin/sh /data/local/tmp/apkMount.sh \"/data/local/tmp/$stockFileName\" \"/data/local/tmp/$patchedFileName\"" | tee -a "$SimplUsr/MountLog.txt"
                  adb -s $serial shell "rm -f \"/data/local/tmp/$stockFileName\" \"/data/local/tmp/$patchedFileName\""
                fi
                echo "~~~~~~~~~~~~~~~~~~~~END~~~~~~~~~~~~~~~~~~~~" >> "$SimplUsr/MountLog.txt"
                ;;
              Uninstall)
                installed=false
                jq --arg pkg "$ppackage" --arg src "$source" --argjson stat false 'map(if (.ppkg == $pkg and .source == $src) then .installed = $stat else . end)' $simplifyNext/patchedApps.json > tmp.json && mv tmp.json $simplifyNext/patchedApps.json
                if [ $isAndroid == false ]; then
                  shellCmd "pm uninstall $ppackage" &>/dev/null
                else
                  if [ $su == true ] || rish -c "id" &>/dev/null || adb -s $(adb devices 2>/dev/null | grep "device$" | awk '{print $1}' | tail -1) shell "id" &>/dev/null; then
                    shellCmd "pm uninstall $package" &>/dev/null
                  else
                    am start -a android.intent.action.UNINSTALL_PACKAGE -d package:"$ppackage" &>/dev/null
                    sleep 6
                    am start -a android.settings.APPLICATION_DETAILS_SETTINGS -d package:"$ppackage" &>/dev/null
                  fi
                fi
                ;;
              Unmount)
                installed=false
                jq --arg pkg "$ppackage" --arg src "$source" --argjson stat false 'map(if (.ppkg == $pkg and .source == $src) then .installed = $stat else . end)' $simplifyNext/patchedApps.json > tmp.json && mv tmp.json $simplifyNext/patchedApps.json
                mounted=false
                jq --arg pkg "$spackage" --arg src "$source" --argjson stat false 'map(if (.spkg == $pkg and .source == $src) then .mount = $stat else . end)' $simplifyNext/patchedApps.json > tmp.json && mv tmp.json $simplifyNext/patchedApps.json
                if [ $isAndroid == true ]; then
                  su -c "/system/bin/sh /data/adb/revanced/$spackage/${spackage}.sh" 2>/dev/null
                else
                  adb -s $serial exec-out su -c "/system/bin/sh /data/adb/revanced/$spackage/${spackage}.sh" 2>/dev/null
                fi
                ;;
              Delete)
                rm -f "$patched"
                patched=null
                jq --arg pkg "$ppackage" --arg src "$source" --argjson v null 'map(if (.ppkg == $pkg and .source == $src) then .patched = $v else . end)' $simplifyNext/patchedApps.json > tmp.json && mv tmp.json $simplifyNext/patchedApps.json
                ;;
              "Applied Patches") viewAppliedPatches ;;
              "Capture Patched App Runtime Logs")
                [ $mounted == true ] && package="$spackage" || package="$ppackage"
                cmdOut=$(shellCmd "pm resolve-activity --brief $package")
                Activity=$(tail -1 <<< "$cmdOut")
                runCmd "logcat -c" # Clear Old Logs
                shellCmd "am start -n $Activity" &>/dev/null
                sleep 0.5
                PID=$(shellCmd "pidof $package")
                (runCmd "logcat --pid=$PID" > $SimplUsr/PatchedAppRuntimeLogs.txt 2>/dev/null & echo $! > $simplifyNext/pid)
                echo; read -p "Press Enter to save captured logs to $SimplUsr/PatchedAppRuntimeLogs.txt"
                shellCmd "killall logcat"
                kill $(cat $simplifyNext/pid) &>/dev/null; rm -f $simplifyNext/pid
                ;;
            esac
            if [ $installed == false ] && [ "$patched" == "null" ]; then
              jq --arg pkg "$ppackage" --arg src "$source" 'del(.[] | select(.ppkg == $pkg and .source == $src))' $simplifyNext/patchedApps.json > tmp.json && mv tmp.json $simplifyNext/patchedApps.json
              break
            fi
            echo; read -p "Press Enter to continue..."
          done
          ;;
      esac
      ([ $installed == false ] && [ "$patched" == "null" ]) && break
    done
  done
}
