#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

dlgh() {
  repositorySlug=$1
  preReleases=$2
  regex="${3}$"
  dir=$4

  if [ "$preReleases" == "false" ]; then
    ghApiUrl="https://api.github.com/repos/${repositorySlug}/releases/latest"
  else
    ghApiUrl="https://api.github.com/repos/${repositorySlug}/releases"
    tagName=$(curl -sL ${ghAuthH} $ghApiUrl | jq -r 'sort_by(.published_at) | reverse | .[0].tag_name')
    ghApiUrl+="/tags/$tagName"
  fi
  responseJson=$(curl -sL ${ghAuthH} $ghApiUrl)
  body=$(jq -r '.body' <<< "$responseJson")
  tagNameWOv=$(jq -r '.tag_name | sub("^v"; ""; "i")' <<< "$responseJson")
  assetsName=$(jq -r --arg regex "$regex" '.assets[] | select(.name | test($regex)) | .name' <<< "$responseJson" | head -1)
  dlUrl=$(jq -r --arg regex "$regex" '.assets[] | select(.name | test($regex)) | .browser_download_url' <<< "$responseJson" | head -1)
  dlSizeM=$(jq -r --arg regex "$regex" '.assets[] | select(.name | test($regex)) | .size' <<< "$responseJson" | head -1 | awk '{ printf "%.0f\n", $1 / 1024 / 1024 }')
  [ $dlSizeM -lt 25 ] && dlUtil="curl" || dlUtil="aria2"
  repoName=$(basename "$repositorySlug" 2>/dev/null)
  ext=${assetsName##*.}
  [ "$assetsName" == "$ext" ] && ext="" || ext="$ext"
  [[ "$ext" =~ ^[a-zA-Z0-9]+$ ]] && ext=".$ext" || ext=""
  hasGenFilenamePattern=false
  if grep -qi "${tagNameWOv//./\\.}" <<< "$assetsName"; then
    assetsNamePattern=$(sed "s/$tagNameWOv/*/g" <<< "$assetsName")
  elif ! (grep -qi "$repoName" <<< "$assetsName" && grep -qi "${tagNameWOv//./\\.}" <<< "$assetsName"); then
    hasGenFilenamePattern=true
    genFileName="${repoName,,}-$tagNameWOv${ext}"
    assetsNamePattern=$(sed "s/$tagNameWOv/*/g" <<< "$genFileName")
  fi
  [ $hasGenFilenamePattern == true ] && { assetsPath="$dir/$genFileName"; remoteFileName="$genFileName"; } || { assetsPath="$dir/$assetsName"; remoteFileName="$assetsName"; }
  localFilePath=$(find "$dir" -type f -iname "$assetsNamePattern" -print -quit)
  localFileName=$(basename $localFilePath 2>/dev/null)
  if [ "$remoteFileName" != "$localFileName" ]; then
    [ -n "$localFileName" ] && echo -e "$notice diffs: $remoteFileName ~ $localFileName"
    [ -f "$localFilePath" ] && rm -f "$localFilePath"
    dl "$dlUtil" "$dlUrl" "$assetsPath"
    [ "$repositorySlug" == "$patches" ] && { patchesUpdated=true; patchesVersion="$tagNameWOv"; cat <<< "$body" > $sourceDir/CHANGELOG.md; }
  fi
}

dlglab() {
  repositorySlug=$1
  regex="${2}$"
  dir=$3
  encRepoSlug=${repositorySlug//\//%2F}
  responseJson=$(curl -sL ${glabAuthH} https://gitlab.com/api/v4/projects/${encRepoSlug}/releases)
  tagNameWOv=$(jq -r '.[0].tag_name | sub("^v"; ""; "i")' <<< "$responseJson")
  desc=$(jq -r '.[0].description' <<< "$responseJson")
  assetsName=$(jq -r --arg rgx "$regex" '.[0].assets.links[] | select(.name | test($rgx)) | .name' <<< "$responseJson")
  assetsUrl=$(jq -r --arg ass "$assetsName" '.[0].assets.links[] | select(.name == $ass) | .direct_asset_url' <<< "$responseJson")
  dlSizeM=$(curl -sIL $assetsUrl | grep -i Content-Length | tail -1 | awk '{ printf "%.f\n", $2 / 1024 / 1024 }')
  [ $dlSizeM -lt 25 ] && dlUtil="curl" || dlUtil="aria2"
  assetsNamePattern=$(sed "s/$tagNameWOv/*/g" <<< "$assetsName")
  assetsPath="$dir/$assetsName"
  localFilePath=$(find "$dir" -type f -iname "$assetsNamePattern" -print -quit)
  localFileName=$(basename $localFilePath 2>/dev/null)
  if [ "$assetsName" != "$localFileName" ]; then
    [ -n "$localFileName" ] && echo -e "$notice diffs: $assetsName ~ $localFileName"
    [ -f "$localFilePath" ] && rm -f "$localFilePath"
    dl "$dlUtil" "$assetsUrl" "$assetsPath"
    patchesUpdated=true; patchesVersion="$tagNameWOv"; cat <<< "$desc" > $sourceDir/CHANGELOG.md
  fi
}

dlcb() {
  repositorySlug=$1
  preReleases=$2
  regex="${3}$"
  dir=$4

  if [ "$preReleases" == "false" ]; then
    responseJson=$(curl -sL ${gtAuthH} https://codeberg.org/api/v1/repos/${repositorySlug}/releases/latest)
  else
    responseJson=$(curl -sL ${gtAuthH} https://codeberg.org/api/v1/repos/${repositorySlug}/releases | jq -r '.[0]')
  fi
  tagNameWOv=$(jq -r '.tag_name | sub("^v"; ""; "i")' <<< "$responseJson")
  body=$(jq -r '.body' <<< "$responseJson")
  assetsName=$(jq -r --arg rgx "$regex" '.assets[] | select(.name | test($rgx)) | .name' <<< "$responseJson")
  dlUrl=$(jq -r --arg ass "$assetsName" '.assets[] | select(.name == $ass) | .browser_download_url' <<< "$responseJson")
  dlSizeM=$(jq -r --arg ass "$assetsName" '.assets[] | select(.name == $ass) | .size' <<< "$responseJson" | awk '{ printf "%.0f\n", $1 / 1024 / 1024 }')
  [ $dlSizeM -lt 25 ] && dlUtil="curl" || dlUtil="aria2"
  assetsNamePattern=$(sed "s/$tagNameWOv/*/g" <<< "$assetsName")
  assetsPath="$dir/$assetsName"
  localFilePath=$(find "$dir" -type f -iname "$assetsNamePattern" -print -quit)
  localFileName=$(basename $localFilePath 2>/dev/null)
  if [ "$assetsName" != "$localFileName" ]; then
    [ -n "$localFileName" ] && echo -e "$notice diffs: $assetsName ~ $localFileName"
    [ -f "$localFilePath" ] && rm -f "$localFilePath"
    dl "$dlUtil" "$dlUrl" "$assetsPath"
    patchesUpdated=true; patchesVersion="$tagNameWOv"; cat <<< "$body" > $sourceDir/CHANGELOG.md
  fi
}

dlgt() {
  repositorySlug=$1
  preReleases=$2
  regex="${3}$"
  dir=$4

  # https://docs.gitea.com/api/operations/repo-list-releases/
  responseJson=$(curl -sL ${gtAuthH} "https://gitea.com/api/v1/repos/${repositorySlug}/releases?pre-release=${preReleases}&limit=1")
  tagNameWOv=$(jq -r '.[].tag_name | sub("^v"; ""; "i")' <<< "$responseJson")
  body=$(jq -r '.[].body' <<< "$responseJson")
  assetsName=$(jq -r --arg rgx "$regex" '.[].assets[] | select(.name | test($rgx)) | .name' <<< "$responseJson")
  dlUrl=$(jq -r --arg ass "$assetsName" '.[].assets[] | select(.name == $ass) | .browser_download_url' <<< "$responseJson")
  dlSizeM=$(jq -r --arg ass "$assetsName" '.[].assets[] | select(.name == $ass) | .size' <<< "$responseJson" | awk '{ printf "%.0f\n", $1 / 1024 / 1024 }')
  [ $dlSizeM -lt 25 ] && dlUtil="curl" || dlUtil="aria2"
  assetsNamePattern=$(sed "s/$tagNameWOv/*/g" <<< "$assetsName")
  assetsPath="$dir/$assetsName"
  localFilePath=$(find "$dir" -type f -iname "$assetsNamePattern" -print -quit)
  localFileName=$(basename $localFilePath 2>/dev/null)
  if [ "$assetsName" != "$localFileName" ]; then
    [ -n "$localFileName" ] && echo -e "$notice diffs: $assetsName ~ $localFileName"
    [ -f "$localFilePath" ] && rm -f "$localFilePath"
    dl "$dlUtil" "$dlUrl" "$assetsPath"
    patchesUpdated=true; patchesVersion="$tagNameWOv"; cat <<< "$body" > $sourceDir/CHANGELOG.md
  fi
}
