#!/bin/bash

################################################################################
# Tower of Hanoi Solver - Bash Implementation
# 
# This script solves the Tower of Hanoi puzzle and displays the state visually
# after each move. The puzzle involves moving disks from one rod to another.
#
# The solution uses RECURSION - a function that calls itself with simpler
# sub-problems until reaching the base case.
################################################################################

# Global arrays to track disk positions on three rods
declare -a ROD_A ROD_B ROD_C
move_count=0
num_disks=0

################################################################################
# FUNCTION: hanoi_recursive
# 
# This is the RECURSIVE CORE of the solution.
# 
# RECURSION EXPLANATION:
# The function solves the Tower of Hanoi by breaking it into smaller subproblems.
# 
# ├─ Base Case: if n == 1, move disk directly (recursion stops)
# └─ Recursive Case: To move n disks from source to destination using spare:
#    1. Recursively move (n-1) disks from source to spare (using destination)
#    2. Move the largest disk from source to destination (direct move)
#    3. Recursively move (n-1) disks from spare to destination (using source)
#
# Each recursive call works with a smaller problem (n-1 disks) until n reaches 1.
# This is a classic "divide and conquer" recursion pattern.
#
# Example with 3 disks:
#   hanoi(3, A, C, B)
#   ├─ hanoi(2, A, B, C)      [move 2 disks from A to B]
#   ├─ move disk from A to C  [move the big disk]
#   └─ hanoi(2, B, C, A)      [move 2 disks from B to C]
################################################################################

hanoi_recursive() {
    local n=$1
    local source=$2
    local destination=$3
    local spare=$4
    
    # ========== BASE CASE: n == 1 (recursion stops here) ==========
    if (( n == 1 )); then
        move_disk "$source" "$destination"
        return
    fi
    
    # ===== RECURSIVE CASE: divide problem into 3 steps =====
    # Step 1: Move (n-1) disks from source to spare (RECURSIVE CALL #1)
    hanoi_recursive $((n - 1)) "$source" "$spare" "$destination"
    
    # Step 2: Move the largest disk (non-recursive, direct move)
    move_disk "$source" "$destination"
    
    # Step 3: Move (n-1) disks from spare to destination (RECURSIVE CALL #2)
    hanoi_recursive $((n - 1)) "$spare" "$destination" "$source"
}

################################################################################
# FUNCTION: move_disk
# 
# Helper function that performs a single disk move and updates the display.
# This is called by the recursive function.
################################################################################

move_disk() {
    local source=$1
    local destination=$2
    
    # Remove disk from source rod (pop from array)
    local source_var="ROD_$source"
    local source_array=("${!source_var}")
    local disk=${source_array[-1]}
    
    # Remove last element from source
    unset "${source_var}[-1]"
    
    # Add disk to destination rod (push to array)
    local dest_var="ROD_$destination"
    eval "${dest_var}+=(\"$disk\")"
    
    # Increment move counter and display state
    ((move_count++))
    
    echo ""
    echo "Move #$move_count: Move disk $disk from Rod $source to Rod $destination"
    display_rods
}

################################################################################
# FUNCTION: display_rods
# 
# Visualizes the current state of all three rods using ASCII characters.
# This uses ITERATION (for loops) to draw each rod and its disks.
################################################################################

display_rods() {
    local max_height=0
    
    # ========== ITERATION 1: Find the tallest rod (for scaling) ==========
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
    
    # Ensure we have at least the original height
    if (( max_height < num_disks )); then
        max_height=$num_disks
    fi
    
    # ===== ITERATION 2: Draw rods from top to bottom (nested loops) =====
    echo "============================================================"
    
    for (( level = max_height; level >= 1; level-- )); do
        # For each level, draw all three rods (ITERATION over rods)
        printf "|"
        
        for rod_letter in A B C; do
            local rods=()
            case $rod_letter in
                A) rods=("${ROD_A[@]}") ;;
                B) rods=("${ROD_B[@]}") ;;
                C) rods=("${ROD_C[@]}") ;;
            esac
            
            # Check if this level has a disk
            if (( ${#rods[@]} >= level )); then
                local disk_size=${rods[$((level - 1))]}
                local disk_str=$(printf "[%-${disk_size}s]" | tr ' ' '=')
                printf " %-17s " "$disk_str"
            else
                # Empty space at this level
                printf " %-17s " "|"
            fi
            printf "|"
        done
        echo ""
    done
    
    # Draw base
    echo "============================================================"
    printf "    %-17s %-17s %-17s\n" "Rod A" "Rod B" "Rod C"
}

################################################################################
# FUNCTION: initialize_puzzle
# 
# Sets up the initial state with all disks on Rod A.
# Uses ITERATION to populate the first rod.
################################################################################

initialize_puzzle() {
    num_disks=$1
    
    # ===== ITERATION: Initialize Rod A with n disks (largest to smallest) =====
    for (( i = num_disks; i >= 1; i-- )); do
        ROD_A+=("$i")
    done
    
    echo ""
    echo "Tower of Hanoi - Initial State ($num_disks disks)"
    display_rods
}

################################################################################
# FUNCTION: verify_solution
# 
# Checks that all disks have been successfully moved to the destination rod.
# Uses ITERATION to check each rod.
################################################################################

verify_solution() {
    local destination=$1
    
    # ===== ITERATION: Count total disks in destination rod =====
    local final_count=0
    case $destination in
        A) final_count=${#ROD_A[@]} ;;
        B) final_count=${#ROD_B[@]} ;;
        C) final_count=${#ROD_C[@]} ;;
    esac
    
    echo ""
    echo "============================================================"
    if (( final_count == num_disks )); then
        echo "SUCCESS! Solved in $move_count moves."
        echo "All $num_disks disks are now on Rod $destination."
    else
        echo "ERROR: Expected $num_disks disks on Rod $destination, found $final_count"
    fi
    echo "============================================================"
}

################################################################################
# MAIN EXECUTION
################################################################################

main() {
    local n=${1:-3}  # Default to 3 disks if not specified
    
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
    
    # Initialize the puzzle
    initialize_puzzle "$n"
    
    # Solve using recursion: move all n disks from A to C using B as spare
    echo ""
    echo "Starting solution (moving from Rod A to Rod C)..."
    hanoi_recursive "$n" "A" "C" "B"
    
    # Verify the solution
    verify_solution "C"
}

# Run main if script is executed directly
main "$@"