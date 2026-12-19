#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

getSerial() {
  deviceCount=$(adb devices | grep -c "device$")
  if [ $deviceCount -eq 0 ]; then
    serial=
  elif [ $deviceCount -eq 1 ]; then
    serial=$(adb devices | grep "device$" | awk '{print $1}')
  else
    serials=($(adb devices | grep "device$" | awk '{print $1}'))
    device=()
    for i in "${!serials[@]}"; do
      serial="${serials[i]}"
      device+=("$(adb -s $serial shell "getprop ro.product.manufacturer && getprop ro.product.model" | xargs)")
      models+=("$(adb -s $serial shell getprop ro.product.model)")
    done
    if menu device bButtons serials; then
      serial="${serials[selected_option_idx]}"
    fi
  fi
  [ -n "$serial" ] && echo -e "$info serial: $serial"
}

runCmd() {
  cmd=${1}
  if [ $isAndroid == true ]; then
    if [ $su == true ]; then
      [ "$(su -c 'getenforce 2>/dev/null')" = "Enforcing" ] && { su -c "setenforce 0"; writeSELinux=true; } || writeSELinux=false
      su -c "$cmd"
      [ $writeSELinux == true ] && su -c "setenforce 1"
    elif rish -c "id" &>/dev/null; then
      rish -c "$cmd"
    elif adb -s $(adb devices | grep "device$" | awk '{print $1}' | tail -1) shell "id" &>/dev/null; then
      adb -s $(adb devices 2>/dev/null | grep "device$" | awk '{print $1}' | tail -1) $cmd
    fi
  else
    adb -s $serial $cmd
  fi
}

shellCmd() {
  cmd=$1
  if [ $isAndroid == true ]; then
    if [ $su == true ] || rish -c "id" &>/dev/null; then
      runCmd "$cmd"
    elif adb -s $(adb devices | grep "device$" | awk '{print $1}' | tail -1) shell "id" &>/dev/null; then
      runCmd "shell $cmd"
    fi
  else
    runCmd "shell $cmd"
  fi
}

pullFile() {
  sourceFile=$1
  targetFile=$2
  if [ $isAndroid == true ]; then
    if [ $su == true ] || rish -c "id" &>/dev/null; then
      runCmd "cp $sourceFile $targetFile"
    elif adb -s $(adb devices | grep "device$" | awk '{print $1}' | tail -1) shell "id" &>/dev/null; then
      runCmd "pull $sourceFile $targetFile"
    fi
  else
    runCmd "pull $sourceFile $targetFile"
  fi
}

verify() {
  package=$1
  cmdOut=$(shellCmd "pm path $package")
  basePath=$(cut -d ':' -f2 <<< "$cmdOut" | head -1); unset cmdOut
  pullFile $basePath $Download/$package.apk
  appInfo=$($aapt2 dump badging "$Download/$package.apk" 2>/dev/null)
  package=$(awk -F"'" '/package/ {print $2}' <<< "$appInfo" | head -1)
  appName=$(awk -F"'" '/application-label:/ {print $2}' <<< "$appInfo")
  version=$(sed -n "s/.*versionName='\([^']*\)'.*/\1/p" <<< "$appInfo")
  versionCode=$(sed -n "s/.*versionCode='\([^']*\)'.*/\1/p" <<< "$appInfo")
  echo -e "$appName ($package) v$version ($versionCode)"
  if [ $isAndroid == true ]; then
    pkgInstall "apksigner"
    $java -jar $PREFIX/share/java/apksigner.jar verify --print-certs "$Download/$package.apk" | grep "certificate DN:" | head -1 | cut -d: -f2-
  else
    $apksigner verify --print-certs "$Download/$package.apk" | grep "certificate DN:" | head -1 | cut -d: -f2-
  fi
}

exportApp() {
  package=$1
  mapfile -t cmdOut < <(shellCmd "pm path $package")
  packagePath=("${cmdOut[@]#package:}"); unset cmdOut
  if [ ${#packagePath[@]} -eq 1 ]; then
    filePath="$Download/${appName}_v${version}-${versionCode}.apk"
    mv $Download/$package.apk "$filePath"
  else
    mkdir -p $Download/$package
    mv $Download/$package.apk $Download/$package/base.apk
    for ((i=1; i<${#packagePath[@]}; i++)); do
      pullFile ${packagePath[i]} $Download/$package
    done
    bsdtar --format=zip -c -f - -C "$Download/$package" . | pv -t -b -r > "$Download/${appName}_v${version}-${versionCode}.apks" && rm -rf "$Download/$package"
    antisplitApp "$Download/${appName}_v${version}-${versionCode}.apks" $package
  fi
  echo "filePath: $filePath"
}

installedAppPicker() {
  package=$1
  appName=$2
  pickers=(selectedApp 3rdPartyApp systemApp)
  pickerd=("$appName ($package)" "third-party (installed) apps only" "system (pre-installed) apps only")
  if menu pickers bButtons pickerd; then
    picker="${pickers[selected_option_idx]}"
    if [ "$picker" == "selectedApp" ]; then
      verify $package
      confirmPrompt "Do you want to export $appName app?" ynButtons && exportApp $package || rm -f $Download/$package.apk
    else
      [ "$picker" == "3rdPartyApp" ] && arg="-3" || arg="-s"
      mapfile -t cmdOut < <(shellCmd "pm list packages $arg")
      packages=("${cmdOut[@]#package:}")
      if menu packages bButtons; then
        package=${packages[selected_option_idx]}
        verify $package
        confirmPrompt "Do you want to export $appName app?" ynButtons && exportApp $package || rm -f $Download/$package.apk
      fi
    fi
  fi
}

BuildPatches() {
  pkgInstall "git"
  if [ $isMacOS == true ]; then
    /usr/local/bin/sdkmanager $(/usr/local/bin/sdkmanager --list | grep "^  platforms;" | awk '{print $1}' | grep -E "platforms;android-[0-9]+$" | sort -V | tail -1)
    /usr/local/bin/sdkmanager --update
    SDK_DIR="$HOME/Library/Android/sdk"
  else
    if [ $isDebian == true ] || [ $isArchLinux == true ]; then
      if [ ! -f "$HOME/Android/Sdk/cmdline-tools/latest/bin/sdkmanager" ]; then
        cmdlinetoolslatest=$(curl -sL https://developer.android.com/studio | grep -o "https://dl.google.com/android/repository/commandlinetools-linux-[0-9]*_latest.zip" | head -1 | awk -F'[-_]' '{print $3}')
        curl -L --progress-bar -C - -o "$HOME/Downloads/commandlinetools-linux-${cmdlinetoolslatest}_latest.zip" "https://dl.google.com/android/repository/commandlinetools-linux-${cmdlinetoolslatest}_latest.zip"
        mkdir -p ~/Android/Sdk/cmdline-tools/latest
        pv "$HOME/Downloads/commandlinetools-linux-${cmdlinetoolslatest}_latest.zip" | bsdtar -xf - -C "$HOME/Android/Sdk/cmdline-tools/latest" --strip-components 1
        rm -f "$HOME/Downloads/commandlinetools-linux-${cmdlinetoolslatest}_latest.zip"
        chmod +x ~/Android/Sdk/cmdline-tools/latest/bin/sdkmanager
        ~/Android/Sdk/cmdline-tools/latest/bin/sdkmanager --version
        yes | ~/Android/Sdk/cmdline-tools/latest/bin/sdkmanager --licenses
        ~/Android/Sdk/cmdline-tools/latest/bin/sdkmanager $($HOME/Android/Sdk/cmdline-tools/latest/bin/sdkmanager --list | grep "^  build-tools;" | awk '{print $1}' | tail -1)
        grep -qxF 'export PATH="$HOME/Android/Sdk/build-tools/$(ls $HOME/Android/Sdk/build-tools | sort -V | tail -1):$PATH"' ~/.android-env || echo 'export PATH="$HOME/Android/Sdk/build-tools/$(ls $HOME/Android/Sdk/build-tools | sort -V | tail -1):$PATH"' >> ~/.android-env && source ~/.android-env
      fi
    fi
    [ $isBazzite == true ] && sdkmanager="/home/linuxbrew/.linuxbrew/share/android-commandlinetools/cmdline-tools/latest/bin/sdkmanager" || sdkmanager="$HOME/Android/Sdk/cmdline-tools/latest/bin/sdkmanager"
    $sdkmanager $($sdkmanager --list | grep "^  platforms;" | awk '{print $1}' | grep -E "platforms;android-[0-9]+$" | sort -V | tail -1)
    $sdkmanager --update
    SDK_DIR="$HOME/Android/Sdk"
  fi
  if [ ! -d "$sourceDir/$(basename $patches)" ]; then
    webURL="https://github.com/$patches"; curl -fsL "$webURL" &>/dev/null || webURL="https://gitlab.com/$patches"
    (cd "$sourceDir" && git clone "$webURL")
  else
    (cd "$sourceDir/$(basename $patches)" && git fetch origin)
  fi
  wd=$(pwd)
  cd "$sourceDir/$(basename $patches)"
  echo "sdk.dir=$SDK_DIR" > local.properties
  export ANDROID_HOME=$SDK_DIR
  export GITHUB_ACTOR=$ghUser
  export GITHUB_TOKEN=$ghToken
  ./gradlew clean :patches:buildAndroid generatePatchesList
  rm -f $sourceDir/patches-*.{mpp,rvp,json}
  cp $(ls patches/build/libs/patches-*.{mpp,rvp} 2>/dev/null | grep -vE "javadoc|sources") $sourceDir
  patchesVersion=$(ls patches/build/libs/patches-*.{mpp,rvp} 2>/dev/null | grep -vE "javadoc|sources" | xargs -n 1 basename | sed -E 's/^patches-|\.(mpp|rvp)$//g')
  patchesJson="$sourceDir/patches.json"
  cp patches-list.json $patchesJson
  [ $cli == "MorpheApp/morphe-cli" ] && jq '.patches | map(.compatiblePackages |= (if . == null then null else to_entries | map({name: .key, versions: .value}) end))' "$patchesJson" > "tmp.json" && mv "tmp.json" "$patchesJson"
  rm -rf patches/build/
  cd $wd
  checkInternet && fetchAppsInfo
}

webLinksMgr() {
    package=$1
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
}
