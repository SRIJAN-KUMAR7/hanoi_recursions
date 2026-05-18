#!/bin/bash
# Tower of Hanoi solver in Bash
# Uses recursion to move disks from rod A to C and prints each move.

declare -a ROD_A ROD_B ROD_C
move_count=0
num_disks=0

# Recursive Tower of Hanoi solver.
hanoi_recursive() {
    local n=$1
    local source=$2
    local destination=$3
    local spare=$4

    if (( n == 1 )); then
        move_disk "$source" "$destination"
        return
    fi

    hanoi_recursive $((n - 1)) "$source" "$spare" "$destination"
    move_disk "$source" "$destination"
    hanoi_recursive $((n - 1)) "$spare" "$destination" "$source"
}

# Move one disk between rods and show the current state.
move_disk() {
    local source=$1
    local destination=$2

    local source_var="ROD_$source"
    local source_array=("${!source_var}")
    local disk=${source_array[-1]}

    unset "${source_var}[-1]"

    local dest_var="ROD_$destination"
    eval "${dest_var}+=(\"$disk\")"

    ((move_count++))
    echo ""
    echo "Move #$move_count: Move disk $disk from Rod $source to Rod $destination"
    display_rods
}

# Display the current rods with ASCII formatting.
display_rods() {
    local max_height=0

    for rod_var in ROD_A ROD_B ROD_C; do
        local height=0
        case $rod_var in
            ROD_A) height=${#ROD_A[@]} ;;
            ROD_B) height=${#ROD_B[@]} ;;
            ROD_C) height=${#ROD_C[@]} ;;
        esac
        if (( height > max_height )); then
            max_height=$height
        fi
    done

    if (( max_height < num_disks )); then
        max_height=$num_disks
    fi

    echo "-------------------------------------------------------------"
    for (( level = max_height; level >= 1; level-- )); do
        printf "|"
        for rod_letter in A B C; do
            local rods=()
            case $rod_letter in
                A) rods=("${ROD_A[@]}") ;;
                B) rods=("${ROD_B[@]}") ;;
                C) rods=("${ROD_C[@]}") ;;
            esac

            if (( ${#rods[@]} >= level )); then
                local disk_size=${rods[$((level - 1))]}
                local disk_str=$(printf "[%-${disk_size}s]" | tr ' ' '=')
                printf " %-17s " "$disk_str"
            else
                printf " %-17s " "|"
            fi
            printf "|"
        done
        echo ""
    done
    echo "-------------------------------------------------------------"
    printf "    %-17s %-17s %-17s\n" "Rod A" "Rod B" "Rod C"
}

# Place all disks on rod A and show initial state.
initialize_puzzle() {
    num_disks=$1

    for (( i = num_disks; i >= 1; i-- )); do
        ROD_A+=("$i")
    done

    echo ""
    echo "Tower of Hanoi - Initial State ($num_disks disks)"
    display_rods
}

# Confirm the puzzle was solved on the destination rod.
verify_solution() {
    local destination=$1
    local final_count=0
    case $destination in
        A) final_count=${#ROD_A[@]} ;;
        B) final_count=${#ROD_B[@]} ;;
        C) final_count=${#ROD_C[@]} ;;
    esac

    echo ""
    echo "-------------------------------------------------------------"
    if (( final_count == num_disks )); then
        echo "SUCCESS! Solved in $move_count moves."
        echo "All $num_disks disks are now on Rod $destination."
    else
        echo "ERROR: Expected $num_disks disks on Rod $destination, found $final_count"
    fi
    echo "-------------------------------------------------------------"
}

main() {
    local n=${1:-3}

    if (( n < 1 || n > 8 )); then
        echo "Error: Please specify between 1 and 8 disks."
        echo "Usage: $0 [number_of_disks]"
        echo ""
        echo "Examples:"
        echo "  $0 3    # Solve with 3 disks (7 moves)"
        echo "  $0 4    # Solve with 4 disks (15 moves)"
        echo "  $0 5    # Solve with 5 disks (31 moves)"
        exit 1
    fi

    initialize_puzzle "$n"

    echo ""
    echo "Starting solution (moving from Rod A to Rod C)..."
    hanoi_recursive "$n" "A" "C" "B"

    verify_solution "C"
}

main "$@"
