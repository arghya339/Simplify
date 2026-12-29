#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

patchingWorkflow() {
    hasBeenAntisplit=false
    unset filePath version versionCode
    [ "$appName" != "$package" ] && APKSources=(APKMirror) || APKSources=()
    APKSources+=(Storage)
    { [ $isAndroid == false ] && [ -n "$serial" ]; } || { [ $isAndroid == true ] && ( [ $su == true ] || rish -c "id" &>/dev/null || adb -s $(adb devices | grep "device$" | awk '{print $1}' | tail -1) shell "id" &>/dev/null ); } && APKSources+=(Installed)
    menu APKSources bButtons && APKSource="${APKSources[selected_option_idx]}" || return 1
    case "$APKSource" in
      APKMirror)
        if [[ "$cli" == */[Rr]eseam* ]] || [ "$cli" == "MorpheApp/morphe-desktop" ] || [ "$cli" == "inotia00/revanced-cli" ] || [ "$cli" == "ReVanced/revanced-cli" ]; then
          mapfile -t versions < <(jq -r --arg pkg "$package" '.[] | select(.package == $pkg) | (.vtargets // [] | map(.version | select(. != null)) | reverse[])' "$sourceDir/apps.json")
        else
          mapfile -t versions < <(jq -r --arg pkg "$package" '.[] | select(.package == $pkg) | (.vtargets // [])[]?.version | select(. != null)' "$sourceDir/apps.json")
        fi
        menu versions bButtons || return 1
        version="${versions[selected_option_idx]}"
        if [ "$cli" == "MorpheApp/morphe-desktop" ] && [ -n "$version" ]; then
          ARCH="${cpuAbi^^}"
          versionCode=$(jq -r --arg pkg "$package" --arg ver "$version" --arg arch "${ARCH//-/_}" '.[] | select(.package == $pkg) | (.vtargets // [])[] | select(type == "object" and .version == $ver) | (.versionCodes[$arch]? // empty)' "$sourceDir/apps.json")
        fi
        pButtons=("<Auto>" "<Manual>"); confirmPrompt "Select app versions fetching method" "pButtons" && response="Auto" || response="Manual"
        if [ -z "$version" ]; then
          [ "$response" == "Auto" ] && { fetchReleaseURL || return 1; } || { scrapeVersionsList; return 1; }
        else
          [ "$response" == "Auto" ] && { fetchVersionURL || return 1; } || { scrapeVersionsList; return 1; }
        fi
        versionCode="$vcode"
        ;;
      Storage)
        fileSelector "apk"
        package="$pkgName"; version="$versionName"; appName="$appLabel"
        ;;
      Installed) installedAppPicker $package "$appName" ;;
    esac
    sleep 0.1
    [ -n "$filePath" ] && stockAPK="$filePath"
  if [ -f "$stockAPK" ]; then
    patchedAppsFilenameFormat="$appName-${source}_v$version-$patchesVersion"
    patchedAPK="$SimplUsr/$patchedAppsFilenameFormat.apk"
    patcherLog="$SimplUsr/$patchedAppsFilenameFormat.txt"
    managePatches || return 1
    [ "$cliv" == "null" ] && { editOptions || return 1; } || { editOptionsJson || return 1; }
    buildPatchCmd
      assetsInfo() {
        echo "CLI Source          : $cli"
        echo "Patches Source      : $patches"
        [ "$cliv" != "null" ] && echo "Integrations Source : $integrations"
        echo "CLI Version         : $cliVersion"
        echo "Patches Version     : $patchesVersion"
        [ "$cliv" != "null" ] && echo "Integrations Version: $integrationsVersion"
        echo "App Name            : $appName"
        echo "Package Name        : $package"
        echo "App Version         : $version($versionCode)"
        echo "hasBeenAntisplit    : $hasBeenAntisplit"
      }
      echo "-----------------Tool Info-----------------" > "$patcherLog"
      toolInfo >> "$patcherLog"
      echo "----------------System Info----------------" >> "$patcherLog"
      systemInfo >> "$patcherLog"
      if [ $isAndroid == true ]; then
        echo "----------------Device Info----------------" >> "$patcherLog"
        deviceInfo >> "$patcherLog"
      else
        echo "-----------------Host Info-----------------" >> "$patcherLog"
        hostInfo >> "$patcherLog"
      fi
      echo "-------------------Assets------------------" >> "$patcherLog"
      assetsInfo >> "$patcherLog"
      echo "----------------Patcher Args---------------" >> "$patcherLog"
      for arg in "${ptchrArgs[@]}"; do
        [[ $arg == *" "* ]] && echo -n "\"$arg\" " >> "$patcherLog" || echo -n "$arg " >> "$patcherLog"
      done
      echo -e "$running Patching $appName.."
      [ $isAndroid == true ] && termux-wake-lock
      echo -e "\n----------------Patcher Log----------------" >> "$patcherLog"
      if [ $EnableOptionalFeatures == true ]; then
        if [ "$cli" == "MorpheApp/morphe-cli" ]; then
          tasks=("Deleting existing temporary files directory" "Decoding all resources" "Executing patches" "Compiling patched dex files" "Compiling modified resources" "Aligning APK" "Signing APK" "Purging temporary files" "Purged resource cache directory")
        else
          tasks=("Deleting existing temporary files directory" "Decoding manifest" "Decoding resources" "Compiling patched dex files" "Compiling patched resources" "Aligning APK" "Signing APK" "Purging temporary files" "Purged resource cache directory")
        fi
        status=(false false false false false false false false false)
        while true; do
          unset task
          for ((i=0; i<${#tasks[@]}; i++)); do
            ( grep -q "${tasks[i]}" "$patcherLog" && [ ${status[i]} == false ] ) && { task="${tasks[i]}"; status[i]=true; break; }
          done
          if [ -n "$task" ]; then
            if [ "$task" != "Purged resource cache directory" ]; then
              if [ $isAndroid == true ] && [ $foundTermuxAPI == true ]; then
                termux-notification --title "SimplifyNext" --content "Patcher: $task" --id "patching_task" --ongoing
              elif [ $isMacOS == true ]; then
                osascript -e "display notification \"Patcher: $task\" with title \"SimplifyNext\""
              elif [ $isAndroid == false ]; then
                notify-send "SimplifyNext" "Patcher: $task"
              fi
            else
              ([ $isAndroid == true ] && [ $foundTermuxAPI == true ]) && termux-notification-remove "patching_task"
              break
            fi
          fi
        sleep 0.5
        done & OngoingPatchingNotifyTasks=$!
      fi
      time_now=$(date +%s)
      "${ptchrArgs[@]}" 2>&1 | tee -a "$patcherLog"
      if [ $EnableOptionalFeatures == true ]; then
        ([ $isAndroid == true ] && [ $foundTermuxAPI == true ]) && termux-notification-remove "patching_task"
        kill $OngoingPatchingNotifyTasks
      fi
      time_diff=$(($(date +%s) - time_now))
      if [ $time_diff -ge 60 ]; then
        time_taken=$((time_diff / 60))
        unit=minute
      else
        time_taken=$time_diff
        unit=second
      fi
      [ $time_taken -ne 1 ] && unit="${unit}s"
      echo "Patching takes about $time_taken $unit"
      echo "~~~~~~~~~~~~~~~~~~~~END~~~~~~~~~~~~~~~~~~~~" >> "$patcherLog"
      [ $isAndroid == true ] && termux-wake-unlock
      [ "$source" == "RVX-ARSCLib" ] && { mv $SimplUsr/base.apk $patchedAPK; rm -f $SimplUsr/revanced.keystore; }
      rm -f "$SimplUsr/$patchedAppsFilenameFormat.keystore"
      rm -f "$SimplUsr/$patchedAppsFilenameFormat-options.json"
      if [ "$cli" == "Reseam/reseam" ] && [ $isMacOS == true ]; then
        limactl cp "ubuntu:\"$simplGuest/$(basename "$patchedAPK")\"" "$patchedAPK" && limactl shell ubuntu -- rm -f "$simplGuest/$(basename "$patchedAPK")"
      fi
      if [ -f "$patchedAPK" ]; then
        if [ $EnableOptionalFeatures == true ]; then
          if [ $isAndroid == true ] && [ $foundTermuxAPI == true ]; then
            termux-media-player play "$simplifyNext/done.mp3" >/dev/null
          elif [ $isMacOS == true ]; then
            afplay "$simplifyNext/done.mp3"
          elif mpv -V &>/dev/null; then
            mpv "$simplifyNext/done.mp3" >/dev/null
          fi
        fi
        isPatchingSucceeded=true
        [ $rmPtchrLog == true ] && rm -f "$patcherLog"
        [ "$rmStockApk" == true ] && { rm -f "$stockAPK"; stock=null; } || stock="$stockAPK"
        stockPKG="$package"
        patchedAppInfo=$($aapt2 dump badging "$patchedAPK")
        patchedPKG=$(awk -F"'" '/package/ {print $2}' <<< "$patchedAppInfo" | head -1)
        versionCode=$(awk -F"'" '/^package:/{print $4}' <<< "$patchedAppInfo")
        versionName=$(awk -F"'" '/^package:/{print $6}' <<< "$patchedAppInfo")
        appLabel=$(awk -F"'" '/application-label:/ {print $2}' <<< "$patchedAppInfo")
        launcherLabel=$(awk -F"'" '/^launchable-activity:/{print $4}' <<< "$patchedAppInfo")
        nativeLib=$(awk -F"'" '/^native-code:/{print $2}' <<< "$patchedAppInfo")
        signerCert=$($apksigner verify --print-certs "$patchedAPK" 2>/dev/null | grep 'SHA-256 digest' | head -2 | tail -1 | awk '{print toupper($NF)}' | sed 's/../&:/g; s/:$//')
        [ $isAndroid == true ] && AppSize=$(awk "BEGIN {printf \"%.2f MB\n\", $(stat -c%s "$patchedAPK" 2>/dev/null)/1000000}" 2>/dev/null) || AppSize=$(du -sk "$patchedAPK" | awk '{total_bytes = $1 * 1024; printf "%.2f MB\n", total_bytes / 1000000}')
        installed=false; mounted=false
        ([ $isAndroid == true ] || [ -n "$serial" ]) && opt=(Install)
        [ $su == true ] && opt+=(Mount)
        ([ $isAndroid == true ] || [ -n "$serial" ]) && opt+=("Open links settings")
        [ $isAndroid == true ] && opt+=(Share)
        opt+=(OpenInFileMgr)
        while true; do
          if menu opt bButtons; then
            if [ "${opt[selected_option_idx]}" == "Install" ]; then
              installed=true
              [ $isAndroid == true ] && apkInstall "$patchedAPK" || adbInstall "$patchedAPK"
            elif [ "${opt[selected_option_idx]}" == "Open links settings" ]; then
              [ $isAndroid == true ] && am start -a android.settings.APP_OPEN_BY_DEFAULT_SETTINGS -d "package:${patchedPKG}" &>/dev/null || shellCmd "am start -a android.settings.APP_OPEN_BY_DEFAULT_SETTINGS -d \"package:${package}\"" &>/dev/null
            elif [ "${opt[selected_option_idx]}" == "Share" ]; then
              termux-open --send "$patchedAPK"
            elif [ "${opt[selected_option_idx]}" == "OpenInFileMgr" ]; then
              if [ $isAndroid == true ]; then
                am start -a android.intent.action.VIEW -d "content://com.android.externalstorage.documents/document/primary:Simplify" -t "vnd.android.document/directory" -n com.google.android.documentsui/com.android.documentsui.files.FilesActivity &>/dev/null || am start -a android.intent.action.VIEW -d "content://com.android.externalstorage.documents/document/primary:Simplify" -t "vnd.android.document/directory" -n com.android.documentsui/com.android.documentsui.files.FilesActivity &>/dev/null
              elif [ $isMacOS == true ]; then
                open -a Finder $SimplUsr
              else
                xdg-open $SimplUsr &>/dev/null
              fi
            elif [ "${opt[selected_option_idx]}" == "Mount" ]; then
              mounted=true
              echo "-----------------Tool Info-----------------" > "$SimplUsr/mountLog.txt"
              toolInfo >> "$SimplUsr/mountLog.txt"
              echo "----------------System Info----------------" >> "$SimplUsr/mountLog.txt"
              systemInfo >> "$SimplUsr/mountLog.txt"
              [ $isAndroid == false ] && { echo "-----------------Host Info-----------------" >> "$SimplUsr/mountLog.txt"; hostInfo >> "$SimplUsr/mountLog.txt"; }
              echo "----------------Device Info----------------" >> "$SimplUsr/mountLog.txt"
              deviceInfo >> "$SimplUsr/mountLog.txt"
              echo "-------------------Assets------------------" >> "$SimplUsr/mountLog.txt"
              assetsInfo >> "$SimplUsr/mountLog.txt"
              echo "-----------------Mount Log-----------------" >> "$SimplUsr/mountLog.txt"
              if [ $isAndroid == true ]; then
                su -mm -c "/system/bin/sh $simplifyNext/apkMount.sh \"$stockAPK\" \"$patchedAPK\"" | tee -a "$SimplUsr/mountLog.txt"
              else
                if checkInternet; then
                  tag_name=$(curl -sL https://api.github.com/repos/ReVanced/aapt2/releases/latest | jq -r '.tag_name')
                  ([ ! -f "$simplifyNext/aapt2-$cpuAbi" ] || [ "$tag_name" != "$(cat "$simplifyNext/.aapt2-$cpuAbi")" ]) && { rm -f $simplifyNext/aapt2-$cpuAbi && curl -L --progress-bar -C - -o $simplifyNext/aapt2-$cpuAbi https://github.com/ReVanced/aapt2/releases/download/${tag_name}/aapt2-${cpuAbi} && echo "$tag_name" > "$simplifyNext/.aapt2-$cpuAbi"; }
                fi
                adb -s "$serial" shell "[ ! -f '/data/local/tmp/aapt2' ]" && { adb -s "$serial" push "$simplifyNext/aapt2-$cpuAbi" /data/local/tmp/aapt2 &>/dev/null && adb -s "$serial" shell "chmod +x /data/local/tmp/aapt2"; }
                adb -s "$serial" push "$simplifyNext/apkMount.sh" /data/local/tmp/apkMount.sh &>/dev/null && adb -s "$serial" shell "chmod +x /data/local/tmp/apkMount.sh"

                stockFileName=$(basename "$stockAPK" 2>/dev/null)
                patchedFileName=$(basename "$patchedAPK" 2>/dev/null)
                adb -s $serial push "$stockAPK" "/data/local/tmp"
                adb -s $serial push "$patchedAPK" "/data/local/tmp"
                adb -s $serial exec-out su -mm -c "/system/bin/sh /data/local/tmp/apkMount.sh \"/data/local/tmp/$stockFileName\" \"/data/local/tmp/$patchedFileName\"" | tee -a "$SimplUsr/mountLog.txt"
                adb -s $serial shell "rm -f \"/data/local/tmp/$stockFileName\" \"/data/local/tmp/$patchedFileName\""
              fi
              echo "~~~~~~~~~~~~~~~~~~~~END~~~~~~~~~~~~~~~~~~~~" >> "$SimplUsr/mountLog.txt"
            fi
          else
            break
          fi
        done
      else
        if [ $EnableOptionalFeatures == true ]; then
          if [ $isAndroid == true ] && [ $foundTermuxAPI == true ]; then
            termux-media-player play "$simplifyNext/error.mp3" >/dev/null
            termux-clipboard-set < "$patcherLog"
          elif [ $isMacOS == true ]; then
            afplay "$simplifyNext/error.mp3"
            pbcopy < "$patcherLog"
          else
            mpv -V &>/dev/null && mpv "$simplifyNext/error.mp3" >/dev/null
            wl-copy -v &>/dev/null && wl-copy < "$patcherLog"
          fi
        fi
        isPatchingSucceeded=false
        if grep -q "OutOfMemory" "$patcherLog"; then
          echo -e "$bad ${Red}OutOfMemoryError${Reset}: ${Yellow}Device RAM overloaded!${Reset}\n ${Blue}Solutions${Reset}:\n   1. ${Yellow}Close background apps.${Reset}\n   2. ${Yellow}Use device with >${memSize}GB RAM for patching apk.${Reset}"
        else
          bugReportURL="https://github.com/$patches/issues"
          curl -fsL "$bugReportURL" &>/dev/null || bugReportURL="https://gitlab.com/$patches/-/work_items"
          if [ $isAndroid == true ]; then termux-open-url "$bugReportURL"; elif [ $isMacOS == true ]; then open "$bugReportURL"; else xdg-open "$bugReportURL" &>/dev/null; fi
        fi
        rm -rf "$SimplUsr/$patchedAppsFilenameFormat-temporary-files"
      fi
      echo; read -p "Press Enter to continue..."
      [ "$rmPatchedApk" == "true" ] && { rm -f "$patchedAPK"; patched=null; } || patched="$patchedAPK"
      [ $isPatchingSucceeded == true ] && patchedAppsJson
  fi
}
