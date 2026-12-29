#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

isRipLocale=true  # RipLocale: options: true / false | it's delete locale (language) from patched apk file except device specific locale by default
isRipDpi=true  # RipDpi: options: true / false | it's delete dpi from patched apk file except device specific dpi by default
isRipLib=true  # RipLib: options: true / false | it's delete lib dir from patched apk file except device specific arch lib by default
isContinueOnError=false

isEnableStartupAnimation=true
isStartupAnimationDuration="3.0"

isDns="Cloudflare"

isAutoUpdatesScript=true
isAutoUpdatesDependencies=true
isAutoUpdateAPKEditor=true
isMppBundleFetchMethod="PATCH_BUNDLE"
isReseamBundleFetchMethod="PATCH_BUNDLE"
([ -f "/etc/os-release" ] && [ $(uname -m) == "x86_64" ]) && isReseamCliProvider="Reseam/reseam" || isReseamCliProvider="arghya339/reseam"
isCliRelChl="Auto"
isGmsRelChl="Auto"
isHideOutdatedGetPatched=true

isEnableOptionalFeatures=true
isSearchEngine=DuckDuckGo
isAllowUniversalPatches=false

isHighlightedButtonSymbol="27A4"
isToggleSymbol="Toggle"
isSecureSymbol="Asterisk"

isRmPtchrLog=false
isRmStockApk=false
isRmPatchedApk=false

isU=0  # Install Package for: options: 0 (default-user) / 1 (all-users)
isK=false  # Allow Downgrade with keeps App data: options: 0 (false) / 1 (true) | default 0 because it's required reboot after pkg install.
isG=false  # Grant All Runtime Permissions: options: 0 (false) / 1 (true) | default 0 due to Security Risk
isT=false  # Installed as test-only app: options: 0 (false) / 1 (true)
isL=true  # Bypass Low Target SDK Bolck: options: 1 (true) / 0 (false) | it's allow Android 14+ to install apps that target below API level 23 (Android 6 and below).
isV=true  # Disable Play Protect Package Verification: options: 1 (true) / 0 (false)
isA=false  # Disable Verify ADB installs: options: 0 (false) / 1 (true) | 'Disable Play Protect' is Enabled; this makes Enabling 'Disable Verify ADB installs' unnecessary
isI="com.android.vending"  # Installer package: options: com.android.vending (PlayStore) / com.android.packageinstaller (PackageInstaller) / com.android.shell (Shell) / adb
isR=true  # Reinstall Existing Installed Package: options: 1 (true) / 0 (false) | default 1 because without this app can't be installed if installed and to-be-installed version code are same.
isB=false  # Enable Version Roolback: options: 0 (false) / 1 (true)

all_key=(RipLocale RipDpi RipLib ContinueOnError EnableStartupAnimation StartupAnimationDuration DNS AutoUpdatesScript AutoUpdatesDependencies AutoUpdateAPKEditor MppBundleFetchMethod ReseamBundleFetchMethod ReseamCliProvider CliRelChl GmsRelChl HideOutdatedGetPatched EnableOptionalFeatures SearchEngine AllowUniversalPatches HighlightedButtonSymbol ToggleSymbol SecureSymbol rmPtchrLog rmStockApk rmPatchedApk jdk)
all_value=("$isRipLocale" "$isRipDpi" "$isRipLib" "$isContinueOnError" "$isEnableStartupAnimation" "$isStartupAnimationDuration" "$isDns" "$isAutoUpdatesScript" "$isAutoUpdatesDependencies" "$isAutoUpdateAPKEditor" "$isMppBundleFetchMethod" "$isReseamBundleFetchMethod" "$isReseamCliProvider" "$isCliRelChl" "$isGmsRelChl" "$isHideOutdatedGetPatched" "$isEnableOptionalFeatures" "$isSearchEngine" "$isAllowUniversalPatches" "$isHighlightedButtonSymbol" "$isToggleSymbol" "$isSecureSymbol" "$isRmPtchrLog" "$isRmStockApk" "$isRmPatchedApk" "$isJdk")
[ $isAndroid == true ] && { all_key+=(AutoUpdateAapt2 AutoUpdateTermux); all_value+=("$isAutoUpdateAapt2" "$isAutoUpdateTermux"); }
all_key+=(InstallPackageFor KeepsData GrantAllRuntimePermissions InstalledAsTestOnly DisablePlayProtect DisableVerifyAdbInstalls Installer Reinstall EnableRoolback)
all_value+=("$isU" "$isK" "$isG" "$isT" "$isV" "$isA" "$isI" "$isR" "$isB")
if [ -n "$Android" ]; then
  [ $Android -ge 14 ] && { all_key+=(BypassLowTargetSdkBolck); all_value+=("$isL"); }
fi
for i in "${!all_key[@]}"; do
  ! jq -e --arg key "${all_key[i]}" 'has($key)' "$simplifyNextJson" &>/dev/null && config "${all_key[i]}" "${all_value[i]}"
done

reloadConfig() {
  RipLocale="$(jq -r '.RipLocale' "$simplifyNextJson" 2>/dev/null)"
  RipDpi="$(jq -r '.RipDpi' "$simplifyNextJson" 2>/dev/null)"
  RipLib="$(jq -r '.RipLib' "$simplifyNextJson" 2>/dev/null)"
  ContinueOnError=$(jq -r '.ContinueOnError' "$simplifyNextJson" 2>/dev/null)

  EnableStartupAnimation=$(jq -r '.EnableStartupAnimation' "$simplifyNextJson" 2>/dev/null)
  StartupAnimationDuration=$(jq -r '.StartupAnimationDuration' "$simplifyNextJson" 2>/dev/null)

  AutoUpdatesScript="$(jq -r '.AutoUpdatesScript' "$simplifyNextJson" 2>/dev/null)"
  AutoUpdatesDependencies="$(jq -r '.AutoUpdatesDependencies' "$simplifyNextJson" 2>/dev/null)"

  AutoUpdateAPKEditor=$(jq -r '.AutoUpdateAPKEditor' "$simplifyNextJson" 2>/dev/null)
  MppBundleFetchMethod=$(jq -r '.MppBundleFetchMethod' "$simplifyNextJson" 2>/dev/null)
  ReseamBundleFetchMethod=$(jq -r '.ReseamBundleFetchMethod' "$simplifyNextJson" 2>/dev/null)
  ReseamCliProvider=$(jq -r '.ReseamCliProvider' "$simplifyNextJson" 2>/dev/null)
  CliRelChl=$(jq -r '.CliRelChl' "$simplifyNextJson" 2>/dev/null)
  GmsRelChl=$(jq -r '.GmsRelChl' "$simplifyNextJson" 2>/dev/null)
  HideOutdatedGetPatched=$(jq -r '.HideOutdatedGetPatched' "$simplifyNextJson" 2>/dev/null)

  EnableOptionalFeatures=$(jq -r '.EnableOptionalFeatures' "$simplifyNextJson" 2>/dev/null)

  AllowUniversalPatches="$(jq -r '.AllowUniversalPatches' "$simplifyNextJson" 2>/dev/null)"

  rmPtchrLog=$(jq -r '.rmPtchrLog' "$simplifyNextJson" 2>/dev/null)
  rmStockApk="$(jq -r '.rmStockApk' "$simplifyNextJson" 2>/dev/null)"
  rmPatchedApk="$(jq -r '.rmPatchedApk' "$simplifyNextJson" 2>/dev/null)"

  AutoUpdatesTermux=$(jq -r '.AutoUpdatesTermux' "$simplifyNextJson" 2>/dev/null)
  jdk=$(jq -r '.jdk' "$simplifyNextJson" 2>/dev/null)
  jq -e '.JvmHeapSize != null' "$simplifyNextJson" &>/dev/null && JvmHeapSize=$(jq -r '.JvmHeapSize' "$simplifyNextJson" 2>/dev/null) || JvmHeapSize=
}; reloadConfig

loadSearchEngine() {
  SearchEngine=$(jq -r '.SearchEngine' "$simplifyNextJson" 2>/dev/null)
  case "$SearchEngine" in
    DuckDuckGo) selected_se_idx=0; SearchURL="https://duckduckgo.com/?ia=web&q=(site%3Auptodown.com+OR+site%3Aapkpure.com)+-site%3Aapkmirror.com+-site%3Aplay.google.com+" ;;
    Brave) selected_se_idx=1; SearchURL="https://search.brave.com/search?q=%28site%3Auptodown.com+OR+site%3Aapkpure.com%29+-site%3Aapkmirror.com+-site%3Aplay.google.com+" ;;
    Google) selected_se_idx=2; SearchURL="https://www.google.com/search?q=%28uptodown.com+OR+apkpure.com%29+" ;;  # +-site%3Aapkmirror.com+-site%3Aplay.google.com
    Bing) selected_se_idx=3; SearchURL="https://www.bing.com/search?q=%28site%3Auptodown.com+OR+site%3Aapkpure.com%29+-site%3Aapkmirror.com+-site%3Aplay.google.com+" ;;
    Yahoo) selected_se_idx=4; SearchURL="https://search.yahoo.com/search?p=%28site%3Auptodown.com+OR+site%3Aapkpure.com%29+-site%3Aapkmirror.com+-site%3Aplay.google.com+" ;;
    Ecosia) selected_se_idx=5; SearchURL="https://www.ecosia.org/search?q=%28site%3Auptodown.com+OR+site%3Aapkpure.com%29+-site%3Aapkmirror.com+-site%3Aplay.google.com+" ;;
    Yandex) selected_se_idx=6; SearchURL="https://yandex.com/search?text=(uptodown.com+OR+apkpure.com)+" ;;
    Startpage) selected_se_idx=7; SearchURL="https://www.startpage.com/sp/search?query=" ;;
    Kagi) selected_se_idx=8; SearchURL="https://kagi.com/search?q=" ;;
    Qwant) selected_se_idx=9; SearchURL="https://www.qwant.com/?q=" ;;
    Naver) selected_se_idx=10; SearchURL="https://search.naver.com/search.naver?query=" ;;
    Baidu) selected_se_idx=11; SearchURL="https://www.baidu.com/s?wd=" ;;
    *) selected_se_idx=12; SearchURL="$(jq -r '.SearchURL' "$simplifyNextJson" 2>/dev/null)" ;;
  esac
}; loadSearchEngine

loadDns() {
  DNS="$(jq -r '.DNS' "$simplifyNextJson" 2>/dev/null)"
  case "$DNS" in
    System) selected_dns_idx=0; DoH=""; IP="" ;;
    Cloudflare) selected_dns_idx=1; DoH="https://cloudflare-dns.com/dns-query"; IP="1.1.1.1,1.0.0.1" ;;
    Google) selected_dns_idx=2; DoH="https://dns.google/dns-query"; IP="8.8.8.8,8.8.4.4" ;;
    OpenDNS) selected_dns_idx=3; DoH="https://dns.opendns.com/dns-query"; IP="208.67.222.222,208.67.220.220" ;;
    AdGuard) selected_dns_idx=4; DoH="https://dns.adguard-dns.com/dns-query"; IP="94.140.14.14,94.140.15.15" ;;
    NextDNS) selected_dns_idx=5; DoH="https://dns.nextdns.io"; IP="45.90.28.0,45.90.30.0" ;;
    CleanBrowsing) selected_dns_idx=6; DoH="https://doh.cleanbrowsing.org/doh/security-filter/"; IP="185.228.168.9,185.228.169.9" ;;
    Quad9) selected_dns_idx=7; DoH="https://dns.quad9.net/dns-query"; IP="9.9.9.9,149.112.112.112" ;;
    ControlD) selected_dns_idx=8; DoH="https://freedns.controld.com/p0"; IP="76.76.2.0,76.76.10.0" ;;
    *) selected_dns_idx=9; DoH="$(jq -r '.DoH' "$simplifyNextJson" 2>/dev/null)"; IP="$(jq -r '.IP' "$simplifyNextJson" 2>/dev/null)" ;;
  esac
  [ -n "$DoH" ] && dohArg=("--doh-url" "$DoH") || dohArg=()
  [ -n "$IP" ] && ipArg=("--async-dns=true" "--async-dns-server=$IP") || ipArg=()
}; loadDns

openUrl() { if [ $isAndroid == true ]; then termux-open-url "$1"; elif [ $isMacOS == true ]; then open "$1"; else xdg-open "$1" &>/dev/null; fi; }

reloadGhAuth() {
  if gh auth status &>/dev/null; then
    GH="GitHub"; ghToken=$(gh auth token)
  elif glab auth status &>/dev/null; then
    GH="GitLab"; ghToken=$(glab auth status -t 2>&1 | tail -1 | awk '{print $NF}')
  elif gitea auth status &>/dev/null; then
    GH=""; ghToken=$(gitea auth token)
  elif jq -e '.PAT' "$simplifyNextJson" &>/dev/null; then
    GH=$(jq -r '.GH' "$simplifyNextJson" 2>/dev/null)
    ghToken=$(jq -r '.PAT' "$simplifyNextJson" 2>/dev/null)
  fi
  if [ -n "$ghToken" ]; then
    case "$GH" in
      GitHub) ghAuthH="-H \"Authorization: Bearer $ghToken\"" ;;
      GitLab) glabAuthH="-H \"Authorization: Bearer $ghToken\"" ;;
      *) gtAuthH="-H \"Authorization: Bearer $ghToken\"" ;;
    esac
  else
    ghAuthH=""; glabAuthH=""; gtAuthH=""
  fi
  ghUser=$(jq -r '.USER // ""' "$simplifyNextJson" 2>/dev/null)
}; reloadGhAuth

genPMCmd() {
  InstallPackageFor=$(jq -r '.InstallPackageFor' "$simplifyNextJson" 2>/dev/null)
  KeepsData=$(jq -r '.KeepsData' "$simplifyNextJson" 2>/dev/null)
  GrantAllRuntimePermissions=$(jq -r '.GrantAllRuntimePermissions' "$simplifyNextJson" 2>/dev/null)
  InstalledAsTestOnly=$(jq -r '.InstalledAsTestOnly' "$simplifyNextJson" 2>/dev/null)
  if [ -n "$Android" ]; then
    [ $Android -ge 14 ] && BypassLowTargetSdkBolck=$(jq -r '.BypassLowTargetSdkBolck' "$simplifyNextJson" 2>/dev/null)
  fi
  DisablePlayProtect=$(jq -r '.DisablePlayProtect' "$simplifyNextJson" 2>/dev/null)
  DisableVerifyAdbInstalls=$(jq -r '.DisableVerifyAdbInstalls' "$simplifyNextJson" 2>/dev/null)
  Installer=$(jq -r '.Installer' "$simplifyNextJson" 2>/dev/null)
  Reinstall=$(jq -r '.Reinstall' "$simplifyNextJson" 2>/dev/null)
  EnableRoolback=$(jq -r '.EnableRoolback' "$simplifyNextJson" 2>/dev/null)

  if [ $isAndroid == true ]; then
    [ $InstallPackageFor -eq 0 ] && pmCmd="--user $(am get-current-user)" || pmCmd="--user all"
  else
    ([ -n "$serial" ] && [ $InstallPackageFor -eq 0 ]) && pmCmd="--user $(adb -s $serial shell am get-current-user)" || pmCmd="--user all"
  fi
  [ "$GrantAllRuntimePermissions" == true ] && pmCmd+=" -g"
  [ "$InstalledAsTestOnly" == true ] && pmCmd+=" -t"
  if [ -n "$Android" ]; then
    if [ $Android -ge 14 ]; then
      [ "$BypassLowTargetSdkBolck" == true ] && pmCmd+=" --bypass-low-target-sdk-block"
    fi
  fi
  case "$Installer" in
    "com.android.vending") pmCmd+=" -i com.android.vending" ;;
    "com.android.packageinstaller") pmCmd+=" -i com.android.packageinstaller" ;;
    "com.android.shell") pmCmd+=" -i com.android.shell" ;;
    "adb") pmCmd+=" -i adb" ;;
  esac
  [ "$Reinstall" == true ] && pmCmd+=" -r"
  [ $EnableRoolback == true ] && pmCmd+=" --enable-rollback"
}; genPMCmd

if [ $isAndroid == false ] && [ -n "$serial" ]; then
  config "ABI" "$cpuAbi"
  config "LOCALE" "$locale"
  config "DENSITY" "$density"
fi
if [ $isAndroid == false ]; then
  jq -e '.ABI != null' "$simplifyNextJson" >/dev/null 2>&1 && cpuAbi="$(jq -r '.ABI' "$simplifyNextJson" 2>/dev/null)" || cpuAbi=
  if jq -e '.LOCALE != null' "$simplifyNextJson" &>/dev/null; then
    locale="$(jq -r '.LOCALE' "$simplifyNextJson" 2>/dev/null)"
    lang=$(cut -d'-' -f1 <<< "$locale")
  else
    locale=; lang=
  fi
  jq -e '.DENSITY != null' "$simplifyNextJson" >/dev/null 2>&1 && density="$(jq -r '.DENSITY' "$simplifyNextJson" 2>/dev/null)" || density=
fi

ripLocaleGen() {
  if [ $RipLocale == true ] && [ -n "$locale" ]; then
    if [ $isAndroid == true ]; then
      locale=$(getprop persist.sys.locale)
      [ -z $locale ] && locale=$(getprop ro.product.locale)
      lang=$(cut -d'-' -f1 <<< "$locale")
    else
      locale="$(jq -r '.LOCALE' "$simplifyNextJson" 2>/dev/null)"
      [ -n "$locale" ] && lang=$(cut -d'-' -f1 <<< "$locale")
    fi
  else
    lang="[a-z][a-z]"
  fi
}; ripLocaleGen

ripDpiGen() {
  if [ $RipDpi == true ] && [ -n "$density" ]; then
    if [ "$density" -le "120" ]; then
      lcd_dpi="ldpi"  # Low Density
    elif [ "$density" -le "160" ]; then
      lcd_dpi="mdpi"  # Medium Density
    elif [ "$density" -le "213" ]; then
      lcd_dpi="tvdpi"  # TV Density
    elif [ "$density" -le "240" ]; then
      lcd_dpi="hdpi"  # High Density
    elif [ "$density" -le "320" ]; then
      lcd_dpi="xhdpi"  # Extra High Density
    elif [ "$density" -le "480" ]; then
      lcd_dpi="xxhdpi"  # Extra Extra High Density
    elif [ "$density" -gt "480" ] || [ "$density" -ge "640" ]; then
      lcd_dpi="xxxhdpi"  # Extra Extra Extra High Density
    else
      lcd_dpi="*dpi"
    fi
  else
    lcd_dpi="*dpi"
  fi
}; ripDpiGen

ripLibGen() {
  if [ $RipLib == true ] && [ -n "$cpuAbi" ]; then
    all_arch="arm64-v8a armeabi-v7a x86_64 x86"
    ripLib=""
    stripLibs="--striplibs=$cpuAbi"
    keepLib="--abi=$cpuAbi"
    for current_arch in $all_arch; do
      if [ "$current_arch" != "$cpuAbi" ]; then
        if [ -z "$ripLib" ]; then
          ripLib="--rip-lib=$current_arch"
        else
          ripLib="$ripLib --rip-lib=$current_arch"
        fi
      fi
    done
  else
    ripLib=""; stripLibs=""; keepLib=""
  fi
}; ripLibGen

dlBCP() {
  # Download BCP (Bouncy Castle Provider) | https://mvnrepository.com/artifact/org.bouncycastle/bcprov-jdk18on
  latest=$(curl -s "https://repo1.maven.org/maven2/org/bouncycastle/bcprov-jdk18on/maven-metadata.xml" | awk -F'[<>]' '/<latest>/{print $3}')
  localBCP=$(find "$simplifyNext" -type f -name "bcprov-jdk18on-*.jar" -print -quit)
  if [ -f "$localBCP" ]; then
    [ "$(basename "$localBCP" 2>/dev/null)" != "bcprov-jdk18on-$latest.jar" ] && rm -f "$localBCP"
  fi
  [ ! -f "$simplifyNext/bcprov-jdk18on-$latest.jar" ] && curl -C - -L --progress-bar -o "$simplifyNext/bcprov-jdk18on-$latest.jar" "https://repo1.maven.org/maven2/org/bouncycastle/bcprov-jdk18on/$latest/bcprov-jdk18on-$latest.jar"
}

# Generate BKS (Bouncy Castle Keystore) Keystore
genKeystore() {
  dlBCP
  # Generate BKS Keystore
  pButtons=("<Auto>" "Manually")
  if confirmPrompt "How would you like to generate the Android Keystore?" pButtons; then
    [ -f "$simplifyNext/ks.json" ] && rm -f "$simplifyNext/ks.json"
    alias="SimplifyNext"; cn="SimplifyNext"; org="SimplifyNext"; storepass="SimplifyNext"; keypass="SimplifyNext"
    [ -f "$simplifyNext/ks.keystore" ] && rm -f "$simplifyNext/ks.keystore"
    $keytool -genkey -v -keystore "$simplifyNext/ks.keystore" -storetype BKS -providerclass org.bouncycastle.jce.provider.BouncyCastleProvider -providerpath "$simplifyNext/bcprov-jdk18on-$latest.jar" -alias "$alias" -keyalg RSA -sigalg SHA256withRSA -keysize 4096 -validity 70080 -dname "CN=$cn" -storepass "$storepass" -keypass "$keypass"
    [ -f "$simplifyNext/ks.p12" ] && rm -f "$simplifyNext/ks.p12"
    $keytool -genkeypair -v -keystore "$simplifyNext/ks.p12" -storetype PKCS12 -alias "$alias" -keyalg EC -keysize 256 -sigalg SHA256withECDSA -validity 9131 -dname "CN=$cn, O=$org" -storepass "$storepass" -keypass "$keypass" -noprompt
  else
    keys=(alias CN O storepass keypass)  # OU L S C
    prompts=(alias "CN (Common Name)" "O (Organization)" storepass keypass)  # "OU (Organizational Unit)" "L (Locality)" "S (State)" "C (Country Code)"
    descriptions=("name for your key" "your name or company name" "your company name" "password for keystore file itself" "password for individual key inside keystore file")  # "your department or team name" "your city" "your state" "2-letter country code"
    inputs=()
    ksJson="{"
    for i in "${!keys[@]}"; do
      echo -e "ⓘ ${descriptions[i]}"
      read -r -p "${prompts[i]}: " -i "SimplifyNext" -e input
      [ -z "$input" ] && { echo -e "$notice ${prompts[i]} cannot be empty!! Please try again."; ((i--)); continue; }
      inputs+=("$input")
      ksJson+="\"${keys[i]}\": \"${inputs[i]}\","
    done
    ksJson="${ksJson%,}}"
    jq <<< "$ksJson"
    if confirmPrompt "Would you like to generate keystore?" ynButtons; then
      jq <<< "$ksJson" > $simplifyNext/ks.json
      alias="${inputs[0]}"; cn="${inputs[1]}"; org="${inputs[2]}"; storepass="${inputs[3]}"; keypass="${inputs[4]}"
      [ -f "$simplifyNext/ks.keystore" ] && rm -f "$simplifyNext/ks.keystore"
      $keytool -genkey -v -keystore "$simplifyNext/ks.keystore" -storetype BKS -providerclass org.bouncycastle.jce.provider.BouncyCastleProvider -providerpath "$simplifyNext/bcprov-jdk18on-$latest.jar" -alias "$alias" -keyalg RSA -sigalg SHA256withRSA -keysize 4096 -validity 70080 -dname "CN=$cn" -storepass "$storepass" -keypass "$keypass"
      [ -f "$simplifyNext/ks.p12" ] && rm -f "$simplifyNext/ks.p12"
      $keytool -genkeypair -v -keystore "$simplifyNext/ks.p12" -storetype PKCS12 -alias "$alias" -keyalg EC -keysize 256 -sigalg SHA256withECDSA -validity 9131 -dname "CN=$cn, O=$org" -storepass "$storepass" -keypass "$keypass" -noprompt
    fi
  fi

  # Verification
  if [ -f "$simplifyNext/ks.keystore" ]; then
    list=$($keytool -list -v -keystore "$simplifyNext/ks.keystore" -storetype BKS -providerclass org.bouncycastle.jce.provider.BouncyCastleProvider -providerpath "$simplifyNext/bcprov-jdk18on-$latest.jar" -storepass "$storepass")
    grep "Keystore type" <<< "$list" | awk -F': ' '{print $2}'
    grep "Owner:" <<< "$list" | cut -d: -f2- | xargs
  fi
}

toolInfo() {
  echo "Tool Name   : SimplifyNext"
  echo "Tool Version: $localVersion"
  echo "Tool URL    : https://github.com/arghya339/Simplify/tree/next"
}

systemInfo() {
  [ $isAndroid == true ] && echo "TERMUX_VERSION  : $TERMUX_VERSION"
  echo "Bash Version    : $(bash --version | head -1 | cut -d' ' -f4)"
  echo "Java Version    : $($java --version | head -1 | cut -d' ' -f2)"
  echo "Java MaxHeapSize: $($java -XX:+PrintFlagsFinal -version 2>&1 | grep "MaxHeapSize" | awk '{print $4 / 1024 / 1024}' | uniq)M"
}

hostInfo() {
  if [ $isMacOS == true ]; then
    echo "Model Identifier : $(system_profiler SPHardwareDataType | grep "Model Identifier" | awk -F: '{print $2}' | xargs)"
    echo "Product          : $(sw_vers -productName) ${codename} $(sw_vers -ProductVersion)"
    echo "BuildVersion     : $(sw_vers -BuildVersion)"
    echo "Kernel           : $(uname -s) $(uname -r)"
    echo "Architecture     : $(uname -m)"
    read usedGi totalGi perc <<< $(vm_stat | awk -v tb=$(sysctl -n hw.memsize) '/page size/ {ps=$8} /Pages free/ {f=$3} /Pages inactive/ {i=$3} END {f=f+0; i=i+0; used=tb-((f+i)*ps); printf "%.1f %.0f %.0f", used/1024^3, tb/1024^3, (used/tb)*100}')
    echo "Memory           : ${usedGi}Gi / ${totalGi}Gi (${perc}%)"
    echo "Storage          : $(df -h / | awk 'NR==2 {printf "%s / %s (%s)", $3, $2, $5}')"
    echo "Processor Name   : $(sysctl -n machdep.cpu.brand_string)"
    #echo "Processor Speed  : $(system_profiler SPHardwareDataType | grep "Processor Speed" | cut -d: -f2 | xargs)"
    #echo "CPU Frequency Min: $(sysctl -n hw.cpufrequency_min | awk '{printf "%.1f GHz\n", $0 / 1000000000}')"
    echo "CPU Frequency Max: $(sysctl -n hw.cpufrequency_max | awk '{printf "%.1f GHz\n", $0 / 1000000000}')"
    #echo "Logical CPU Core : $(sysctl -n hw.logicalcpu)"
    echo "Physical CPU Core: $(sysctl -n hw.physicalcpu)"
    ( nvram boot-args 2>/dev/null | grep -q "alcid=\|keepsyms" && kextstat 2>/dev/null | grep -q "Lilu\|WhateverGreen\|AppleALC\|VirtualSMC" ) && echo "isOpenCore       : true" || echo "isOpenCore       : false"
  else
    echo "Hardware Model   : $(cat /sys/class/dmi/id/sys_vendor) $(cat /sys/class/dmi/id/product_name)"
    #echo "OS Name          : $(hostnamectl | grep "Operating System" | cut -d: -f2 | xargs)"
    echo "OS Name          : $(grep '^NAME=' /etc/os-release | cut -d= -f2 | tr -d '"')"
    echo "OS Version       : $(grep '^VERSION_ID=' /etc/os-release | cut -d= -f2 | tr -d '"')"
    echo "Kernel           : Linux $(uname -r)"
    echo "Architecture     : $(uname -m)"
    echo "Memory           : $(free | awk '/Mem:/ {printf "%.1fGi / %.1fGi (%.0f%%)", $3/1048576, $2/1048576, ($3/$2)*100}')"
    echo "Storage          : $(df -h / | awk 'NR==2 {printf "%s / %s (%s)", $3, $2, $5}')"
    echo "CPU Model        : $(lscpu | grep "Model name" | cut -d: -f2 | xargs)"
    echo "CPU Frequency    : $(grep "cpu MHz" /proc/cpuinfo | head -1 | awk '{printf "%.1f GHz\n", $4/1000}')"
    echo "CPU Core         : $(nproc --all)"
    lsmod | grep -iq vbox && echo "isVirtualBox     : true" || echo "isVirtualBox     : false"
  fi
}

genBuildVersionCode() {
  ([ $isAndroid == false ] && [ -n "$serial" ]) && bvsdkint=$(adb -s $serial shell getprop ro.build.version.sdk) || bvsdkint=$(getprop ro.build.version.sdk)
  case "$bvsdkint" in
    38) bvc="DAIFUKU" ;;
    37) bvc="CINNAMON_BUN" ;;
    36) bvc="BAKLAVA" ;;
    35) bvc="VANILLA_ICE_CREAM" ;;
    34) bvc="UPSIDE_DOWN_CAKE" ;;
    33) bvc="TIRAMISU" ;;
    32) bvc="S_V2" ;;
    31) bvc="S" ;;
    30) bvc="R" ;;
    29) bvc="Q" ;;
    28) bvc="P" ;;
    27) bvc="O_MR1" ;;
    26) bvc="O" ;;
    25) bvc="N_MR1" ;;
    24) bvc="N" ;;
    23) bvc="M" ;;
    22) bvc="LOLLIPOP_MR1" ;;
    21) bvc="LOLLIPOP" ;;
  esac
}

deviceInfo() {
  genBuildVersionCode
  if [ $isAndroid == true ]; then
    echo "Model          : $(getprop ro.product.manufacturer) $(getprop ro.product.model)"
    echo "Android Version: $(getprop ro.build.version.release)($bvsdkint)-$bvc"
    echo "Build          : $(getprop ro.build.fingerprint)"
    echo "Kernel         : $(uname -s) $(uname -n) $(uname -r)"
    #echo "Supported Archs: $(getprop ro.product.cpu.abilist)"
    echo "Arch           : $cpuAbi"
    echo "Locale         : $locale"
    echo "DPI            : $lcd_dpi ($density)"
    echo "Memory         : $(free | awk '/Mem:/ {printf "%.1fGi / %.1fGi (%.0f%%)", $3/1048576, $2/1048576, ($3/$2)*100}')"
    echo "Storage        : $(df -h /storage/emulated | awk 'NR==2 {printf "%s / %s (%s)", $3, $2, $5}')"
    echo "CPU Model      : $(lscpu | grep "Model name" | cut -d: -f2 | xargs)"
    cpuFreq=$(lscpu | grep "CPU max MHz" | awk '{printf "%.1f GHz\n", $4/1000}' | xargs)
    [ -z "$cpuFreq" ] && cpuFreq=$(grep "cpu MHz" /proc/cpuinfo | head -1 | awk '{printf "%.1f GHz\n", $4/1000}')
    echo "CPU Frequency  : $cpuFreq"
    echo "CPU Core       : $(nproc --all)"
    getprop ro.hardware | grep -q -E "ranchu|goldfish|blue_stacks|waydroid|vbox" && echo "isEmulator     : true" || echo "isEmulator     : false"
  elif [ -n "$serial" ]; then
    echo "Model          : $(adb -s $serial shell getprop ro.product.manufacturer) $(adb -s $serial shell getprop ro.product.model)"
    echo "Android Version: $(adb -s $serial shell getprop ro.build.version.release)($bvsdkint)-$bvc"
    echo "Build          : $(adb -s $serial shell getprop ro.build.fingerprint)"
    echo "Kernel         : $(adb -s $serial shell uname -s) $(adb -s $serial shell uname -n) $(adb -s $serial shell uname -r)"
    #echo "Supported Archs: $(adb -s $serial shell getprop ro.product.cpu.abilist)"
    echo "Arch           : $cpuAbi"
    echo "Locale         : $locale"
    echo "DPI            : $lcd_dpi ($density)"
    echo "Memory         : $(adb -s $serial shell free | awk '/Mem:/ {printf "%.1fGi / %.1fGi (%.0f%%)", $3/1073741824, $2/1073741824, ($3/$2)*100}')"
    echo "Storage        : $(adb -s $serial shell df -h /storage/emulated | awk 'NR==2 {printf "%s / %s (%s)", $3, $2, $5}')"
    cpuModel=$(adb -s $serial shell cat /proc/cpuinfo | grep "model name" | cut -d: -f2 | sort -u | xargs)
    [ -z $cpuModel ] && cpuModel=$(adb -s $serial shell cat /proc/cpuinfo | sed 's/0xd05/Cortex-A55/g; s/0xd0b/Cortex-A76/g' | grep "CPU part" | cut -d: -f2 | sort -u | xargs)
    echo "CPU Model      : $cpuModel"
    cpuFreq=$(adb -s $serial shell "cat /sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq 2>/dev/null" | awk '{printf "%.1f GHz\n", $1/1000000}')
    [ -z "$cpuFreq" ] && cpuFreq=$(adb -s $serial shell 'grep "cpu MHz" /proc/cpuinfo' | head -1 | awk '{printf "%.1f GHz\n", $4/1000}')
    echo "CPU Frequency  : $cpuFreq"
    echo "CPU Core       : $(adb -s $serial shell nproc --all)"
    adb -s $serial shell getprop ro.hardware | grep -q -E "ranchu|goldfish|blue_stacks|waydroid|vbox" && echo "isEmulator     : true" || echo "isEmulator     : false"
  fi
  [ $su == true ] && echo "Device Rooted  : Yes" || echo "Device Rooted  : No"
}

configure() {
  configureOptions=(Customize Updates Delete Import Export Reset Advanced About)
  [ $isAndroid == true ] && configureOptions+=(Share)
  configureDescriptions=("Toggle Symbol" "SimplifyNext Updates" "Delete Apps" "Import Patch Selection" "Export Patch Selection" "Reset Patch Selection" "RipLib" "About SimplifyNext" "Share SimplifyNext")
  selected_setting=0
  while true; do
    menu configureOptions bButtons configureDescriptions "" "$selected_setting" && selected_setting=$selected_option_idx || break
    configureOption="${configureOptions[selected_setting]}"
    case "$configureOption" in
      Customize)
        customizeOptions=("Highlighted Button Symbol" "Toggle Symbol" "Secure Symbol" "Enable Startup Animation")
        [ $EnableStartupAnimation == true ] && customizeOptions+=("Startup Animation Duration")
        selected_customize_opt=0
        while true; do
          menu customizeOptions bButtons "" "" "$selected_customize_opt" && selected_customize_opt=$selected_option_idx || break
          customizeOption="${customizeOptions[selected_customize_opt]}"
          case "$customizeOption" in
            "Highlighted Button Symbol")
              case "$HighlightedButtonSymbol" in
                "27A4") selected_hl_button_symbol=0 ;;
                "27A3") selected_hl_button_symbol=1 ;;
                "27A2") selected_hl_button_symbol=2 ;;
                "25B6") selected_hl_button_symbol=3 ;;
                "25B7") selected_hl_button_symbol=4 ;;
                "276F") selected_hl_button_symbol=5 ;;
                "2771") selected_hl_button_symbol=6 ;;
                "00AA") selected_hl_button_symbol=7 ;;
                "2A20") selected_hl_button_symbol=8 ;;
                "279C") selected_hl_button_symbol=9 ;;
                "279E") selected_hl_button_symbol=10 ;;
                "2794") selected_hl_button_symbol=11 ;;
                "27A0") selected_hl_button_symbol=12 ;;
                "27BE") selected_hl_button_symbol=13 ;;
                "1433") selected_hl_button_symbol=14 ;;
              esac
              symbols=("➤" "➣" "➢" "▶" "▷" "❯" "❱" "»" "⨠" "➜" "➞" "➔" "➠" "➾" "ᐳ")
              unicodes=("27A4" "27A3" "27A2" "25B6" "25B7" "276F" "2771" "00AA" "2A20" "279C" "279E" "2794" "27A0" "27BE" "1433")
              if menu unicodes bButtons symbols "" "$selected_hl_button_symbol"; then
                HighlightedButtonSymbol="${unicodes[selected_option_idx]}"
                config "HighlightedButtonSymbol" "$HighlightedButtonSymbol"
              fi
              ;;
            "Toggle Symbol")
              case "$ToggleSymbol" in
                asteriskBox) selected_toggle_symbol=0 ;;
                hashBox) selected_toggle_symbol=1 ;;
                plusBox) selected_toggle_symbol=2 ;;
                Binary) selected_toggle_symbol=3 ;;
                tickBox) selected_toggle_symbol=4 ;;
                checkBox) selected_toggle_symbol=5 ;;
                Regulus) selected_toggle_symbol=6 ;;
                Toggle) selected_toggle_symbol=7 ;;
                radioButton) selected_toggle_symbol=8 ;;
                Hexagon) selected_toggle_symbol=9 ;;
                Star) selected_toggle_symbol=10 ;;
                Sparkle) selected_toggle_symbol=11 ;;
                Dymond) selected_toggle_symbol=12 ;;
                Flag) selected_toggle_symbol=13 ;;
              esac
              symbols=("[ ]|[*]" "[ ]|[#]" "[ ]|[+]" "[0]|[1]" "[ ]|[✓]" "☐|☑" " |🜲" "〇━|━⚪" "〇|🔘" " |⬢" " |★" " |✦" " |⬧" " |⚑")
              names=(asteriskBox hashBox plusBox Binary tickBox checkBox Regulus Toggle radioButton Hexagon Star Sparkle Dymond Flag)
              if menu names bButtons symbols "" "$selected_toggle_symbol"; then
                ToggleSymbol="${names[selected_option_idx]}"
                config "ToggleSymbol" "$ToggleSymbol"
              fi
              ;;
            "Secure Symbol")
              case "$SecureSymbol" in
                Asterisk) selected_secure_symbol=0 ;;
                solidCircle) selected_secure_symbol=1 ;;
                Hash) selected_secure_symbol=2 ;;
                Multiplication) selected_secure_symbol=3 ;;
                Star) selected_secure_symbol=4 ;;
                Sparkle) selected_secure_symbol=5 ;;
                Dymond) selected_secure_symbol=6 ;;
                Hexagon) selected_secure_symbol=7 ;;
                Square) selected_secure_symbol=8 ;;
                dollarSign) selected_secure_symbol=9 ;;
              esac
              symbols=("*" "●" "#" "×" "★" "✦" "⬧" "⬢" "■" "$")
              names=(Asterisk solidCircle Hash Multiplication Star Sparkle Dymond Hexagon Square dollarSign)
              if menu names bButtons symbols "" "$selected_secure_symbol"; then
                SecureSymbol="${names[selected_option_idx]}"
                config "SecureSymbol" "$SecureSymbol"
              fi
              ;;
            "Enable Startup Animation")
              confirmPrompt "Enable Startup Animation" tfButtons "$EnableStartupAnimation" && EnableStartupAnimation=true || EnableStartupAnimation=false
              config "EnableStartupAnimation" "$EnableStartupAnimation"
              ;;
            "Startup Animation Duration")
              case "$StartupAnimationDuration" in
                "0.5") selected_duration_idx=0 ;;
                "1.0") selected_duration_idx=1 ;;
                "1.5") selected_duration_idx=2 ;;
                "2.0") selected_duration_idx=3 ;;
                "2.5") selected_duration_idx=4 ;;
                "3.0") selected_duration_idx=5 ;;
                "3.5") selected_duration_idx=6 ;;
                "4.0") selected_duration_idx=7 ;;
                "4.5") selected_duration_idx=8 ;;
                "5.0") selected_duration_idx=9 ;;
              esac
              durations=("0.5s" "1.0s" "1.5s" "2.0s" "2.5s" "3.0s" "3.5s" "4.0s" "4.5s" "5.0s")
              if menu durations bButtons "" "" $selected_duration_idx; then
                selected_duration_idx=$selected_option_idx
                selected_duration_str="${durations[selected_duration_idx]}"
                StartupAnimationDuration="${selected_duration_str%s}"
                config "StartupAnimationDuration" "$StartupAnimationDuration"
              fi
              ;;
          esac
          source $simplifyNext/symbol.sh
        done
        ;;
      Updates)
        updatesOptions=("Check for script updates" "View Changelogs" "Check for dependencies updates" "Auto updates script on launch" "Auto updates dependencies on launch" "Auto update APKEditor on launch" "Morphe Patch Bundle Fetching Method" "Reseam Patch Bundle Fetching Method" "Reseam CLI Provider" "CLI release channel" "GMS release channel" "Hide Outdated in Get Patched Apps")
        updatesDescriptions=("Manually updating SimplifyNext" "Check out the latest changes in this update" "Manually updating dependencies" "Auto updates SimplifyNext on launch" "" "" "Choose how Morphe patch bundles are downloaded" "Choose how Reseam patch bundles are downloaded" "Configure Reseam CLI Provider Repository" "" "MicroG release channel" "Remove outdated apps from get patched apps list")
        [ $isAndroid == true ] && { updatesOptions+=("Auto update Aapt2 on launch" "Auto update Termux on launch"); updatesDescriptions+=("" ""); }
        selected_up_opt=0
        while true; do
          menu updatesOptions bButtons updatesDescriptions "" "$selected_up_opt" && selected_up_opt=$selected_option_idx || break
          updatesOption="${updatesOptions[selected_up_opt]}"
          case "$updatesOption" in
            "Check for script updates") checkInternet && updates ;;
            "View Changelogs") glow $simplifyNext/CHANGELOG.md; echo; read -p "Press Enter to continue..." ;;
            "Check for dependencies updates") checkInternet && dependencies ;;
            "Auto updates script on launch")
              confirmPrompt "Auto updates simplifyNext on launch" tfButtons "$AutoUpdatesScript" && AutoUpdatesScript=true || AutoUpdatesScript=false
              config "AutoUpdatesScript" "$AutoUpdatesScript"
              ;;
            "Auto updates dependencies on launch")
              confirmPrompt "Auto updates dependencies on launch" tfButtons "$AutoUpdatesDependencies" && AutoUpdatesDependencies=true || AutoUpdatesDependencies=false
              config "AutoUpdatesDependencies" "$AutoUpdatesDependencies"
              ;;
            "Auto update APKEditor on launch")
              confirmPrompt "AutoUpdateAPKEditor" tfButtons "$AutoUpdateAPKEditor" && AutoUpdateAPKEditor=true || AutoUpdateAPKEditor=false
              config "AutoUpdateAPKEditor" "$AutoUpdateAPKEditor"
              ;;
            "Morphe Patch Bundle Fetching Method")
              pButtons=("<PATCH_BUNDLE>" "<GH_API>")
              confirmPrompt "Pick how Morphe patch bundles are retrieved" pButtons && MppBundleFetchMethod="PATCH_BUNDLE" || MppBundleFetchMethod="GH_API"
              config "MppBundleFetchMethod" "$MppBundleFetchMethod"
              ;;
            "Reseam Patch Bundle Fetching Method")
              pButtons=("<PATCH_BUNDLE>" "<GH_API>")
              confirmPrompt "Pick how Reseam patch bundles are retrieved" pButtons && ReseamBundleFetchMethod="PATCH_BUNDLE" || ReseamBundleFetchMethod="GH_API"
              config "ReseamBundleFetchMethod" "$ReseamBundleFetchMethod"
              ;;
            "Reseam CLI Provider")
              cliProviders=("arghya339/reseam")
              [ $isDevArchSuptByReseamCli == true ] && cliProviders+=("Reseam/reseam")
              case "$ReseamCliProvider" in
                "arghya339/reseam") selected_cli_idx=0 ;;
                "Reseam/reseam") selected_cli_idx=1 ;;
                *) selected_cli_idx=2 ;;
              esac
              [ $selected_cli_idx -eq 2 ] && cliProviders+=($ReseamCliProvider)
              cliProviders+=(Custom)
              if menu cliProviders bButtons "" "" $selected_cli_idx; then
                selected_cli_idx=$selected_option_idx
                ReseamCliProvider="${cliProviders[selected_cli_idx]}"
                if [ "$ReseamCliProvider" == "Custom" ]; then
                  read -r -p "Reseam CLI Provider Repo: " -i "$isReseamCliProvider" -e ReseamCliProvider
                  [ -z "$ReseamCliProvider" ] && ReseamCliProvider="$isReseamCliProvider"
                fi
                config "ReseamCliProvider" "$ReseamCliProvider"
              fi
              ;;
            "CLI release channel")
              case "$CliRelChl" in
                Auto) selected_cli_rel_chl_idx=0 ;;
                Latest) selected_cli_rel_chl_idx=1 ;;
                Pre-release) selected_cli_rel_chl_idx=2 ;;
              esac
              channels=(Auto Latest Pre-release)
              chnlDesc=("Let the script decide based on source prerelease settings" "The most recent, non-prerelease version of a CLI" "The CLI version is not yet ready for production")
              if menu channels bButtons chnlDesc "" $selected_cli_rel_chl_idx; then
                selected_cli_rel_chl_idx=$selected_option_idx
                CliRelChl="${channels[selected_cli_rel_chl_idx]}"
                config "CliRelChl" "$CliRelChl"
              fi
              ;;
            "GMS release channel")
              case "$GmsRelChl" in
                Auto) selected_gms_rel_chl_idx=0 ;;
                Latest) selected_gms_rel_chl_idx=1 ;;
                Pre-release) selected_gms_rel_chl_idx=2 ;;
              esac
              channels=(Auto Latest Pre-release)
              chnlDesc=("Let the script decide based on source prerelease settings" "The most recent, non-prerelease version of a MicroG" "The MicroG version is not yet ready for production")
              if menu channels bButtons chnlDesc "" $selected_gms_rel_chl_idx; then
                selected_gms_rel_chl_idx=$selected_option_idx
                GmsRelChl="${channels[selected_gms_rel_chl_idx]}"
                config "GmsRelChl" "$GmsRelChl"
              fi
              ;;
            "Hide Outdated in Get Patched Apps")
              confirmPrompt "Hide Outdated in Get Patched Apps" tfButtons $HideOutdatedGetPatched && HideOutdatedGetPatched=true || HideOutdatedGetPatched=false
              config "HideOutdatedGetPatched" "$HideOutdatedGetPatched"
              ;;
            "Auto update Aapt2 on launch")
              confirmPrompt "AutoUpdateAapt2" tfButtons "$AutoUpdateAapt2" && AutoUpdateAapt2=true || AutoUpdateAapt2=false
              config "AutoUpdateAapt2" "$AutoUpdateAapt2"
              ;;
            "Auto update Termux on launch")
              confirmPrompt "AutoUpdateTermux" tfButtons "$AutoUpdateTermux" && AutoUpdateTermux=true || AutoUpdateTermux=false
              config "AutoUpdateTermux" "$AutoUpdateTermux"
              ;;
          esac
        done
        ;;
      Delete)
        deleteOptions=("Delete Stock Apk" "Delete Patched Apk" "Delete All Patcher Logs" "Delete Mount Log" "Delete Patched App Runtime Logs" "Delete Sources" "Delete CLI" "Delete Patches" "Delete Integrations" "Delete MicroG" "Delete Keystore" "Auto Delete Patcher Log After Successful Patching" "Auto Delete Stock Apks After Successful Patching" "Auto Delete Patched Apk After Installation" "Uninstall SimplifyNext")
        selected_del_opt=0
        while true; do
          menu deleteOptions bButtons "" "" "$selected_del_opt" && selected_del_opt=$selected_option_idx || break
          deleteOption="${deleteOptions[selected_del_opt]}"
          case "$deleteOption" in
            "Delete Stock Apk")
              while true; do
                mapfile -t stockApks < <(find "$Download" -maxdepth 1 -type f -name "*_v*-*.apk" -exec basename {} \;)
                if [ ${#stockApks[@]} -gt 0 ]; then
                  menu stockApks bButtons || break
                  stockApk="${stockApks[selected_option_idx]}"
                  rm -f "$Download/$stockApk"
                else
                  break
                fi
              done
              ;;
            "Delete Patched Apk")
              while true; do
                mapfile -t patchedApks < <(find "$SimplUsr" -maxdepth 1 -type f -name "*-*_v*-*.apk" -exec basename {} \;)
                if [ ${#patchedApks[@]} -gt 0 ]; then
                  menu patchedApks bButtons || break
                  patchedApk="${patchedApks[selected_option_idx]}"
                  rm -f "$SimplUsr/$patchedApk"
                else
                  break
                fi
              done
              ;;
            "Delete All Patcher Logs") find "$SimplUsr" -maxdepth 1 -type f -name "*-*_v*-*.txt" -exec echo "Deleting: {}" \; -exec rm -f {} \; 2>/dev/null ;;
            "Delete Mount Log") rm -f "$SimplUsr/mountLog.txt" "$SimplUsr/MountLog.txt" ;;
            "Delete Patched App Runtime Logs") rm -f "$SimplUsr/PatchedAppRuntimeLogs.txt" ;;
            "Delete Sources")
              sources=($(jq -r '.[].source' $simplifyNext/sources.json))
              patches=($(jq -r '.[].patches' $simplifyNext/sources.json))
              if menu sources bButtons patches; then
                source="${sources[selected_option_idx]}"
                pButtons=("<Confirm>" "<Cancel>"); confirmPrompt "Are you sure you want to delete “${source}”?" "pButtons" "1" && { jq --arg source "$source" 'map(select(.source != $source))' $simplifyNext/sources.json > tmp.json && mv tmp.json $simplifyNext/sources.json; }
              fi
              ;;
            "Delete CLI")
              while true; do
                clis=($(jq -r '.[].cli' $simplifyNext/sources.json))
                clivs=($(jq -r '.[].cliv' $simplifyNext/sources.json))
                [ "$ReseamCliProvider" != "Reseam/reseam" ] && { clis+=("$ReseamCliProvider"); clivs+=("null"); }
                loc_clis=(); loc_clis_dir=()
                for ((i=0; i<${#clis[@]}; i++)); do
                  cli="${clis[i]}"; cliv="${clivs[i]}"
                  [ "$cliv" != "null" ] && { _cliv="-$cliv"; loc_cli="${cli}$_cliv"; } || loc_cli="$cli"
                  grep -q "$loc_cli" <<< "${loc_clis[@]}" && continue
                  cliDir="$simplifyNext/${cli/\//-}"
                  [ "$cliv" != "null" ] && cliDir+="$_cliv"
                  [ -d $cliDir ] && { loc_clis+=("$loc_cli"); loc_clis_dir+=("$cliDir"); }
                done
                if [ ${#loc_clis[@]} -gt 0 ]; then
                  unset selected_option_idx
                  menu loc_clis bButtons loc_clis_dir || break
                  loc_cli_dir="${loc_clis_dir[selected_option_idx]}"
                  rm -rf "$loc_cli_dir"; sleep 0.1
                else
                  break
                fi
              done
              ;;
            "Delete Patches")
              sources=($(jq -r '.[].source' $simplifyNext/sources.json))
              while true; do
                existsSources=()
                for source in "${sources[@]}"; do
                  if [ -d "$simplifyNext/$source" ]; then
                    [ -n "$(find "$simplifyNext/$source" -maxdepth 1 -type f \( -name 'patches-*.rvp' -o -name 'patches-*.jar' -o -name 'patches-*.mpp' -o -name '*patches-*.reseam' \) -print -quit)" ] && existsSources+=($source)
                  fi
                done
                if [ ${#existsSources[@]} -gt 0 ]; then
                  menu existsSources bButtons || break
                  existsSource="${existsSources[selected_option_idx]}"
                  find "$simplifyNext/$existsSource" -maxdepth 1 -type f \( -name 'patches-*.rvp' -o -name 'patches-*.jar' -o -name 'patches-*.mpp' -o -name '*patches-*.reseam' \) -delete
                  sleep 0.5
                else
                  break
                fi
              done
              ;;
            "Delete Integrations")
              sources=($(jq -r '.[].source' $simplifyNext/sources.json))
              while true; do
                existsSources=()
                for source in "${sources[@]}"; do
                  if [ -d "$simplifyNext/$source" ]; then
                    [ -n "$(find "$simplifyNext/$source" -maxdepth 1 -type f -name "revanced-integrations-*.apk" -print -quit)" ] && existsSources+=($source)
                  fi
                done
                if [ ${#existsSources[@]} -gt 0 ]; then
                  menu existsSources bButtons || break
                  existsSource="${existsSources[selected_option_idx]}"
                  find "$simplifyNext/$existsSource" -maxdepth 1 -type f -name "revanced-integrations-*.apk" -delete
                  sleep 0.5
                else
                  break
                fi
              done
              ;;
            "Delete MicroG")
              microgs=()
              [ -d "$SimplUsr/fromhgbwithluv-GmsCore" ] && microgs+=("fromhgbwithluv/GmsCore")
              [ -d "$SimplUsr/inotia00-VancedMicroG" ] && microgs+=("inotia00/VancedMicroG")
              [ -d "$SimplUsr/ReVanced-GmsCore" ] && microgs+=("ReVanced/GmsCore")
              [ -d "$SimplUsr/Reseam-gmscore" ] && microgs+=("Reseam/gmscore")
              [ -d "$SimplUsr/MorpheApp-morphe-microg" ] && microgs+=("MorpheApp/morphe-microg")
              if [ ${#microgs[@]} -gt 0 ]; then
                if menu microgs bButtons; then
                  microg="${microgs[selected_option_idx]}"
                  rm -rf "$SimplUsr/$(sed 's|/|-|g' <<< "$microg")"
                  sleep 0.5
                fi
              fi
              ;;
            "Delete Keystore")
              if [ -f "$simplifyNext/ks.keystore" ] && [ -f "$simplifyNext/ks.json" ]; then
                storepass=$(jq -r '.storepass' "$simplifyNext/ks.json")
              elif [ -f "$simplifyNext/ks.keystore" ] && [ -f "$simplifyNext/ks.p12" ] && [ ! -f "$simplifyNext/ks.json" ]; then
                storepass="SimplifyNext"
              fi
              if [ -n "$storepass" ]; then
                dlBCP
                $keytool -list -v -keystore "$simplifyNext/ks.keystore" -storetype BKS -providerclass org.bouncycastle.jce.provider.BouncyCastleProvider -providerpath "$simplifyNext/bcprov-jdk18on-$latest.jar" -storepass "$storepass"
                pButtons=("<Confirm>" "<Cancel>")
                confirmPrompt "Are you sure you want to delete this keystore?" pButtons 1 && rm -f "$simplifyNext/ks.keystore" "$simplifyNext/ks.p12" "$simplifyNext/ks.json"
              fi
              ;;
            "Auto Delete Patcher Log After Successful Patching")
              confirmPrompt "Auto delete patcher log after successful patching" tfButtons "$rmPtchrLog" && rmPtchrLog=true || rmPtchrLog=false
              config "rmPtchrLog" "$rmPtchrLog"
              ;;
            "Auto Delete Stock Apks After Successful Patching")
              confirmPrompt "Auto delete stock apks after successful patching" tfButtons "$rmStockApk" && rmStockApk=true || rmStockApk=false
              config "rmStockApk" "$rmStockApk"
              ;;
            "Auto Delete Patched Apk After Installation")
              confirmPrompt "Auto delete patched apk after installation" tfButtons "$rmPatchedApk" && rmPatchedApk=true || rmPatchedApk=false
              config "rmPatchedApk" "$rmPatchedApk"
              ;;
            "Uninstall SimplifyNext")
              confirmPrompt "Are you sure you want to uninstall SimplifyNext?" "ynButtons" "1" && response=Yes || response=No
              case "$response" in
                Yes)
                  echo -ne "${Red}Type 'yes' in capital to continue: ${Reset}" && read -r userInput
                  case "$userInput" in
                    YES)
                      [ -d "$simplifyNext" ] && rm -rf "$simplifyNext"
                      [ -d "$SimplUsr" ] && rm -rf "$SimplUsr"
                      [ -f "$HOME/.simplifyx.sh" ] && rm -f "$HOME/.simplifyx.sh"
                      if [ $isAndroid == true ]; then
                        [ -f "$PREFIX/bin/simplifyx" ] && rm -f "$PREFIX/bin/simplifyx"
                        [ -f "$HOME/.shortcuts/simplifyx" ] && rm -f ~/.shortcuts/simplifyx
                        [ -f "$HOME/.termux/widget/dynamic_shortcuts/simplifyx" ] && rm -f ~/.termux/widget/dynamic_shortcuts/simplifyx
                      else
                        [ -f "/usr/local/bin/simplifyx" ] && rm -f "/usr/local/bin/simplifyx"
                      fi
                      if [ $isMacOS == true ]; then
                        [ -d "/Applications/simplifyx.app/" ] && rm -rf "/Applications/simplifyx.app/"
                      elif [ $isAndroid == false ]; then
                        [ -f "$HOME/.local/share/applications/simplifyx.desktop" ] && rm -f "$HOME/.local/share/applications/simplifyx.desktop"
                      fi
                      confirmPrompt "Do you want to remove this script-related dependency?" "ynButtons" "1" && response=Yes || response=No
                      case "$response" in
                        Yes)
                          pkgUninstall "aria2"
                          ([ $isAndroid == true ] || [ $isMacOS == true ] || [ $isFedora == true ] || [ $isAlpine == true ]) && pkgUninstall "jq"
                          [ $isFedora == true ] && { echo -e "$running Uninstalling html2text package.."; sudo rm -f /usr/local/bin/html2text; } || pkgUninstall "html2text"
                          pkgUninstall "pv"
                          ([ $isAndroid == true ] || [ $isAlpine == true ]) && pkgUninstall "pup"
                          [ $isMacOS == true ] && { rm -f /usr/local/bin/pup; pkgUninstall "go"; }
                          ([ $isBazzite == true ] || [ $isFedora == true ] || [ $isDebian == true ] || [ $isArchLinux == true ] || [ $isOpenSUSE == true ]) && sudo rm -f "/usr/local/bin/pup"
                          [ $isAndroid == true ] && { pkgUninstall "openjdk-$jdk"; pkgUninstall "bsdtar"; } || pkgUninstall "$jdk"
                          [ $isFedora == true ] && { echo -e "$running Uninstalling jdk-21 package.."; sudo dnf remove jdk-21 -y &>/dev/null; }
                          [ $isBazzite == true ] && pkgUninstall "libarchive"
                          [ $isAlpine == true ] && { pkgUninstall "libarchive-tools"; pkgUninstall "gcompat"; pkgUninstall "util-linux"; }
                          [ $isBazzite == false ] && pkgUninstall "glow"
                          ([ $isMacOS == true ] || [ $isBazzite == true ]) && { formulaeUninstall "android-platform-tools"; formulaeUninstall "android-commandlinetools"; }
                          #/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/uninstall.sh)"
                          ([ $isFedora == true ] || [ $isArchLinux == true ] || [ $isOpenSUSE == true ] || [ $isAlpine == true ]) && pkgUninstall "android-tools"
                          ([ $isDebian == true ] || [ $isAlpine == true ]) && pkgUninstall "curl"
                          [ $isDebian == true ] && { aptRemove "adb"; aptRemove "aapt"; }
                          [ $isArchLinux == true ] && yay -R android-sdk-build-tools --noconfirm
                          ([ $isFedora == true ] || [ $isOpenSUSE == true ] || [ $isAlpine == true ]) && rm -rf "$HOME/Android/Sdk/cmdline-tools/latest"
                          if [ $isMacOS == true ]; then rmLimaVm; elif [ $isAndroid == true ]; then rmProotDistro; fi
                        ;;
                      esac
                      printf '\033[2J\033[3J\033[H'
                      echo -e "$good ${Yellow}simplifyNext has been uninstalled successfully :(${Reset}"
                      echo -e "💔 ${Yellow}We're sorry to see you go. Feel free to reinstall anytime!${Reset}"
                      openUrl "https://github.com/arghya339/Simplify/tree/next"
                      [ $isAlpine == true ] && apkDel "xdg-utils" &>/dev/null
                      exit 0
                    ;;
                  esac
                  ;;
              esac
              ;;
          esac
        done
        ;;
      Import)
        importOptions=("Import Keystore" "Import Patch Selections" "Import sources.json" "Import Script Settings" "Restore Script")
        importDescriptions=("Import Android Keystore" "Import Patch Selections from Patch Manager" "" "" "")
        selected_import_opt=0
        while true; do
          menu importOptions bButtons importDescriptions "" "$selected_import_opt" && selected_import_opt=$selected_option_idx || break
          importOption="${importOptions[selected_import_opt]}"
          case "$importOption" in
            "Import Patch Selections")
              sources=($(jq -r '.[].source' $simplifyNext/sources.json))
              patches=($(jq -r '.[].patches' $simplifyNext/sources.json))
              existsSources=(); existsPatches=()
              for i in "${!sources[@]}"; do
                [ -d "$simplifyNext/${sources[i]}" ] && { existsSources+=("${sources[i]}"); existsPatches+=("${patches[i]}"); }
              done
              if menu existsSources bButtons existsPatches; then
                source="${existsSources[selected_option_idx]}"
                fileSelector "json"
                if [ $? -eq 0 ]; then
                  importedSelectionsJson="$filePath" && unset filePath
                  importSelections
                fi
              fi
              ;;
            "Import Keystore")
              pButtons=("<SimplifyNext>" "<External>")
              if confirmPrompt "Where was this keystore generated from?" pButtons; then
                pButtons=("<Automatically>" "<Manually>");
                if confirmPrompt "How did SimplifyNext create keystore?" pButtons; then
                  fileSelector "keystore" && cp $filePath $simplifyNext/ks.${filePath##*.} && unset filePath
                else
                  fileSelector "json" && cp $filePath $simplifyNext/ks.json && fileSelector "keystore" && cp $filePath $simplifyNext/ks.${filePath##*.} && unset filePath
                fi
              else
                fileSelector "keystore"
                if [ $? -eq 0 ]; then
                  keystorePath="$filePath" && unset filePath
                  read -r -p "alias: " alias
                  read -r -p "keypass: " keypass
                  read -r -p "storepass: " storepass
                  if [ -n "$alias" ] && [ -n "$keypass" ] && [ -n "$storepass" ]; then
                    if [ "${keystorePath##*.}" == "keystore" ]; then
                      dlBCP
                      $keytool -list -v -keystore "$keystorePath" -storetype BKS -providerclass org.bouncycastle.jce.provider.BouncyCastleProvider -providerpath "$simplifyNext/bcprov-jdk18on-$latest.jar" -storepass "$storepass"
                      exitCode=$?
                      ([ $exitCode -eq 0 ] && [ -f "$simplifyNext/ks.keystore" ]) && rm -f "$simplifyNext/ks.keystore"
                    elif [ "${keystorePath##*.}" == "p12" ]; then
                      $keytool -list -v -keystore "$keystorePath" -storetype PKCS12 -storepass "$storepass"
                      exitCode=$?
                      ([ $exitCode -eq 0 ] && [ -f "$simplifyNext/ks.p12" ]) && rm -f "$simplifyNext/ks.p12"
                    fi
                    if [ $exitCode -eq 0 ]; then
                      ksJson=$(jq -n --arg a "$alias" --arg k "$keypass" --arg s "$storepass" '{"alias":$a,"keypass":$k,"storepass":$s}')
                      jq <<< "$ksJson" > $simplifyNext/ks.json
                      cp "$keystorePath" "$simplifyNext/ks.${keystorePath##*.}"
                    fi
                  fi
                fi
              fi
              ;;
            "Import sources.json") fileSelector "json" && cp "$filePath" "$simplifyNext/sources.json" ;;
            "Import Script Settings") fileSelector "json" && cp "$filePath" "$simplifyNext/simplifyNext.json" ;;
            "Restore Script") fileSelector "zip" && pv "$filePath" | bsdtar -xf - -C "$simplifyNext" ;;
          esac
        done
        ;;
      Export)
        exportOptions=("Export Keystore" "Export Patch Selections" "Export sources.json" "Export Script Settings" "Backup Script")
        exportDescriptions=("Export Android Keystore" "Export Patch Selections for Patch Manager" "" "" "")
        selected_export_opt=0
        while true; do
          menu exportOptions bButtons exportDescriptions "" "$selected_export_opt" && selected_export_opt=$selected_option_idx || break
          exportOption="${exportOptions[selected_export_opt]}"
          case "$exportOption" in
            "Export Patch Selections")
              sources=($(jq -r '.[].source' $simplifyNext/sources.json))
              patches=($(jq -r '.[].patches' $simplifyNext/sources.json))
              existsSources=(); existsPatches=()
              for i in "${!sources[@]}"; do
                [ -d "$simplifyNext/${sources[i]}" ] && { existsSources+=("${sources[i]}"); existsPatches+=("${patches[i]}"); }
              done
              if menu existsSources bButtons existsPatches; then
                source="${existsSources[selected_option_idx]}"
                exportSelections
              fi
              ;;
            "Export Keystore")
              [ -f "$simplifyNext/ks.keystore" ] && cp "$simplifyNext/ks.keystore" "$Download/ks.keystore"
              [ -f "$simplifyNext/ks.p12" ] && cp "$simplifyNext/ks.p12" "$Download/ks.p12"
              [ -f "$simplifyNext/ks.json" ] && cp "$simplifyNext/ks.json" "$Download/ks.json"
              ;;
            "Export sources.json") cp "$simplifyNext/sources.json" "$Download/sources.json" ;;
            "Export Script Settings") cp "$simplifyNext/simplifyNext.json" "$Download/simplifyNext.json" ;;
            "Backup Script") bsdtar --format=zip -c -f - -C "$simplifyNext" . | pv -t -b -r > "$Download/SimplifyNextBack.zip" ;;
          esac
        done
        ;;
      Reset)
        resetOptions=("Regenerate Keystore" "Reset Patch Selections" "Reset Patch Options" "Reset PatchSelections & PatchOptions" "Reset sources.json" "Reset Script Settings")
        selected_rst_opt=0
        while true; do
          menu resetOptions bButtons "" "" "$selected_rst_opt" && selected_rst_opt=$selected_option_idx || break
          resetOption="${resetOptions[selected_rst_opt]}"
          case "$resetOption" in
            "Reset sources.json")
              pButtons=("<Confirm>" "<Cancel>"); confirmPrompt "Are you sure you want to reset sources.json as default?" "pButtons" "1" && response=Confirm || response=Cancel
              [ "$response" == "Confirm" ] && { checkInternet && curl -sL -o "$simplifyNext/sources.json" "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/next/sources.json"; } ;;
            "Reset Patch Selections")
              sources=($(jq -r '.[].source' $simplifyNext/sources.json))
              patches=($(jq -r '.[].patches' $simplifyNext/sources.json))
              if menu sources bButtons patches; then
                source="${sources[selected_option_idx]}"
                cli=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .cli' $simplifyNext/sources.json)
                cliv=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .cliv' $simplifyNext/sources.json)
                cliDir="$simplifyNext/${cli/\//-}"
                [ "$cliv" != "null" ] && cliDir+="-$cliv"
                sourceDir="$simplifyNext/$source"
                findAssets
                pButtons=("<Confirm>" "<Cancel>"); confirmPrompt "Are you sure you want to reset only patch selection of “${source}”?" "pButtons" "1" && response=Confirm || response=Cancel
                [ "$response" == "Confirm" ] && resetPatchSelection
              fi
              ;;
            "Reset Patch Options")
              sources=($(jq -r '.[].source' $simplifyNext/sources.json))
              patches=($(jq -r '.[].patches' $simplifyNext/sources.json))
              if menu sources bButtons patches; then
                source="${sources[selected_option_idx]}"
                cli=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .cli' $simplifyNext/sources.json)
                cliv=$(jq -r --arg source "$source" '.[] | select(.source == $source) | .cliv' $simplifyNext/sources.json)
                cliDir="$simplifyNext/${cli/\//-}"
                [ "$cliv" != "null" ] && cliDir+="-$cliv"
                sourceDir="$simplifyNext/$source"
                findAssets
                pButtons=("<Confirm>" "<Cancel>"); confirmPrompt "Are you sure you want to reset only patch options of “${source}”?" "pButtons" "1" && response=Confirm || response=Cancel
                [ "$response" == "Confirm" ] && resetPatchOptions
              fi
              ;;
            "Reset PatchSelections & PatchOptions")
              sources=($(jq -r '.[].source' $simplifyNext/sources.json))
              patches=($(jq -r '.[].patches' $simplifyNext/sources.json))
              if menu sources bButtons patches; then
                source="${sources[selected_option_idx]}"
                pButtons=("<Confirm>" "<Cancel>"); confirmPrompt "Are you sure you want to reset both patch selection & patch options of “${source}”?" "pButtons" "1" && response=Confirm || response=Cancel
                [ "$response" == "Confirm" ] && rm -f "$source"/patches-*.json
                sleep 0.5
              fi
              ;;
            "Regenerate Keystore") genKeystore ;;
            "Reset Script Settings") rm -f "$simplifyNext/simplifyNext.json" && exit 0 ;;
          esac
        done
        ;;
      Advanced)
        advancedOptions=(DNS "Manage Access Token" "Installation Options" "Show & allow using Universal Patches" "Enable SimplifyNext Optional Features" "Search engine" RipLib RipDpi RipLocale ContinueOnError "Change Java Version" "Java Memory Limits")
        advancedDescriptions=("Configure web address resolver" "Increases gh api rate limit" "Install APKs on-device with advanced options" "Do not hide universal patches or prevent usage of them" "Enable / Disable SimplifyNext Optional Features" "Manage search engines for app version search" "Remove unused native libraries from patched apps" "Remove unused native dpi from stock split apks" "Remove unused native locale from stock split apks" "Continue patching even if a patch fails" "" "")
        selected_advanced_opt=0
        while true; do
          reloadConfig
          menu advancedOptions bButtons advancedDescriptions "" "$selected_advanced_opt" && selected_advanced_opt=$selected_option_idx || break
          advancedOption="${advancedOptions[selected_advanced_opt]}"
          case "$advancedOption" in
            DNS)
              dnsProviders=(System Cloudflare Google OpenDNS AdGuard NextDNS CleanBrowsing Quad9 ControlD)
              dnsDesc=("Internet Service Provider's DNS" "Cloudflare Public DNS" "Google Public DNS" "OpenDNS Standard" "AdGuard DNS Default" "NextDNS Standard" "CleanBrowsing Security Filter" "Quad9 Default" "ControlD Unfiltered")
              [ $selected_dns_idx -eq 9 ] && { dnsProviders+=($DNS); dnsDesc+=($DoH); }
              dnsProviders+=(Custom)
              dnsDesc+=("User Defined")
              if menu dnsProviders bButtons dnsDesc "" "$selected_dns_idx"; then
                selected_dns="${dnsProviders[selected_option_idx]}"
                if [ "$selected_dns" == "Custom" ]; then
                  read -r -p "Primary IPv4 addresses: " -i "8.8.8.8" -e stAdd
                  read -r -p "Secondary IPv4 addresses: " -i "8.8.4.4" -e ndAdd
                  read -r -p "DoH Endpoints: " -i "https://dns.google/dns-query" -e doh
                  host="${doh#*://}"; host="${host%%/*}"; prefix="${host%%[.-]*}"; rest="${host#*.}"; second="${rest%%.*}"
                  if [[ "$host" =~ (^|\.)(dns|doh)\.([^.]+) ]]; then provider="${BASH_REMATCH[3]}"; elif [[ "$rest" == *.* && "$second" =~ (dns|doh) ]]; then provider="$second"; elif [[ ! "$prefix" =~ (dns|doh) ]]; then provider="$prefix"; else provider="$second"; fi
                  [[ "$provider" =~ ^(.+)-(dns|doh)$ ]] && provider="${BASH_REMATCH[1]}"
                  read -r -p "Provider: " -i "$provider" -e dnsProvider
                  [ -z "$dnsProvider" ] && dnsProvider="$provider"
                  if [ -n "$stAdd" ] && [ -n "$ndAdd" ] && [ -n "$doh" ]; then
                    IP="${stAdd},${ndAdd}"
                    config "IP" "$IP"; config "DoH" "$doh"
                    config "DNS" "$dnsProvider"
                  fi
                else
                  config "DNS" "$selected_dns"
                  config "IP" ""; config "DoH" ""
                fi
                loadDns
              fi
              ;;
            "Manage Access Token")
              devPlatfs=(GitHub GitLab Codeberg Gitea)
              menu devPlatfs bButtons "" "" "${selected_dev_platf_idx:-0}" && { checkInternet && selected_dev_platf_idx="$selected_option_idx"; ghAuth "${devPlatfs[selected_dev_platf_idx]}"; }
              ;;
            RipLib)
              confirmPrompt "RipLib" "tfButtons" "$RipLib" && RipLib=true || RipLib=false
              config "RipLib" "$RipLib"
              ripLibGen
              ;;
            RipDpi)
              confirmPrompt "RipDpi" "tfButtons" "$RipDpi" && RipDpi=true || RipDpi=false
              config "RipDpi" "$RipDpi"
              ripDpiGen
              ;;
            RipLocale)
              confirmPrompt "RipLocale" "tfButtons" "$RipLocale" && RipLocale=true || RipLocale=false
              config "RipLocale" "$RipLocale"
              ripLocaleGen
              ;;
            ContinueOnError)
              confirmPrompt "ContinueOnError" "tfButtons" "$ContinueOnError" && ContinueOnError=true || ContinueOnError=false
              config "ContinueOnError" "$ContinueOnError"
              ;;
            "Show & allow using Universal Patches")
              confirmPrompt "Show Universal Patches" "tfButtons" "$AllowUniversalPatches" && AllowUniversalPatches=true || AllowUniversalPatches=false
              config "AllowUniversalPatches" "$AllowUniversalPatches"
              ;;
            "Enable SimplifyNext Optional Features")
              confirmPrompt "Enable SimplifyNext Optional Features" "tfButtons" "$EnableOptionalFeatures" && EnableOptionalFeatures=true || EnableOptionalFeatures=false
              if [ $EnableOptionalFeatures == true ]; then
                if [ $isAndroid == true ]; then
                  checkInternet && { config "EnableOptionalFeatures" "$EnableOptionalFeatures"; installTermuxAPI; }
                elif [ $isMacOS == false ]; then
                  if checkInternet; then
                    config "EnableOptionalFeatures" "$EnableOptionalFeatures"
                    pkgInstall "mpv"
                    wl-copy -v &>/dev/null || aptInstall "wl-clipboard"  # Not Pre-installed on Debian, OpenSUSE, Alpine
                  fi
                else
                  config "EnableOptionalFeatures" "$EnableOptionalFeatures"
                fi
              fi
              ;;
            "Search engine")
              searchEngines=(DuckDuckGo Brave Google Bing Yahoo Ecosia Yandex Startpage Kagi Qwant Naver Baidu)
              domainNames=("duckduckgo.com" "search.brave.com" "google.com" "bing.com" "search.yahoo.com" "ecosia.org" "yandex.com" "startpage.com" "kagi.com" "qwant.com" "search.naver.com" "baidu.com")
              [ $selected_se_idx -eq 12 ] && { searchEngines+=($SearchEngine); domainNames+=($SearchURL); }
              searchEngines+=(Custom); domainNames+=("User Defined")
              if menu searchEngines bButtons domainNames "" "$selected_se_idx"; then
                selected_se="${searchEngines[selected_option_idx]}"
                if [ "$selected_se" == "Custom" ]; then
                  read -r -p "Search URL: " -i "https://www.google.com/search?q=" -e searchURL
                  read -r -p "Search Engine: " -i "Google" -e searchEngine
                  if [ -n $SearchURL ] && [ -n $searchEngine ]; then
                    config "SearchURL" "$searchURL"; config "SearchEngine" "$searchEngine"
                  fi
                else
                  config "SearchEngine" "$selected_se"; config "SearchURL" ""
                fi
                loadSearchEngine
              fi
              ;;
            "Java Memory Limits")
              PrintFlagsFinal=$($java -XX:+PrintFlagsFinal -version 2>&1)
              MaxHeapSize=$(grep "MaxHeapSize" <<< "$PrintFlagsFinal" | awk '{print $4 / 1024 / 1024}' | uniq)
              MinHeapSize=$(grep "MinHeapSize" <<< "$PrintFlagsFinal" | awk '{print $4 / 1024 / 1024}' | uniq)
              AvgHeapSize=$(( (MaxHeapSize + MinHeapSize) / 2 ))
              memOpts=(Automatic Recommended Maximum Average Manually)
              memDesc=("Let the JVM decide based on system resources" "512M" "${MaxHeapSize}M" "${AvgHeapSize}M" "User Defined")
              case "$JvmHeapSize" in
                "") selected_mem_lim=0 ;;
                "512") selected_mem_lim=1 ;;
                "$MaxHeapSize") selected_mem_lim=2 ;;
                "$AvgHeapSize") selected_mem_lim=3 ;;
                *) selected_mem_lim=4 ;;
              esac
              if menu memOpts bButtons memDesc "" "$selected_mem_lim"; then
                memOpt="${memOpts[selected_option_idx]}"
                case "$memOpt" in
                  Automatic)
                    [ -n "$JvmHeapSize" ] && jq 'del(.JvmHeapSize)' "$simplifyNextJson" > temp.json && mv temp.json "$simplifyNextJson"
                    JvmHeapSize=
                    ;;
                  Recommended)
                    JvmHeapSize="512"
                    config "JvmHeapSize" "$JvmHeapSize"
                    ;;
                  Maximum)
                    JvmHeapSize="$MaxHeapSize"
                    config "JvmHeapSize" "$JvmHeapSize"
                    ;;
                  Average)
                    JvmHeapSize="$AvgHeapSize"
                    config "JvmHeapSize" "$JvmHeapSize"
                    ;;
                  Manually)
                    read -r -p "JvmHeapSize(MB): " -i "512" -e ManHeapSize
                    if [ -n "$ManHeapSize" ]; then
                      if [ $ManHeapSize -gt $MaxHeapSize ]; then
                        echo -e "$notice You allocated more RAM to the JVM than the system provides!! Once the JVM uses more than available RAM, the kernel's OOM killer terminates the patching process."
                        pButtons=("<${ManHeapSize}M>" "<${MaxHeapSize}M>")
                        confirmPrompt "Please select a JVM heap size" pButtons 1 || ManHeapSize="$MaxHeapSize"
                      fi
                      JvmHeapSize="$ManHeapSize"; config "JvmHeapSize" "$JvmHeapSize"
                    fi
                    ;;
                esac
              fi
              ;;
            "Change Java Version")
              if checkInternet; then
                attempt=0
                while true; do
                  if [ $isAndroid == true ]; then
                    jdks=($(pkg search openjdk 2>&1 | grep -E "^openjdk-[0-9]+/" | awk -F'[-/ ]' '{print $2}'))
                  elif [ $isMacOS == true ]; then
                    jdks=($(port -q search openjdk | awk '{print $1}' | grep -E '^openjdk[0-9]+$'))
                  elif [ $isBazzite == true ]; then
                    jdks=($(brew search openjdk | grep -E "^openjdk"))
                  elif [ $isFedora == true ]; then
                    jdks=($(dnf search openjdk 2>&1 | grep -E "^ java-[0-9]+-openjdk\." | awk -F'.' '{print $1}'))
                  elif [ $isDebian == true ]; then
                    jdks=($(apt search openjdk 2>&1 | grep -E "^openjdk-[0-9]+-jdk/" | awk -F'/' '{print $1}'))
                  elif [ $isArchLinux == true ]; then
                    jdks=($(pacman -Ss openjdk | grep -E "jdk[0-9]+-openjdk" | awk -F'[/ ]' '{print $2}'))
                  elif [ $isOpenSUSE == true ]; then
                    jdks=($(zypper search openjdk | grep -oE "java-[0-9]+-openjdk" | sort -u))
                  elif [ $isAlpine == true ]; then
                    jdks=($(apk search openjdk 2>&1 | grep -oE "^openjdk[0-9]+-jdk" | awk -F'/' '{print $1}'))
                  fi
                  [ $attempt -eq 5 ] && { echo -e "$notice Not found any java version in search result, after 5 attempts!"; break; }
                  [ ${#jdks[@]} -ne 0 ] && break
                  ((attempt++))
                  sleep 0.5
                done
                for ((i=0; i<${#jdks[@]}; i++)); do [ "${jdks[i]}" == "$jdk" ] && selected_jdk=$i; done
                [ -z "$selected_jdk" ] && selected_jdk=0
                if menu jdks bButtons "" "" "$selected_jdk"; then
                  jdk="${jdks[selected_option_idx]}"
                  if [ $isAndroid == true ]; then
                    echo "selected: openjdk-$jdk"
                    pkgInstall "openjdk-$jdk"
                  elif [ $isMacOS == true ]; then
                    echo "selected: $jdk"
                    portInstall "$jdk"
                  else
                    echo "selected: $jdk"
                    pkgInstall "$jdk"
                  fi
                  config "jdk" "$jdk"
                fi
              fi
              ;;
            "Installation Options")
              selected_install_opt=0
              while true; do
                genPMCmd
                installationOptions=("Install Package for *user" "Allow Downgrade with keeps App data (reboot required)" "Grant All Runtime/ Requested Permissions" "Installed as test-only app" "Disable Play Protect Package Verification" "Disable Verify Adb Installs" Installer "Reinstall (Replace/ Upgrade) Existing Installed Package" "Enable Version Roolback")
                [ $Android -ge 14 ] && installationOptions+=("Bypass Low Target SDK Bolck")
                menu installationOptions bButtons "" "" "$selected_install_opt" && selected_install_opt=$selected_option_idx || break
                installationOption="${installationOptions[selected_install_opt]}"
                case "$installationOption" in
                  "Install Package for *user")
                    users=("<default-user>" "<all-users>"); confirmPrompt "InstallPackageFor" "users" "$InstallPackageFor" && InstallPackageFor=0 || InstallPackageFor=1
                    config "InstallPackageFor" "$InstallPackageFor"
                    ;;
                  "Allow Downgrade with keeps App data (reboot required)")
                    confirmPrompt "KeepsData" tfButtons "$KeepsData" && KeepsData=true || KeepsData=false
                    config "KeepsData" "$KeepsData"
                    ;;
                  "Grant All Runtime/ Requested Permissions")
                    confirmPrompt "GrantAllRuntimePermissions" tfButtons "$GrantAllRuntimePermissions" && GrantAllRuntimePermissions=true || GrantAllRuntimePermissions=false
                    config "GrantAllRuntimePermissions" "$GrantAllRuntimePermissions"
                    ;;
                  "Installed as test-only app")
                    confirmPrompt "InstalledAsTestOnly" tfButtons "$InstalledAsTestOnly" && InstalledAsTestOnly=true || InstalledAsTestOnly=false
                    config "InstalledAsTestOnly" "$InstalledAsTestOnly"
                    ;;
                  "Bypass Low Target SDK Bolck")
                    confirmPrompt "BypassLowTargetSdkBolck" tfButtons "$BypassLowTargetSdkBolck" && BypassLowTargetSdkBolck=true || BypassLowTargetSdkBolck=false
                    config "BypassLowTargetSdkBolck" "$BypassLowTargetSdkBolck"
                    ;;
                  "Disable Play Protect Package Verification")
                    confirmPrompt "DisablePlayProtect" tfButtons "$DisablePlayProtect" && DisablePlayProtect=true || DisablePlayProtect=false
                    config "DisablePlayProtect" "$DisablePlayProtect"
                    ;;
                  "Disable Verify Adb Installs")
                    confirmPrompt "DisableVerifyAdbInstalls" tfButtons "$DisableVerifyAdbInstalls" && DisableVerifyAdbInstalls=true || DisableVerifyAdbInstalls=false
                    config "DisableVerifyAdbInstalls" "$DisableVerifyAdbInstalls"
                    ;;
                  Installer)
                    case "$Installer" in
                      "com.android.vending") selected_option=0 ;;
                      "com.android.packageinstaller") selected_option=1 ;;
                      "com.android.shell") selected_option=2 ;;
                      "adb") selected_option=3 ;;
                    esac
                    installerPackages=("com.android.vending" "com.android.packageinstaller" "com.android.shell" "adb")
                    installerNames=(PlayStore PackageInstaller Shell ADB)
                    if menu installerPackages bButtons installerNames "" "$selected_option_idx"; then
                      installer="${installerPackages[selected_option_idx]}"
                      config "Installer" "$installer"
                    fi
                    ;;
                  "Reinstall (Replace/ Upgrade) Existing Installed Package")
                    confirmPrompt "Reinstall" tfButtons "$Reinstall" && Reinstall=true || Reinstall=false
                    config "Reinstall" "$Reinstall"
                    ;;
                  "Enable Version Roolback")
                    confirmPrompt "EnableRoolback" tfButtons "$EnableRoolback" && EnableRoolback=true || EnableRoolback=false
                    config "EnableRoolback" "$EnableRoolback"
                    ;;
                esac
              done
              ;;
          esac
        done
        ;;
      About)
        [ $isAndroid == false ] && aboutOptions=("About Host") || aboutOptions=()
        ([ $isAndroid == true ] || [ -n "$serial" ]) && aboutOptions+=("About Device")
        aboutOptions+=(GitHub Donate YouTube)
        selected_about_opt=0
        while true; do
          menu aboutOptions bButtons "" "" "$selected_about_opt" && selected_about_opt=$selected_option_idx || break
          aboutOption="${aboutOptions[selected_about_opt]}"
          case "$aboutOption" in
            "About Host")
              printf '\033[?25l' && printArt
              echo "Made with ❤️  in India"
              #echo "Script Version   : $localVersion"  # YYYYMMDDHHMM
              echo "Script Version   : ${localVersion:0:4} ${localVersion:4:2} ${localVersion:6:2} ${localVersion:8:2} ${localVersion:10:2}"  # YYYY MM DD HH MM
              echo "Bash Version     : $(bash --version | head -1 | awk '{print $4}')"
              echo "Java Version     : $($java --version | head -1 | awk '{print $2}')"
              hostInfo
              echo; read -p "Press Enter to continue..."; printf '\033[?25h'
              ;;
            "About Device")
              printf '\033[?25l' && printArt
              [ $isAndroid == true ] && echo "Made with ❤️ in India" || echo "Made with ❤️  in India"
              #echo "Script Version : $localVersion"  # YYYYMMDDHHMM
              echo "Script Version : ${localVersion:0:4} ${localVersion:4:2} ${localVersion:6:2} ${localVersion:8:2} ${localVersion:10:2}"  # YYYY MM DD HH MM
              [ $isAndroid == true ] && echo "TERMUX_VERSION : $TERMUX_VERSION"
              echo "Bash Version   : $(bash --version | head -1 | awk '{print $4}')"
              echo "Java Version   : $($java --version | head -1 | awk '{print $2}')"
              deviceInfo
              [ -n "$serial" ] && echo "Serial         : $serial"
              echo; read -p "Press Enter to continue..."; printf '\033[?25h'
              ;;
            GitHub) openUrl "https://github.com/arghya339/Simplify/tree/next" ;;
            Donate) openUrl "https://www.paypal.com/paypalme/arghyadeep339" ;;
            YouTube) openUrl "https://www.youtube.com/@mrpalash360?sub_confirmation=1" ;;
          esac
        done
        ;;
      Share) simplifyNextURL="https://github.com/arghya339/Simplify/tree/next"; am start -a android.intent.action.SEND -t text/plain --es android.intent.extra.TEXT "$simplifyNextURL" > /dev/null ;;
    esac
  done
}
