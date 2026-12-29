#!/bin/bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

ghPAT() {
  devPlatf=${1:-GitHub}
  echo -e "${running} Creating Personal Access Token.."
  case "$devPlatf" in
    GitHub) patGenUrl="https://github.com/settings/tokens/new?scopes=public_repo,read:packages,read:user&description=simplifyNext" ;;
    GitLab) patGenUrl="https://gitlab.com/-/user_settings/personal_access_tokens/legacy/new?name=simplifyNext&scopes=read_user,read_repository" ;;
    Codeberg) patGenUrl="https://codeberg.org/user/settings/applications/tokens/new?name=simplifyNext&scope=read:package,read:repository,read:user" ;;
    Gitea) patGenUrl="https://gitea.com/user/settings/applications?name=simplifyNext&scope=read:package,read:repository,read:user" ;;
  esac
  openUrl "$patGenUrl" # Create a PAT with scope `public_repo`
  [ $devPlatf == "Gitea" ] && host="gitea.com" || host="codeberg.org"

  echo -n "PAT: "
  while IFS= read -rsn 1 char; do
    if [[ "$char" == $'\0' || "$char" == $'\n' || "$char" == $'\r' ]]; then
      if [[ -n "$input" && ! "$input" =~ ^[[:space:]] && ! "$input" =~ [[:space:]] ]]; then
        case "$devPlatf" in
          GitHub)
            curl -sL -H "Authorization: Bearer $input" https://api.github.com/user | jq -r '.login'
            exitCode=${PIPESTATUS[0]}
            ;;
          GitLab)
            curl -sL -H "Authorization: Bearer $input" https://gitlab.com/api/v4/user | jq -r '.username'
            exitCode=${PIPESTATUS[0]}
            ;;
          *)
            curl -sL -H "Authorization: Bearer $input" https://${host}/api/v1/user | jq -r '.login'
            exitCode=$?
            ;;
        esac
        if [ $exitCode -eq 0 ]; then
          echo -e "\n$good ${Green}Successfully added your $devPlatf PAT.${Reset}"
          echo -e "$notice ${Yellow}Your $devPlatf API rate limit has been increased!${Reset}"
          break
        else
          echo -ne "\r\033[K"
          echo -e "$notice ${Yellow}Invalid PAT!${Reset}"
          input=""
          echo -n "PAT: "
        fi
      else
        continue
      fi
    fi
    if [[ "$char" == $'\177' ]]; then
      if [ -n "$input" ]; then
        input="${input%?}"
        echo -ne "\b \b"
      fi
      continue
    fi
    if [[ "$char" == $'\E' ]]; then
      read -rsn1 -t 0.1 seq1
      if [[ "$seq1" == '[' ]]; then
        read -rsn2 -t 0.1 seq2
        case "$seq2" in
          '3~')  # Delete
            if [ -n "$input" ]; then
              input="${input%?}"
              echo -ne "\b \b"
            fi
            ;;
        esac
      fi
      continue
    fi
    if [[ "$char" =~ [[:print:]] ]]; then
      input+="$char"
      echo -n "$secureSymbol"
    fi
  done
  case "$devPlatf" in
    GitHub) uname=$(curl -sL -H "Authorization: Bearer $input" https://api.github.com/user | jq -r '.login') ;;
    GitLab) uname=$(curl -sL -H "Authorization: Bearer $input" https://gitlab.com/api/v4/user | jq -r '.username') ;;
    *) uname=$(curl -sL -H "Authorization: Bearer $input" https://${host}/api/v1/user | jq -r '.login') ;;
  esac
  config "GH" "$devPlatf"; config "PAT" "$input"; config "USER" "$uname"
}

ghAuth() {
  devPlatf=${1:-GitHub}
  isAuthenticated=false
  case "$devPlatf" in
    GitHub) gh auth status &>/dev/null && isAuthenticated=true ;;
    GitLab) glab auth status &>/dev/null && isAuthenticated=true ;;
    *) gt auth status &>/dev/null && isAuthenticated=true ;;
  esac
  if [ $isAuthenticated == true ]; then
    GH="$devPlatf"; authFlow="CLI"
  else
    GH=$(jq -r '.GH // ""' "$simplifyNextJson" 2>/dev/null)
    [ -n "$GH" ] && { isAuthenticated=true; authFlow="PAT"; }
  fi
  while true; do
    if [ $isAuthenticated == true ]; then
      if  confirmPrompt "You already have a $GH auth token! Do you want to delete it?" ynButtons 1; then
        if [ "$authFlow" == "CLI" ]; then
          case "$GH" in
            GitHub) gh auth logout; openUrl "https://github.com/settings/applications" ;;
            GitLab) glab auth logout --hostname gitlab.com; openUrl "https://gitlab.com/-/user_settings/applications" ;;
            *)
              gt auth logout --yes
              [ $GH == "Gitea" ] && host="gitea.com" || host="codeberg.org"
              openUrl "https://${host}/user/settings/applications"
              ;;
          esac
        else
          case "$GH" in
            GitHub) tokenManUrl="https://github.com/settings/tokens" ;;
            GitLab) tokenManUrl="https://github.com/settings/tokens?state=active" ;;
            *)
              [ $GH == "Gitea" ] && host="gitea.com" || host="codeberg.org"
              tokenManUrl="https://${host}/user/settings/applications"
              ;;
          esac
          openUrl "$tokenManUrl"
          jq 'del(.GH)' "$simplifyNextJson" > temp.json && mv temp.json "$simplifyNextJson"
          jq 'del(.USER)' "$simplifyNextJson" > temp.json && mv temp.json "$simplifyNextJson"
          jq 'del(.PAT)' "$simplifyNextJson" > temp.json && mv temp.json "$simplifyNextJson"
        fi
        echo -e "$good ${Green}Successfully deleted your $GH auth token!${Reset}"
        break
      else
        break
      fi
    else
      if confirmPrompt "Do you want to increase the $devPlatf API rate limit by adding a auth token?" ynButtons; then
        pButtons=("<CLI>" "<PAT>")
        if confirmPrompt "Select a method to create a access token: (CLI) $devPlatf CLI or (PAT) Personal Access Token" pButtons 1; then
          echo -e "$running Creating $devPlatf oauth token using $devPlatf CLI.."
          case "$devPlatf" in
            GitHub)
              pkgInstall "gh"
              gh auth login -h github.com -w -p https -s public_repo,read:packages,read:user
              gh api user --jq .login | cat
              exitCode=${PIPESTATUS[0]}
              ;;
            GitLab)
              pkgInstall "glab"
              yes | glab auth login --hostname gitlab.com --web --container-registry-domains gitlab.com,gitlab.com:443,registry.gitlab.com -g https
              glab api user | jq -r '.username'
              exitCode=${PIPESTATUS[0]}
              ;;
            *)
              #https://gitea.com/gitea/cli/releases
              if ! gt --version &>/dev/null; then
                if [ $isAndroid == true ]; then
                  apt install -y -qq -o Dpkg::Progress-Fancy=1 golang git
                  export GOPATH=$HOME/go; export PATH=$PATH:$GOPATH/bin
                  git -C $HOME clone --depth 1 https://gitea.com/gitea/cli.git -q
                  go -C ~/cli build -o $PREFIX/bin/gt ~/cli/cmd/gt && rm -rf $HOME/cli
                elif [ $isMacOS == true ]; then
                  [ $(uname -m) == "x86_64" ] && ends="-darwin-amd64" || ends="-darwin-arm64"
                  dlUrl=$(curl -sL "https://gitea.com/api/v1/repos/gitea/cli/releases?pre-release=false&limit=1" | jq -r --arg ends "$ends" '.[].assets[] | select(.name | endswith($ends)) | .browser_download_url')
                  filePath="$Download/$(basename $dlUrl)"
                  dl "aria2" "$dlUrl" "$filePath"
                  sudo mv $filePath /opt/local/bin/gt
                  gt --version &>/dev/null || sudo xattr -d com.apple.quarantine /opt/local/bin/gt
                  gt --version &>/dev/null && rm -f $filePath
                elif [ $isDebian == true ]; then
                  [ $(uname -m) == "x86_64" ] && ends="_amd64.deb" || ends="_arm64.deb"
                  dlUrl=$(curl -sL "https://gitea.com/api/v1/repos/gitea/cli/releases?pre-release=false&limit=1" | jq -r --arg ends "$ends" '.[].assets[] | select(.name | endswith($ends)) | .browser_download_url')
                  filePath="$Download/$(basename $dlUrl)"
                  dl "curl" "$dlUrl" "$filePath"
                  sudo apt install -y $filePath && rm -f $filePath
                elif [ $isFedora == true ]; then
                  [ $(uname -m) == "x86_64" ] && ends=".x86_64.rpm" || ends=".aarch64.rpm"
                  dlUrl=$(curl -sL "https://gitea.com/api/v1/repos/gitea/cli/releases?pre-release=false&limit=1" | jq -r --arg ends "$ends" '.[].assets[] | select(.name | endswith($ends)) | .browser_download_url')
                  filePath="$Download/$(basename $dlUrl)"
                  dl "curl" "$dlUrl" "$filePath"
                  sudo dnf install -y $filePath &>/dev/null && rm -f $filePath
                elif [ $isAlpine == true ]; then
                  [ $(uname -m) == "x86_64" ] && ends="_x86_64.apk" || ends="_aarch64.apk"
                  dlUrl=$(curl -sL "https://gitea.com/api/v1/repos/gitea/cli/releases?pre-release=false&limit=1" | jq -r --arg ends "$ends" '.[].assets[] | select(.name | endswith($ends)) | .browser_download_url')
                  filePath="$Download/$(basename $dlUrl)"
                  dl "curl" "$dlUrl" "$filePath"
                  sudo apk add --allow-untrusted $filePath &>/dev/null && rm -f $filePath
                else
                  [ $(uname -m) == "x86_64" ] && ends="-linux-amd64" || ends="-linux-arm64"
                  dlUrl=$(curl -sL "https://gitea.com/api/v1/repos/gitea/cli/releases?pre-release=false&limit=1" | jq -r --arg ends "$ends" '.[].assets[] | select(.name | endswith($ends)) | .browser_download_url')
                  filePath="$Download/$(basename $dlUrl)"
                  dl "aria2" "$dlUrl" "$filePath"
                  sudo mv $filePath /usr/local/bin/gt
                  [ -x /usr/local/bin/gt ] || sudo chmod +x /usr/local/bin/gt
                fi
              fi
              gt --version || return 1
              [ $isAndroid == true ] && gtAuthArg="--credential-store file" || gtAuthArg=  # ~/.config/gitea-cli/credentials/*.json
              [ $devPlatf == "Gitea" ] && host="gitea.com" || host="codeberg.org"
              gt auth login --host "$host" --oauth --scopes read:package,read:repository,read:user ${gtAuthArg}
              gt api user --jq '.login'
              exitCode=$?
              ;;
          esac
          if [ $exitCode -eq 0 ]; then
            echo -e "$good ${Green}Successfully authenticated with $devPlatf CLI.${Reset}"
            echo -e "$notice ${Yellow}Your $devPlatf API rate limit has been increased!${Reset}"
            break
          fi
        else
          ghPAT "$devPlatf"
          break
        fi
      else
        break
      fi
    fi
  done
  case "$devPlatf" in
    GitHub) uname=$(gh api user --jq .login | cat) ;;
    GitLab) uname=$(glab api user | jq -r '.username') ;;
    *) uname=$(gt api user --jq '.login') ;;
  esac
  config "USER" "$uname"
  reloadGhAuth
}
