#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

patchedAppsJson() {
  if jq -e --arg pkg "$package" '.. | (.package? // .packageName? // .name? // empty) | select(. == $pkg)' $sourceDir/patches-*.json >/dev/null; then
    if [ $AllowUniversalPatches == true ]; then
      appliedPatchesJson=$(jq --arg pkg "$package" '[.[] | select((.use == true or .default == true or .enabled_by_default == true) and (.compatibility.kind == "universal" or ((.compatiblePackages == null) and ((.compatibility.packages // []) | length == 0)) or any((.compatiblePackages // [])[]; .name == $pkg or ((.versions | type == "object") and .versions.packageName == $pkg)) or any((.compatibility.packages // [])[]; .package? == $pkg))) | {name: .name, description: .description, options: [.options[]? | {key: (.key // .name), default: (.default // .default_value.value // .default_value), title: (.title // .name), description: .description}]}]' $sourceDir/patches-*.json)
    else
      appliedPatchesJson=$(jq --arg pkg "$package" '[.[] | select((.use == true or .default == true or .enabled_by_default == true) and (.compatibility.kind != "universal") and (any((.compatiblePackages // [])[]; .name == $pkg or ((.versions | type == "object") and .versions.packageName == $pkg)) or any((.compatibility.packages // [])[]; .package? == $pkg))) | {name: .name, description: .description, options: [.options[]? | {key: (.key // .name), default: (if (.default_value? | type) == "object" then .default_value.value else (.default // .default_value) end), title: (.title // .name), description: .description}]}]' $sourceDir/patches-*.json)
    fi
  else
    appliedPatchesJson=$(jq '[.[] | select((.use == true or .default == true or .enabled_by_default == true) and (.compatibility.kind == "universal" or ((.compatiblePackages == null) and ((.compatibility.packages // []) | length == 0)))) | {name: .name, description: .description, options: [.options[]? | {key: (.key // .name), default: (if (.default_value? | type) == "object" then .default_value.value else (.default // .default_value) end), title: (.title // .name), description: .description}]}]' $sourceDir/patches-*.json)
  fi
  [ "$appLabel" != "$launcherLabel" ] && llabel="$launcherLabel" || llabel=null

  [ ! -f "$simplifyNext/patchedApps.json" ] && echo "[]" > $simplifyNext/patchedApps.json && sleep 0.1
  NEW_DATA=$(cat <<EOF
{
  "source": "$source",
  "spkg": "$stockPKG",
  "ppkg": "$patchedPKG",
  "name": "$appLabel",
  "lname": "$llabel",
  "version": "$version",
  "vcode": "$versionCode",
  "arch": "$nativeLib",
  "scert": "$signerCert",
  "size": "$AppSize",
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
  mapfile -t lnames < <(jq -r '.[].lname // ""' $simplifyNext/patchedApps.json)
  spackages=($(jq -r '.[].spkg' $simplifyNext/patchedApps.json))
  ppackages=($(jq -r '.[].ppkg' $simplifyNext/patchedApps.json))
  mapfile -t versions < <(jq -r '.[].version' $simplifyNext/patchedApps.json)
  mapfile -t vcodes < <(jq -r '.[].vcode' $simplifyNext/patchedApps.json)
  mapfile -t archs < <(jq -r '.[].arch' $simplifyNext/patchedApps.json)
  mapfile -t scerts < <(jq -r '.[].scert' $simplifyNext/patchedApps.json)
  mapfile -t sizes < <(jq -r '.[].size' $simplifyNext/patchedApps.json)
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
    lname="${lnames[selected_patched_app]}"
    version="${versions[selected_patched_app]}"
    vcode="${vcodes[selected_patched_app]}"
    arch="${archs[selected_patched_app]}"
    scert="${scerts[selected_patched_app]}"
    size="${sizes[selected_patched_app]}"
    patch="${patchs[selected_patched_app]}"
    patchedDate="${patchedDates[selected_patched_app]}"
    [ $isMacOS == true ] && patchedDateH=$(date -r $patchedDate +"%a %b %-d %Y %H:%M:%S") || patchedDateH=$(date -d @$patchedDate +"%a %b %-d %Y %H:%M:%S")
    patchedAge="${patchedAges[selected_patched_app]}"
    stock="${stocks[selected_patched_app]}"
    patched="${patcheds[selected_patched_app]}"
    installed="${installeds[selected_patched_app]}"
    mounted="${mounteds[selected_patched_app]}"
    appliedPatchesJson=$(jq -r ".[$selected_patched_app].patchUse" $simplifyNext/patchedApps.json)
    totalAppliedPatches=$(jq 'length' <<< "$appliedPatchesJson")
    while true; do
      opts=("App Info" Action)
      menu opts bButtons || break
      opt="${opts[selected_option_idx]}"
      case "$opt" in
        "App Info")
          [ $mounted == true ] && package="$spackage" || package="$ppackage"
          [ -n "$lname" ] && echo "App Name        : $name ($lname)" || echo "App Name        : $name"
          echo "Package Name    : $package"
          echo "App Version     : $version ($vcode)"
          echo "Patches Version : $source ($patch)"
          echo "Architecture    : $arch"
          echo "Certificate Hash: $scert"
          echo "Patched App Size: $size"
          if [ $installed == true ] || [ $mounted == true ]; then
            [ $mounted == true ] && package="$spackage" || package="$ppackage"
            if { [ $isAndroid == false ] && [ -n "$serial" ]; } || { [ $isAndroid == true ] && ( [ $su == true ] || [ $rish == true ] || [ $adb == true ] ); }; then
              shellCmdOut=$(shellCmd "pm get-app-links --user 0 $package" 2>/dev/null)
              webLinks=$(awk '/Domain verification state:/{d=1;next} d&&/^[[:space:]]*User [0-9]+:/{d=0} d&&NF{gsub(/:$/,"",$1);print $1;next} /^[[:space:]]*(Enabled|Disabled):/{l=1;next} l&&/^[[:space:]]+[A-Za-z0-9*.-]+/{print $1;next} {l=0}' <<< "$shellCmdOut" | wc -l | tr -d ' ')
              enabledWebLinks=$(awk '/Enabled:/{flag=1; next} /Disabled:/{flag=0} flag && NF{print $1}' <<< "$shellCmdOut" | wc -l | tr -d ' ')
              unset shellCmdOut
              echo "Web Links       : $enabledWebLinks/$webLinks"
            fi
          fi
          echo "Applied Patches : $totalAppliedPatches"
          echo "Patched Date    : $patchedDateH ($patchedAge ago)"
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
                webLinksMgr $package
                ;;
              Repatch)
                autoupdates=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .autoupdates' $simplifyNext/sources.json)
                cli=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .cli' $simplifyNext/sources.json)
                [ "$cli" == "Reseam/reseam" ] && cli="$ReseamCliProvider"
                patches_repo=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .patches' $simplifyNext/sources.json)
                woProt="${patches_repo#*://}"; patches="${woProt#*/}"; dn="${woProt%%/*}"
                patchesjson=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .patchesjson' $simplifyNext/sources.json)
                integrations=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .integrations' $simplifyNext/sources.json)
                prereleases=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .prereleases' $simplifyNext/sources.json)
                cliv=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .cliv' $simplifyNext/sources.json)
                arsclib=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .arsclib' $simplifyNext/sources.json)
                cliDir="$simplifyNext/${cli/\//-}"
                [ "$cliv" != "null" ] && cliDir+="-$cliv"
                sourceDir="$simplifyNext/$source"
                mkdir -p $cliDir $sourceDir
                if [ "$cli" == "Reseam/reseam" ] && [ $isAndroid == false ]; then
                  [ $isDevArchSuptByReseamCli == true ] || continue
                  if [ $isMacOS == true ]; then
                    initLimaVm || continue
                    #simplGuest="/home/${USER}.guest/Simplify"
                    simplGuest="$(limactl shell ubuntu -- bash -c '(cd $HOME && pwd)')/Simplify"
                  fi
                elif [[ "$cli" == */[Rr]eseam* ]] && [ $isAndroid == true ]; then
                  initProotDistro || continue
                fi
                patchesUpdated=false
                [ $autoupdates == true ] && { checkInternet && fetchAssets || findAssets; } || findAssets
                [ $patchesUpdated == true ] && fetchAppsInfo || getAssVersion
                package="$spackage"; appName="$name"; link=$(jq --arg pkg "$package" -r '.[] | select(.package == $pkg) | .link' $sourceDir/apps.json)
                patchingWorkflow
                ([ "$cli" == "Reseam/reseam" ] && [ $isMacOS == true ]) && stopLimaVm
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
