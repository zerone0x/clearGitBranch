#!/bin/bash

# Generic script to clean up branches older than 1 month
# Features:
# - Preview branches with last push dates
# - Confirmation before deletion
# - Cross-platform date handling
# - Protected branch support

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== Branch Cleanup Tool ===${NC}"
echo "This script will help you clean up branches that haven't been pushed to in over 1 month"
echo

# Calculate cutoff date (1 month ago)
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    CUTOFF_DATE=$(date -v-1m '+%Y-%m-%d')
    CUTOFF_TIMESTAMP=$(date -v-1m '+%s')
else
    # Linux
    CUTOFF_DATE=$(date -d '1 month ago' '+%Y-%m-%d')
    CUTOFF_TIMESTAMP=$(date -d '1 month ago' '+%s')
fi

echo -e "${YELLOW}Cutoff date: $CUTOFF_DATE (1 month ago)${NC}"
echo

# Protected branches that should never be deleted
PROTECTED_BRANCHES=("main" "master" "dev" "develop" "HEAD")

# Function to check if a branch is protected
is_protected() {
    local branch=$1
    local branch_name=${branch#origin/}
    
    for protected in "${PROTECTED_BRANCHES[@]}"; do
        if [[ "$branch_name" == "$protected" ]]; then
            return 0
        fi
    done
    return 1
}

# Function to format date for display
format_date() {
    local date_str=$1
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        date -j -f "%Y-%m-%d" "$date_str" "+%b %d, %Y" 2>/dev/null || echo "$date_str"
    else
        # Linux
        date -d "$date_str" "+%b %d, %Y" 2>/dev/null || echo "$date_str"
    fi
}

# Create temporary file to store branches to delete
temp_file=$(mktemp)

echo -e "${BLUE}Analyzing remote branches...${NC}"

# Get all remote branches and their last push dates
branches_found=0
while IFS= read -r line; do
    branch=$(echo "$line" | awk '{print $1}')
    date_str=$(echo "$line" | awk '{print $2}')
    
    # Skip protected branches
    if is_protected "$branch"; then
        continue
    fi
    
    # Check if branch is older than cutoff date
    if [[ "$date_str" < "$CUTOFF_DATE" ]]; then
        branch_name=${branch#origin/}
        formatted_date=$(format_date "$date_str")
        echo "$branch_name|$formatted_date|$date_str" >> "$temp_file"
        ((branches_found++))
    fi
done < <(git for-each-ref --format='%(refname:short) %(committerdate:short)' refs/remotes/origin | sort)

# Check if any branches were found
if [[ $branches_found -eq 0 ]]; then
    echo -e "${GREEN}No branches found that are older than 1 month.${NC}"
    rm -f "$temp_file"
    exit 0
fi

echo -e "${YELLOW}Found $branches_found branch(es) older than 1 month:${NC}"
echo

# Display branches in a nice table format
printf "%-40s %-20s\n" "Branch Name" "Last Push Date"
printf "%-40s %-20s\n" "$(printf '%*s' 40 | tr ' ' '-')" "$(printf '%*s' 20 | tr ' ' '-')"

while IFS='|' read -r branch_name formatted_date date_str; do
    printf "%-40s %-20s\n" "$branch_name" "$formatted_date"
done < "$temp_file"

echo
echo -e "${RED}⚠️  WARNING: This will permanently delete $branches_found remote branch(es)!${NC}"
echo

# Ask for confirmation
read -p "Do you want to proceed with deletion? Type 'yes' to confirm: " confirm

if [[ "$confirm" == "yes" ]]; then
    echo
    echo -e "${BLUE}Starting branch deletion...${NC}"
    
    deleted_count=0
    failed_count=0
    
    while IFS='|' read -r branch_name formatted_date date_str; do
        echo -n "Deleting branch: $branch_name ... "
        
        if git push origin --delete "$branch_name" 2>/dev/null; then
            echo -e "${GREEN}✓ Success${NC}"
            ((deleted_count++))
        else
            echo -e "${RED}✗ Failed${NC}"
            ((failed_count++))
        fi
    done < "$temp_file"
    
    echo
    echo -e "${BLUE}=== Deletion Summary ===${NC}"
    echo -e "${GREEN}Successfully deleted: $deleted_count branch(es)${NC}"
    if [[ $failed_count -gt 0 ]]; then
        echo -e "${RED}Failed to delete: $failed_count branch(es)${NC}"
    fi
    
else
    echo -e "${YELLOW}Deletion cancelled.${NC}"
fi

# Clean up temporary file
rm -f "$temp_file"

echo
echo -e "${BLUE}=== Remaining Remote Branches ===${NC}"
git branch -r | sort

echo
echo -e "${GREEN}Branch cleanup completed!${NC}"
