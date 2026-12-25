#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

resetPatchSelection() {
  newPatchesJson="$sourceDir/patches.json"

  if [ "$cli" == "null" ]; then
    if [ $cli == "inotia00/revanced-cli" ]; then
      java -jar $cliPath patches $patchesPath -p $newPatchesJson
    elif [ "$cli" == "Reseam/reseam" ]; then
      $cliPath bundle list $patchesPath --json > $newPatchesJson
    fi
  fi
  oldPatchesJson=$(ls -t $sourceDir/patches-*.json 2>/dev/null | head -1)
  if [ -f "$oldPatchesJson" ]; then
    echo "Resetting patch selection.."
    jq --slurpfile new "$newPatchesJson" '
      def as_patches:
        if type == "array" then .
        elif (type == "object" and (.patches? | type == "array")) then .patches
        else error("Expected array or .patches array") end;

      def patch_key:
        (.id // .name) | select(. != null) | tostring;

      def pkg_names:
        if (.compatibility.packages? | type == "array" and length > 0) then
          [.compatibility.packages[]?.package | select(type == "string")]
        elif (.compatiblePackages? | type == "array" and length > 0) then
          [
            .compatiblePackages[]? |
            (.packageName // .name // .versions?.packageName // empty) |
            select(type == "string")
          ]
        else
          []
        end | if length > 0 then . else ["any"] end;

      def opt_key:
        (.key // .name // .id) | select(. != null) | tostring;

      def opt_val:
        if has("value") then .value
        elif (.default_value? | type == "object" and has("value")) then .default_value.value
        elif has("default") then .default
        else null end;

      def reset_options($srcOpts):
        if ((.options? | type == "array" and length > 0) and ($srcOpts | type == "array" and length > 0)) then
          (
            reduce $srcOpts[]? as $o ({};
              ($o | opt_key) as $k |
              if $k != "" then .[$k] = $o else . end
            )
          ) as $lookup |
          .options |= map(
            . as $opt |
            ($opt | opt_key) as $k |
            if ($k != "" and ($lookup | has($k))) then
              ($lookup[$k]) as $mOpt |
              (if ($mOpt | has("default")) then .default = $mOpt.default else . end)
              | (if ($mOpt | has("value")) then .value = $mOpt.value else . end)
              | (
                  if ((.default_value? | type == "object") and ($mOpt | opt_val) != null) then
                    .default_value.value = ($mOpt | opt_val)
                  else . end
                )
            else . end
          )
        else . end;

      ($new[0] | as_patches) as $master |

      (
        reduce $master[]? as $p ({};
          ($p | patch_key) as $pk |
          if $pk == "" then .
          else
            reduce ($p | pkg_names)[] as $pkg (.;
              .["\($pkg)|\($pk)"] = $p
            )
          end
        )
      ) as $masterLookup |

      def reset_patch:
        . as $existing |
        (patch_key) as $pk |
        if $pk == "" then .
        else
          (
            first(
              (pkg_names[] as $pkg | $masterLookup["\($pkg)|\($pk)"] // empty)
            ) // $masterLookup["any|\($pk)"] // null
          ) as $matched |
          if $matched == null then .
          else
            (if ($matched | has("excluded")) then .excluded = $matched.excluded else . end)
            | (if ($matched | has("use")) then .use = $matched.use else . end)
            | (if ($matched | has("default")) then .default = $matched.default else . end)
            | (if ($matched | has("enabled_by_default")) then .enabled_by_default = $matched.enabled_by_default else . end)
            | reset_options($matched.options // [])
          end
        end;

      if type == "array" then
        map(reset_patch)
      elif (type == "object" and (.patches? | type == "array")) then
        .patches |= map(reset_patch)
      else
        error("Expected array or .patches array")
      end
    ' "$oldPatchesJson" > temp.json && mv temp.json "$oldPatchesJson"
  fi
  rm -f "$newPatchesJson"
}

resetPatchOptions() {
  newPatchesJson="$sourceDir/patches.json"
  if [ "$cli" == "null" ]; then
    if [ $cli == "inotia00/revanced-cli" ]; then
      java -jar $cliPath patches $patchesPath -p $newPatchesJson
    elif [ "$cli" == "Reseam/reseam" ]; then
      $cliPath bundle list $patchesPath --json > $newPatchesJson
    fi
  fi
  oldPatchesJson=$(ls -t $sourceDir/patches-*.json 2>/dev/null | head -1)
  if [ -f "$oldPatchesJson" ]; then
    echo "Resetting patch options.."
    jq --slurpfile new "$newPatchesJson" '
      def as_patches:
        if type == "array" then .
        elif (type == "object" and (.patches? | type == "array")) then .patches
        else error("Expected array or .patches array") end;

      def patch_key:
        (.id // .name) | select(. != null) | tostring;

      def pkg_names:
        if (.compatibility.packages? | type == "array" and length > 0) then
          [.compatibility.packages[]?.package | select(type == "string")]
        elif (.compatiblePackages? | type == "array" and length > 0) then
          [
            .compatiblePackages[]? |
            (.packageName // .name // .versions?.packageName // empty) |
            select(type == "string")
          ]
        else
          []
        end | if length > 0 then . else ["any"] end;

      def opt_key:
        (.key // .name // .id) | select(. != null) | tostring;

      def opt_val:
        if has("value") then .value
        elif (.default_value? | type == "object" and has("value")) then .default_value.value
        elif has("default") then .default
        else null end;

      ($new[0] | as_patches) as $master |

      (
        reduce $master[]? as $p ({};
          ($p | patch_key) as $pk |
          if $pk == "" then .
          else
            reduce ($p | pkg_names)[] as $pkg (.;
              .["\($pkg)|\($pk)"] = $p
            )
          end
        )
      ) as $masterLookup |

      def reset_patch:
        . as $existingPatch |
        (patch_key) as $pk |
        if $pk == "" then .
        else
          (
            first(
              (pkg_names[] as $pkg | $masterLookup["\($pkg)|\($pk)"] // empty)
            ) // $masterLookup["any|\($pk)"] // null
          ) as $matched |

          if ($matched != null and ((.options? // []) | length > 0) and (($matched.options? // []) | length > 0)) then
            (
              reduce ($matched.options[]? | select(opt_key != "")) as $o ({};
                .[$o | opt_key] = $o
              )
            ) as $masterOpts |

            .options |= map(
              . as $opt |
              (opt_key) as $ok |
              if ($ok != "" and ($masterOpts | has($ok))) then
                ($masterOpts[$ok]) as $mOpt |
                (if ($mOpt | has("default")) then .default = $mOpt.default else . end)
                | (if ($mOpt | has("value")) then .value = $mOpt.value else . end)
                | (
                    if ((.default_value? | type == "object") and ($mOpt | opt_val) != null) then
                      .default_value.value = ($mOpt | opt_val)
                    else . end
                  )
              else . end
            )
          else . end
        end;

      if type == "array" then
        map(reset_patch)
      elif (type == "object" and (.patches? | type == "array")) then
        .patches |= map(reset_patch)
      else
        error("Expected array or .patches array")
      end
    ' "$oldPatchesJson" > temp.json && mv temp.json "$oldPatchesJson"
  fi
  rm -f "$newPatchesJson"
}
