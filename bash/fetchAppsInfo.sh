#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

fetchAppsInfo() {
  echo -e "$running Fetching apps info from APKMirror.."
  compatiblePackagesJson=$(jq '[.[] | if .compatiblePackages != null then .compatiblePackages | if type == "array" then .[] else empty end | if (.name | type) == "string" then {package: .name, targets: [((if (.versions | type) == "array" then .versions else [] end)[] | select(. != null) | {version: ., versionCodes: null})]} else {package: .versions.packageName, targets: [(.versions.targets[]? | select(.version != null) | {version: .version, versionCodes: (.versionCodes // null)})]} end elif .compatibility.packages != null then .compatibility.packages[] | . as $pkg | {package: .package, targets: [((if (.versions | type) == "array" then .versions else [] end)[] | select(. != null) | {version: ., versionCodes: ($pkg.version_codes // null)})]} else empty end] | map(select(.package != null)) | group_by(.package) | map({package: .[0].package, vtargets: ([.[].targets[]] | if length == 0 then null else (group_by(.version) | map({version: .[0].version, versionCodes: ([.[].versionCodes | select(. != null) | if type == "array" then .[] else . end] | unique | if length > 0 then . else null end)})) end)})' "$patchesJson")
  packages=($(jq -r ".[].package" <<< "$compatiblePackagesJson"))

  maxItems=100  # APKMirror rest api pnames parameters support max 100 items, if pnames contain more than 100 items rest response rest_too_many_items with 400 error code.
  declare -a exists_pname not_exists_pname itemsName appLink
  for ((i=0; i<${#packages[@]}; i+=maxItems)); do
    hundredItems=("${packages[@]:i:maxItems}")
    pnames=$(sed 's/ /", "/g; s/^/"/; s/$/"/' <<< "${hundredItems[@]}")
    RESPONSE_JSON=$(curl -sL --doh-url "$cloudflareDOH" $APKM_REST_API_URL -A "$USER_AGENT" -H 'Accept: application/json' -H 'Content-Type: application/json' -H "Authorization: Basic $AUTH_TOKEN" -d "{\"pnames\":[$pnames]}")
    if jq -e '.data? | has("status")' <<< "$RESPONSE_JSON" &>/dev/null; then
      RESPONSE_STATUS=$(jq -r '.data.status' <<< "$RESPONSE_JSON")
      [ $RESPONSE_STATUS -ne 200 ] && { jq <<< "$RESPONSE_JSON"; echo; read -p "Press Enter to continue..."; }
    fi
    exists_pname+=($(jq -r '.data[] | select(.exists == true) | .pname' <<< "$RESPONSE_JSON"))
    not_exists_pname+=($(jq -r '.data[] | select(.exists == false) | .pname' <<< "$RESPONSE_JSON"))
    mapfile -t -O "${#itemsName[@]}" itemsName < <(jq -r '.data[] | select(.exists == true) | .app.name' <<< "$RESPONSE_JSON")
    mapfile -t -O "${#appLink[@]}" appLink < <(jq -r '.data[] | select(.exists == true) | "https://apkmirror.com\(.app.link)"' <<< "$RESPONSE_JSON")
  done
  echo -e "$info totalApps: ${#packages[@]}\n$good found: ${#exists_pname[@]}\n$notice not-found: ${#not_exists_pname[@]}"

  declare -a appName versions
  for i in ${!exists_pname[@]}; do
    appName[i]="$(html2text <<< "${itemsName[i]}")"
    versions[i]="$(jq -c --arg pkg "${exists_pname[i]}" '[.[] | select(.package == $pkg) | .vtargets[]?]' <<< "$compatiblePackagesJson")"
    versionCodes[i]="$(jq -c --arg pkg "${exists_pname[i]}" '[.[] | select(.package == $pkg) | .vtargets[]?.versionCodes | select(. != null)] | if length == 0 then null else . end' <<< "$compatiblePackagesJson")"
  done
  for i in ${!not_exists_pname[@]}; do
    exists_pname+=("${not_exists_pname[i]}")
    appName+=("${not_exists_pname[i]}")
    versions+=("$(jq -c --arg pkg "${not_exists_pname[i]}" '[.[] | select(.package == $pkg) | .vtargets[]?.version | select(. != null)]' <<< "$compatiblePackagesJson")")
    versionCodes+=("$(jq -c --arg pkg "${not_exists_pname[i]}" '[.[] | select(.package == $pkg) | .vtargets[]?.versionCodes | select(. != null)] | if length == 0 then null else add end' <<< "$compatiblePackagesJson")")
    appLink+=("null")
  done

  appsJson="[]"
  for i in ${!exists_pname[@]}; do
    pname="${exists_pname[i]}"
    appName="${appName[i]}"
    versions="${versions[i]}"
    versionCodes="${versionCodes[i]}"
    appLink="${appLink[i]}"
    newApp=$(jq -n --arg pkg "$pname" --argjson ver "$versions" --argjson vcode "$versionCodes" --arg name "$appName" --arg link "$appLink" '{package: $pkg, vtargets: (if ($ver | type) == "array" and ($ver | length) > 0 then [range(0; $ver | length) as $idx | ($ver[$idx]) as $v | {version: (if ($v | type) == "object" then $v.version else $v end), versionCodes: (if ($v | type) == "object" then ($v.versionCodes // null) elif ($vcode | type) == "array" then ($vcode[$idx] // null) elif ($vcode | type) == "object" then $vcode else null end)}] else null end), name: $name, link: (if ($link == "" or $link == "null") then null else $link end)}')
    appsJson=$(jq ". += [$newApp]" <<< "$appsJson")
  done
  echo "$appsJson" > $sourceDir/apps.json
  unset pname version appName appLink
  portSelection
}
