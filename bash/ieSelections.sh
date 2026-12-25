#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

importSelections() {
  [ "$cli" == "Reseam/reseam" ] && { echo -e "$notice Reseam Manager doesn't support exporting patch selections !!"; return 1; }
  sourceDir="$simplifyNext/$source"
  patchesVersion=$(ls $sourceDir/patches-*.json | xargs -n 1 basename | sed -E 's/^patches-|.json$//g')
  patchesJson="$sourceDir/patches-$patchesVersion.json"
  if [ "$cliv" == "3.1.4" ] || [ "$cli" == "inotia00/revanced-cli-arsclib" ]; then
    jq --argjson import "$(jq -c . "$importedSelectionsJson")" '
      map(. as $patch |
        if .compatiblePackages then
          .compatiblePackages |= map(. as $pkg |
            if $import[$pkg.name] then
              ($import[$pkg.name] | index($patch.name)) as $index |
              if $index != null then
                $pkg | .excluded = false
              else
                $pkg | .excluded = true
              end
            else
              $pkg | .excluded = true
            end
          )
        else
          .
        end
      )
    ' "$patchesJson" > tmp.json && mv tmp.json "$patchesJson"
  elif [ "$cli" == "MorpheApp/morphe-desktop" ]; then
    mapfile -t bundleNames < <(jq -r '.bundles[].bundleName' <<< $importedSelectionsJson)
    exportDates=($(jq -r '.bundles[].exportDate' <<< $importedSelectionsJson))
    menu bundleNames bButtons exportDates "" ${selected_bundle_idx:-0} || return 1
    selected_bundle_idx=$selected_option_idx
    bundleName="${bundleNames[selected_bundle_idx]}"
    bundleJson=$(jq -c --arg bn "$bundleName" '(.bundles[]? | select(.bundleName == $bn) // .bundles[0] // {}) | {selections: (.selections // {}), options: (.options // {})}' "$morpheSelectionsJson")
    jq --argjson cfg "$bundleJson" 'def decode_opt: if type == "string" then (try fromjson catch .) else . end; map(. as $patch | ($patch.name // "") as $pname | ([($patch.compatiblePackages[]?.versions.packageName // .packageName // empty)] | unique) as $pkgs | (if ($pkgs | length) > 0 then .default = any($pkgs[]; (($cfg.selections[.] // []) | index($pname) != null)) else . end) | (if .options then .options |= map(. as $opt | ([$pkgs[] as $pkg | ($cfg.options[$pkg][$pname][$opt.key] // empty)] | .[0]? // null) as $raw | if $raw != null then .default = ($raw | decode_opt) else . end) else . end))' "$patchesJson" > tmp.json && mv tmp.json "$patchesJson"
  else  # cli_v4.6.2, rv-cli, rvx-cli
    jq --argjson import "$(jq -c . "$importedSelectionsJson")" '
      map(. as $patch |
        if .compatiblePackages then
          any(.compatiblePackages[];
            $import[.name] and ($import[.name] | index($patch.name) != null)
          ) as $shouldEnable |
          if $shouldEnable then
            .use = true
          else
            .use = false
          end
        else
          .
        end
      )
    ' "$patchesJson" > tmp.json && mv tmp.json "$patchesJson"
  fi
}

exportSelections() {
  [ "$cli" == "Reseam/reseam" ] && { echo -e "$notice Reseam Manager doesn't support importing patch selections !!"; return 1; }
  sourceDir="$simplifyNext/$source"
  patchesVersion=$(ls $sourceDir/patches-*.json | xargs -n 1 basename | sed -E 's/^patches-|.json$//g')
  patchesJson="$sourceDir/patches-$patchesVersion.json"
  exportSelectionsJson="$Download/$source-Selections.json"
  if [ "$cli" == "MorpheApp/morphe-desktop" ]; then
    jq --arg bn "$source" --arg ts "$(date -u +"%Y-%m-%dT%H:%M:%S.000000")" '[.[] | select(.default == true) | . as $p | ([($p.compatiblePackages[]?.versions.packageName) // empty] | unique)[] | { pkg: ., patch: $p }] as $items | { exportDate: $ts, bundles: [ { bundleUid: 0, bundleName: $bn, bundleSource: "api", exportDate: $ts, selections: (reduce $items[] as $it ({}; .[$it.pkg] += [$it.patch.name]) | map_values(unique | sort)), options: (reduce $items[] as $it ({}; ([ $it.patch.options[]? | select(.default != null) | { key: .key, val: (.default | tojson) } ]) as $opts | if ($opts | length) > 0 then .[$it.pkg][$it.patch.name] = (reduce $opts[] as $o ((.[$it.pkg][$it.patch.name] // {}); .[$o.key] = $o.val)) else . end)) } ], sets: [] }' "$patchesJson" > "$exportSelectionsJson"
  else
    packages=($(jq -r '[.[].compatiblePackages[]?.name] | unique[]' "$patchesJson"))
    selectionJson="{}"
    for package in "${packages[@]}"; do
      if [ "$cliv" == "3.1.4" ] || [ "$cli" == "inotia00/revanced-cli-arsclib" ]; then
        mapfile -t enabledPatchNames < <(jq -r --arg pkg "$package" '.[] | select(any(.compatiblePackages[]?; .name == $pkg)) | select(.excluded == false) | .name' $patchesJson)
      else  # cli_v4.6.2, rv-cli, rvx-cli
        mapfile -t enabledPatchNames < <(jq -r --arg pkg "$package" '.[] | select(any(.compatiblePackages[]?; .name == $pkg)) | select(.use == true) | .name' $patchesJson)
      fi
      if [ ${#enabledPatchNames[@]} -gt 0 ]; then
        patchArrayJson=$(printf '%s\n' "${enabledPatchNames[@]}" | jq -R . | jq -s .)
        selectionJson=$(jq --arg pkg "$package" --argjson patches "$patchArrayJson" '. + {($pkg): $patches}' <<< "$selectionJson")
      fi
    done
    jq <<< "$selectionJson" > "$exportSelectionsJson"
  fi
}
