#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

editOptions() {
  if [ $AllowUniversalPatches == true ]; then
    mapfile -t patchesNamesContainOptions < <(jq -r --arg pkg "$package" '.[] | select((.compatibility.kind == "universal") or ((.compatiblePackages == null) and ((.compatibility.packages // []) | length == 0)) or (((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end))) or ((.compatibility.packages // []) | any(.package? == $pkg))) | select((.options // []) | length > 0) | .name' $sourceDir/patches-$patchesVersion.json)
    mapfile -t patchesDescContainOptions < <(jq -r --arg pkg "$package" '.[] | select((.compatibility.kind == "universal") or ((.compatiblePackages == null) and ((.compatibility.packages // []) | length == 0)) or (((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end))) or ((.compatibility.packages // []) | any(.package? == $pkg))) | select((.options // []) | length > 0) | .description' $sourceDir/patches-$patchesVersion.json)
  else
    mapfile -t patchesNamesContainOptions < <(jq -r --arg pkg "$package" '.[] | select(((.options // []) | length > 0) and (.compatibility.kind != "universal") and (((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end)) or ((.compatibility.packages // []) | any(.package? == $pkg)))) | .name' $sourceDir/patches-$patchesVersion.json)
    mapfile -t patchesDescContainOptions < <(jq -r --arg pkg "$package" '.[] | select(((.options // []) | length > 0) and (.compatibility.kind != "universal") and (((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end)) or ((.compatibility.packages // []) | any(.package? == $pkg)))) | .description' $sourceDir/patches-$patchesVersion.json)
  fi
  selected_pn=0
  while true; do
    if [ ${#patchesNamesContainOptions[@]} -gt 0 ]; then
      if menu patchesNamesContainOptions edbButtons patchesDescContainOptions "" $selected_pn; then
        [ $selected_button_idx -eq 1 ] && return 0
        selected_pn=$selected_option_idx
        patchesContainOptions="${patchesNamesContainOptions[selected_pn]}"
        if [ $AllowUniversalPatches == true ]; then
          mapfile -t patchesOptionsTitles < <(jq -r --arg pkg "$package" --arg pn "$patchesContainOptions" '.[] | select(.name == $pn) | select((.compatibility.kind == "universal") or ((.compatiblePackages == null) and (.compatibility == null)) or ((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end)) or ((.compatibility.packages // []) | any(.package? == $pkg))) | .options[] | (if .name then .name else .title end)' $sourceDir/patches-$patchesVersion.json)
          mapfile -t patchesOptionsDesc < <(jq -r --arg pkg "$package" --arg pn "$patchesContainOptions" '.[] | select(.name == $pn) | select((.compatibility.kind == "universal") or ((.compatiblePackages == null) and (.compatibility == null)) or ((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end)) or ((.compatibility.packages // []) | any(.package? == $pkg))) | .options[].description' $sourceDir/patches-$patchesVersion.json)
          mapfile -t patchesOptionsKeys < <(jq -r --arg pkg "$package" --arg pn "$patchesContainOptions" '.[] | select(.name == $pn) | select((.compatibility.kind == "universal") or ((.compatiblePackages == null) and (.compatibility == null)) or ((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end)) or ((.compatibility.packages // []) | any(.package? == $pkg))) | .options[] | (if .key then .key else .name end)' $sourceDir/patches-$patchesVersion.json)
        else
          mapfile -t patchesOptionsTitles < <(jq -r --arg pkg "$package" --arg pn "$patchesContainOptions" '.[] | select(.name == $pn) | select((.compatibility.kind != "universal") and (((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end)) or ((.compatibility.packages // []) | any(.package? == $pkg)))) | .options[] | (if .name then .name else .title end)' $sourceDir/patches-$patchesVersion.json)
          mapfile -t patchesOptionsDesc < <(jq -r --arg pkg "$package" --arg pn "$patchesContainOptions" '.[] | select(.name == $pn) | select((.compatibility.kind != "universal") and (((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end)) or ((.compatibility.packages // []) | any(.package? == $pkg)))) | .options[].description' $sourceDir/patches-$patchesVersion.json)
          mapfile -t patchesOptionsKeys < <(jq -r --arg pkg "$package" --arg pn "$patchesContainOptions" '.[] | select(.name == $pn) | select((.compatibility.kind != "universal") and (((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end)) or ((.compatibility.packages // []) | any(.package? == $pkg)))) | .options[] | (if .key then .key else .name end)' $sourceDir/patches-$patchesVersion.json)
        fi
        selected_o=0
        while true; do
          if [ ${#patchesOptionsTitles[@]} -gt 0 ]; then
            if menu patchesOptionsTitles ebButtons patchesOptionsDesc "" $selected_o; then
              selected_o=$selected_option_idx
              patchesOptionsKey="${patchesOptionsKeys[selected_o]}"
              if [ $AllowUniversalPatches == true ]; then
                mapfile -t pairedOptions < <(jq -r --arg pkg "$package" --arg pn "$patchesContainOptions" --arg k "$patchesOptionsKey" '.[] | select(.name == $pn) | select((.compatibility.kind == "universal") or ((.compatiblePackages == null) and ((.compatibility.packages // []) | length == 0)) or ((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end)) or ((.compatibility.packages // []) | any(.package? == $pkg))) | (.options // [])[] | select((.name // "") == $k or (.key // "") == $k or (.title // "") == $k) | (.key // .name // .title // "") as $optKey | if (.values? | type) == "object" and (.values | length > 0) then (.values | to_entries[] | "\(.key)|\(.value)") elif (.valid_values? | type) == "array" and (.valid_values | length > 0) then (.valid_values[] | if type == "object" then "\(.label // .key // .value)|\(.value)" else "\($optKey)|\(tostring)" end) elif (.presets? | type) == "array" and (.presets | length > 0) then (.presets[] | "\(.label // .key // .name // $optKey)|\(if (.value? | type) == "object" then (.value.value // .value) else .value end)") elif (.presets? | type) == "object" and (.presets | length > 0) then (.presets | to_entries[] | "\(.key)|\(if (.value? | type) == "object" then (.value.value // .value) else .value end)") elif (.default_value? | type) == "object" and (.default_value.value? != null) then "\($optKey)|\(.default_value.value)" elif .default? != null then "\($optKey)|\(.default)" else empty end' $sourceDir/patches-$patchesVersion.json)
                optionsDefaultValue=$(jq -r --arg pkg "$package" --arg pn "$patchesContainOptions" --arg k "$patchesOptionsKey" '.[] | select(.name == $pn) | select((.compatibility.kind == "universal") or ((.compatiblePackages == null) and ((.compatibility.packages // []) | length == 0)) or (((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end))) or ((.compatibility.packages // []) | any(.package? == $pkg))) | .options[] | select((.name // "") == $k or (.key // "") == $k or (.title // "") == $k) | (.default // .default_value.value // .default_value // empty)' $sourceDir/patches-$patchesVersion.json)
              else
                mapfile -t pairedOptions < <(jq -r --arg pkg "$package" --arg pn "$patchesContainOptions" --arg k "$patchesOptionsKey" '.[] | select(.name == $pn) | select((.compatibility.kind == "universal") or ((.compatiblePackages == null) and ((.compatibility.packages // []) | length == 0)) or ((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end)) or ((.compatibility.packages // []) | any(.package? == $pkg))) | (.options // [])[] | select((.name // "") == $k or (.key // "") == $k or (.title // "") == $k) | (.key // .name // .title // "") as $optKey | if (.values? | type) == "object" and (.values | length > 0) then (.values | to_entries[] | "\(.key)|\(.value)") elif (.presets? | type) == "array" and (.presets | length > 0) then (.presets[] | "\(.label // .key // .name // $optKey)|\(if (.value? | type) == "object" then (.value.value // .value) else .value end)") elif (.default_value? | type) == "object" and (.default_value.value? != null) then "\($optKey)|\(.default_value.value)" elif .default? != null then "\($optKey)|\(.default)" else empty end' $sourceDir/patches-$patchesVersion.json)
                optionsDefaultValue=$(jq -r --arg pkg "$package" --arg pn "$patchesContainOptions" --arg k "$patchesOptionsKey" '.[] | select(.name == $pn) | select((.compatibility.kind != "universal") and (((.compatiblePackages // []) | any(if (.name? | type) == "string" then .name == $pkg else .versions | if type == "object" then .packageName == $pkg elif type == "array" then any(.[].packageName? == $pkg) else false end end)) or ((.compatibility.packages // []) | any(.package? == $pkg)))) | .options[] | select((.name // "") == $k or (.key // "") == $k or (.title // "") == $k) | (.default // .default_value.value // .default_value // empty)' $sourceDir/patches-$patchesVersion.json)
              fi
              optionsKeys=(); optionsKeyValues=()
              for pair in "${pairedOptions[@]}"; do
                optionsKeys+=("${pair%%|*}")
                optionsKeyValues+=("${pair##*|}")
              done
              # Add: VancedMicroG as gmsCoreVendorGroupId
              if [[ "$patchesOptionsKey" == "gmsCoreVendorGroupId" ]]; then
                if ! printf '%s\n' "${optionsKeyValues[@]}" | grep -q "^com.mgoogle$"; then
                  optionsKeys+=("VancedMicroG")
                  optionsKeyValues+=("com.mgoogle")
                fi
              fi
              # Add: GoogleFamily, Pink, VancedLight as launcherIcon & headerIcon
              # ReVanced: YouTube & YT Music Launcher Icon - "Custom icon"; YouTube Header Icon - "Custom header logo"; YT Music Header Icon - N/A
              # RVX/RVE: YouTube & YT Music Launcher Icon - "appIcon"; YouTube & YT Music Header Icon - "customHeader"
              # Morphe: YouTube & YT Music Launcher Icon - "customIcon"; YouTube & YT Music Header Icon - "custom"
              if [ "$patchesOptionsKey" == "Custom icon" ] || [ "$patchesOptionsKey" == "Custom header logo" ] || [ "$patchesOptionsKey" == "appIcon" ] || [ "$patchesOptionsKey" == "customHeader" ] || [ "$patchesOptionsKey" == "customIcon" ] || [ "$patchesOptionsKey" == "custom" ]; then
                IconNames=(GoogleFamily Pink); icon_names=(google_family pink)
                [ "$patches" == "inotia00/revanced-patches" ] && { IconNames+=(VancedLight); icon_names+=(vanced_light); }
                ([ "$patches" == "ReVanced/revanced-patches" ] || [ "$patches" == "MorpheApp/morphe-patches" ]) && { IconNames+=(VancedLight RevancifyBlue); icon_names+=(vanced_light revancify_blue); }
                [ "$package" == "com.google.android.youtube" ] && for=youtube || for=music
                if [ "$patches" == "ReVanced/revanced-patches" ]; then
                  base=revanced_branding
                  [ "$patchesOptionsKey" == "Custom icon" ] && type=launcher || type=header
                elif [ "$patches" == "MorpheApp/morphe-patches" ]; then
                  base=morphe_branding
                  [ "$patchesOptionsKey" == "customIcon" ] && type=launcher || type=header
                else
                  base=branding
                  [ "$patchesOptionsKey" == "appIcon" ] && type=launcher || type=header
                fi
                for i in "${!icon_names[@]}"; do
                  if ! printf '%s\n' "${optionsKeyValues[@]}" | grep -q "^$SimplUsr/.$base/$for/$type/${icon_names[i]}$"; then
                    optionsKeys+=("${IconNames[i]}")
                    optionsKeyValues+=("$SimplUsr/.$base/$for/$type/${icon_names[i]}")
                  fi
                done
              fi
              if [[ "$optionsDefaultValue" == "true" || "$optionsDefaultValue" == "false" ]]; then
                if ! printf '%s\n' "${optionsKeyValues[@]}" | grep -q "^true$"; then
                  optionsKeys+=("true")
                  optionsKeyValues+=("true")
                fi
                if ! printf '%s\n' "${optionsKeyValues[@]}" | grep -q "^false$"; then
                  optionsKeys+=("false")
                  optionsKeyValues+=("false")
                fi
              else
                if ! printf '%s\n' "${optionsKeyValues[@]}" | grep -q "^$optionsDefaultValue$"; then
                  optionsKeys+=("Custom")
                  optionsKeyValues+=("$optionsDefaultValue")
                fi
                optionsKeys+=("Custom value")
                optionsKeyValues+=("")
              fi
              keys=(); selected_k_idx=""
              for ((i=0; i<${#optionsKeys[@]}; i++)); do
                [ "${optionsKeyValues[i]}" == "$optionsDefaultValue" ] && { keys+=("${optionsKeys[i]} (Default)"); selected_k_idx=${selected_k:-$i}; } || keys+=("${optionsKeys[i]}")
              done
              if menu keys ebButtons optionsKeyValues "" $selected_k_idx; then
                selected_k_idx=$selected_option_idx
                key="${keys[selected_k_idx]}"
                optionsKeyValue="${optionsKeyValues[selected_k_idx]}"
                key="${key%% (Default)}"
                if [ "$key" == "Custom value" ]; then
                  read -r -p $'\e[1m'"$patchesOptionsKey: "$'\e[0m' -i "$optionsDefaultValue" -e customValue
                  [ -n "$customValue" ] && optionsKeyValue="$customValue" || optionsKeyValue="$optionsDefaultValue"
                fi
                [[ "$optionsKeyValue" != "true" && "$optionsKeyValue" != "false" ]] && optionsKeyValue=$(jq -n --arg v "$optionsKeyValue" '$v')
                if [ $AllowUniversalPatches == true ]; then
                  jq --arg pkg "$package" --arg pn "$patchesContainOptions" --arg opt "$patchesOptionsKey" --argjson v "$optionsKeyValue" 'map(if .name == $pn and ((.compatibility.kind == "universal") or ((.compatiblePackages == null) and ((.compatibility.packages // []) | length == 0)) or any((.compatiblePackages // [])[]; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end) or any((.compatibility.packages // [])[]; .package? == $pkg)) then .options |= map(if (.name // "") == $opt or (.key // "") == $opt or (.title // "") == $opt then if has("option_type") or has("default_value") then .default_value = ((.default_value // {}) + {type: (.default_value.type // .option_type), value: $v}) else .default = $v end else . end) else . end)' $sourceDir/patches-$patchesVersion.json > tmp.json && mv tmp.json $sourceDir/patches-$patchesVersion.json
                else
                  jq --arg pkg "$package" --arg pn "$patchesContainOptions" --arg opt "$patchesOptionsKey" --argjson v "$optionsKeyValue" 'map(if .name == $pn and ((.compatiblePackages != null) or (.compatibility.kind != "universal")) and (any((.compatiblePackages // [])[]; if .name? and (.name|type)=="string" then .name == $pkg else .versions | if type=="object" then .packageName == $pkg elif type=="array" then any(.[].packageName? == $pkg) else false end end) or any((.compatibility.packages // [])[]; .package? == $pkg)) then (if (.options? | type) == "array" then .options |= map(if (.name // "") == $opt or (.key // "") == $opt or (.title // "") == $opt then if (has("option_type") or has("default_value")) then del(.default) | .default_value = {type: ((.default_value? | if type == "object" then .type else null end) // .option_type), value: $v} else .default = $v end else . end) else . end) else . end)' $sourceDir/patches-$patchesVersion.json > tmp.json && mv tmp.json $sourceDir/patches-$patchesVersion.json
                fi
                echo -e "$patchesOptionsKey: $optionsKeyValue\n"; read -p "Press Enter to continue..."
              fi
            else
              break
            fi
          else
            break
          fi
        done
      else
        return 1
      fi
    else
      break
    fi
  done
  <<comment
  hasOptions=$(jq 'any(.[]; .options | length > 0)' $sourceDir/patches-$patchesVersion.json)
  if [ "$hasOptions" == "true" ]; then
    # options.json
    jq '[
      .[]
      | select(.options | length > 0)
      | {
          patchName: .name,
          options: [
            .options[]
            | {
                key: .key,
                value: .default
              }
          ]
        }
    ] | unique_by(.patchName)' $sourceDir/patches-$patchesVersion.json
  fi
comment
}
