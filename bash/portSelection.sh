#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

portSelection() {
  oldPatchesJsons=($(ls -t $sourceDir/patches-*.json 2>/dev/null))
  if [ ${#oldPatchesJsons[@]} -gt 1 ]; then
    for ((i=1; i<${#oldPatchesJsons[@]}; i++)); do
      rm -f "${oldPatchesJsons[i]}"
    done
  fi
  oldPatchesJson="${oldPatchesJsons[0]}"
  newPatchesJson="$patchesJson"
  resultPatchesJson="$sourceDir/patches-$patchesVersion.json"
  if [ -f "$oldPatchesJson" ]; then
    echo -e "$running Porting Patch & Options selection.."
    jq --slurpfile old "$oldPatchesJson" '
      def patch_key: (.id // .name);

      def pkg_names:
        if (.compatibility.packages? | type == "array" and length > 0) then
          [.compatibility.packages[]?.package | select(type == "string")]
        elif (.compatiblePackages? | type == "array" and length > 0) then
          [
            .compatiblePackages[]? |
            if (.name | type) == "string" then .name
            elif (.versions?.packageName | type) == "string" then .versions.packageName
            else empty end
          ]
        else
          []
        end | if length > 0 then . else ["any"] end;

      def opt_key: (.key // .name // .id) | select(. != null) | tostring;

      def opt_val:
        if has("value") then .value
        elif (.default_value? | type == "object" and has("value")) then .default_value.value
        elif has("default") then .default
        else null end;

      (
        reduce (($old[0] | if type == "array" then . else (.patches // []) end)[]? | select(patch_key != null)) as $p ({};
          . as $acc |
          reduce ($p | pkg_names)[] as $pkg ($acc;
            .["\($pkg)|\( $p | patch_key )"] = $p
          )
        )
      ) as $oldLookup |

      (if type == "array" then . else (.patches // []) end)
      | map(
          select(patch_key != null) as $newPatch |
          . as $cur |
          (
            first(
              ($cur | pkg_names)[] as $pkg |
              $oldLookup["\($pkg)|\( $cur | patch_key )"]
            ) // $oldLookup["any|\( $cur | patch_key )"]
          ) as $matched |

          if $matched != null then
            (if ($matched | has("excluded")) then .excluded = $matched.excluded else . end)
            | (if ($matched | has("use")) then .use = $matched.use else . end)
            | (if ($matched | has("default")) then .default = $matched.default else . end)
            | (if ($matched | has("enabled_by_default")) then .enabled_by_default = $matched.enabled_by_default else . end)
            | (
                if ((.options? | type == "array" and length > 0) and ($matched.options? | type == "array" and length > 0)) then
                  (
                    reduce $matched.options[]? as $o ({};
                      ($o | opt_key) as $k |
                      if $k != "" then .[$k] = $o else . end
                    )
                  ) as $oldOpts |
                  .options |= map(
                    . as $opt |
                    ($opt | opt_key) as $k |
                    if ($k != "" and ($oldOpts | has($k))) then
                      ($oldOpts[$k]) as $srcOpt |
                      (if ($srcOpt | has("default")) then .default = $srcOpt.default else . end)
                      | (if ($srcOpt | has("value")) then .value = $srcOpt.value else . end)
                      | (
                          if ((.default_value? | type == "object") and ($srcOpt | opt_val) != null) then
                            .default_value.value = ($srcOpt | opt_val)
                          else . end
                        )
                    else . end
                  )
                else . end
              )
          else . end
        )
    ' "$newPatchesJson" > "$resultPatchesJson" && { sleep 0.1 && rm -f "$oldPatchesJson" "$newPatchesJson"; }
  else
    jq . "$newPatchesJson" > "$resultPatchesJson" && rm -f "$newPatchesJson"
  fi
}
