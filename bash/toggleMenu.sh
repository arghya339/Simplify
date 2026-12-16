#!/usr/bin/env bash

# Copyright (C) 2026, Arghyadeep Mondal <github.com/arghya339>

shopt -s extglob

toggleMenu() {
  local -n menu_items=$1
  local -n items_states=$2
  [ -n $3 ] && local -n menu_1st_desc=$3 || declare -A menu_1st_desc=()
  [ -n $4 ] && local -n menu_2nd_desc=$4 || declare -A menu_2nd_desc=()
  local -n selected_items=$5
  hl_item=${6:-0}
  local -n first_and_last_menu_buttons=$7
  [ ${#first_and_last_menu_buttons[@]} -ne 2 ] && first_and_last_menu_buttons=("<Done>" "<Back>")
  first_menu_button=${first_and_last_menu_buttons[0]}; last_menu_button=${first_and_last_menu_buttons[1]}
  [ $# -lt 2 ] && { echo -e "$notice toggleMenu need atleast two args !!"; return 2; }
  hl_button=0
  incl_all_state=0  # 0 for Include All, 1 for Exclude All
  col_items=10  # 3LnMenuGuides Space + Space menuButtons + Space selectionStatus itemsStatus pageStatus
  [ ${#menu_1st_desc[@]} -ne 0 ] && col_items=$((col_items + 1))  # 2ndDesc
  [ ${#menu_2nd_desc[@]} -ne 0 ] && col_items=$((col_items + 2))  # 2Ln1stDesc
  items_per_page=$((rows - col_items))
  current_page=$((hl_item / items_per_page))
  total_pages=$(( (${#menu_items[@]} + items_per_page - 1) / items_per_page ))

  local -A default_states=()
  for item in "${menu_items[@]}"; do
    default_states["$item"]=${items_states["$item"]:-0}
  done

  selected_items=()
  for item in "${menu_items[@]}"; do
    [[ ${items_states["$item"]} -eq 1 ]] && selected_items+=("$item")
  done

  show_menu() {
    printf '\033[2J\033[3J\033[H'
    echo -n "Navigate with [↑] [↓] [→] [←]"
    [ $isMacOS == false ] && echo -n " [PGUP] [PGDN]"
    echo -e "\nToggle with [␣]"
    echo -e "Confirm with [↵]\n"

    start_index=$((current_page * items_per_page))
    end_index=$((start_index + items_per_page - 1))
    [ $end_index -ge ${#menu_items[@]} ] && end_index=$((${#menu_items[@]} - 1))

    for ((i=start_index; i<=end_index; i++)); do
      item="${menu_items[i]}"
      state=${items_states["$item"]}
      [ $state -eq 1 ] && mark="$symbol1" || mark="$symbol0"

      if [ $i -eq $hl_item ]; then
        echo -e "${whiteBG}$mark $item${Reset}"
      else
        echo -e "$mark $item"
      fi
    done

    for ((i=end_index+1; i<(start_index + items_per_page); i++)); do
      echo
    done

    [ $incl_all_state -eq 0 ] && ieLabel="<Include All>" || ieLabel="<Exclude All>"
    buttons_row=
    for ((i=0; i<$((${#first_and_last_menu_buttons[@]} + 2)); i++)); do
      case $i in
        0) button="$first_menu_button" ;;
        1) button="<Recommend>" ;;
        2) button="$ieLabel" ;;
        3) button="$last_menu_button" ;;
      esac
      [ $i -eq $hl_button ] && button="${whiteBG}$hl_button_symbol $button ${Reset}" || button="  $button "
      [ $i -eq 0 ] && buttons_row+="$button" || buttons_row+=" $button"
    done
    echo -e "\n$buttons_row"

    [ ${#selected_items[@]} -le 1 ] && echo -e "\nSelected: ${#selected_items[@]} item" || echo -e "\nSelected: ${#selected_items[@]} items"

    current_page_items=$((end_index - start_index + 1))
    previous_page_items=$((current_page * items_per_page))
    echo "Items: $((previous_page_items + current_page_items))/${#menu_items[@]}"

    [ ${#menu_items[@]} -gt $items_per_page ] && echo "Page $((current_page + 1))/$total_pages"

    hl_item_name="${menu_items[hl_item]}"
    [ -n "${menu_2nd_desc["$hl_item_name"]}" ] && echo "${menu_2nd_desc["$hl_item_name"]}"
    ([ -n "${menu_1st_desc["$hl_item_name"]}" ] && [ "${menu_1st_desc["$hl_item_name"]}" != "null" ]) && echo -ne "ⓘ ${menu_1st_desc["$hl_item_name"]}"
  }

  printf '\033[?25l'
  while true; do
    current_page=$((hl_item / items_per_page))
    show_menu
    IFS= read -rsn1 key
      case $key in
        $'\E')  # ESC
          # /bin/bash -c 'read -r -p "Type any ESC key: " input && printf "You Entered: %q\n" "$input"'  # q=safelyQuoted
          read -rsn2 -t 0.1 key2
          case "$key2" in
            '[A')  # Up arrow
              if [ $hl_item -gt 0 ]; then
                ((hl_item--))
              else
                hl_item=$((${#menu_items[@]} - 1))
              fi
              ;;
            '[B')  # Dn arrow
              if [ $hl_item -lt $(( ${#menu_items[@]} - 1 )) ]; then
                ((hl_item++))
              else
                hl_item=0
              fi
              ;;
            '[5')  # PgUp
              target_page=$((current_page - 1))
              if [ $target_page -lt 0 ]; then
                 target_page=$((total_pages - 1))
              fi
              hl_item=$((target_page * items_per_page))
              ;;
            '[6')  # PgDn
              target_page=$((current_page + 1))
              if [ $target_page -ge $total_pages ]; then
               target_page=0
              fi
              hl_item=$((target_page * items_per_page))
              ;;
            '[C')  # right arrow
              ((hl_button++))
              [ $hl_button -gt 3 ] && hl_button=0 ;;
            '[D')  # left arrow
              ((hl_button--))
              [ $hl_button -lt 0 ] && hl_button=3 ;;
          esac
          ;;
        " ")  # Space
          if [ ${items_states["$hl_item_name"]} -eq 1 ]; then
            items_states["$hl_item_name"]=0
            for i in "${!selected_items[@]}"; do
              [ "${selected_items[i]}" == "$hl_item_name" ] && unset 'selected_items[i]'
            done
            selected_items=("${selected_items[@]}")
          else
            items_states["$hl_item_name"]=1
            [[ ! " ${selected_items[@]} " =~ " ${hl_item_name} " ]] && selected_items+=("$hl_item_name")
          fi
          ;;
        "")  # Enter
          if [ $hl_button -eq 0 ]; then
            if [ ${#selected_items[@]} -gt 0 ]; then
              printf '\033[2J\033[3J\033[H\033[?25h'
              #for item in "${selected_items[@]}"; do echo "$item"; done
              return 0
            else
              printf '\033[2J\033[3J\033[H'
              echo -e "NO ITEMS SELECTED !!\n"
              read -p "Press Enter to continue..."
            fi
          elif [ $hl_button -eq 1 ]; then
            for key in "${!items_states[@]}"; do
              items_states["$key"]=${default_states["$key"]}
            done
            selected_items=()
            for item in "${menu_items[@]}"; do
              if [ ${items_states["$item"]} -eq 1 ]; then
                selected_items+=("$item")
              fi
            done
          elif [ $hl_button -eq 2 ]; then
            if [ $incl_all_state -eq 0 ]; then
              for item in "${menu_items[@]}"; do
                items_states["$item"]=1
              done
              selected_items=("${menu_items[@]}")
              incl_all_state=1
            else
              for item in "${menu_items[@]}"; do
                items_states["$item"]=0
              done
              selected_items=()
              incl_all_state=0
            fi
          else
            printf '\033[2J\033[3J\033[H\033[?25h'
            return 1
          fi
          ;;
      esac
  done
}
