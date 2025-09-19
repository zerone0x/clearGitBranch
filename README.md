# Git Branch Cleanup Tool

A comprehensive bash script to help you clean up stale remote branches that haven't been pushed to in over a month.

## Features

- **Smart Detection**: Identifies branches older than 1 month based on last push date
- **Cross-Platform**: Works on both macOS and Linux with proper date handling
- **Protected Branches**: Automatically protects important branches from deletion
- **Preview Mode**: Shows which branches will be deleted before taking action
- **Interactive Confirmation**: Requires explicit user confirmation before deletion
- **Detailed Output**: Provides colored output with clear progress indicators
- **Error Handling**: Gracefully handles deletion failures and provides summary

## Prerequisites

- Git installed and configured
- Bash shell
- Access to push/delete remote branches
- Repository with remote origin configured

## Usage

1. Navigate to your Git repository
2. Make the script executable:
   ```bash
   chmod +x cleanup_old_branches.sh
   ```
3. Run the script:
   ```bash
   ./cleanup_old_branches.sh
   ```

## How It Works

1. **Analysis Phase**: The script fetches all remote branches and their last commit dates
2. **Protection Check**: Filters out protected branches (main, master, dev, develop, HEAD)
3. **Age Filtering**: Identifies branches older than 1 month from the current date
4. **Preview**: Displays a formatted table of branches to be deleted with their last push dates
5. **Confirmation**: Requires user to type 'yes' to proceed with deletion
6. **Deletion**: Attempts to delete each branch and reports success/failure
7. **Summary**: Shows final results and remaining branches

## Protected Branches

The following branches are automatically protected from deletion:
- `main`
- `master`
- `dev`
- `develop`
- `HEAD`

To modify the protected branches, edit the `PROTECTED_BRANCHES` array in the script.

## Sample Output

```
=== Branch Cleanup Tool ===
This script will help you clean up branches that haven't been pushed to in over 1 month

Cutoff date: 2024-08-19 (1 month ago)

Analyzing remote branches...
Found 3 branch(es) older than 1 month:

Branch Name                              Last Push Date      
---------------------------------------- --------------------
feature/old-login                        Jul 15, 2024        
bugfix/legacy-api                        Jun 28, 2024        
experimental/prototype                   May 10, 2024        

⚠️  WARNING: This will permanently delete 3 remote branch(es)!

Do you want to proceed with deletion? Type 'yes' to confirm: yes

Starting branch deletion...
Deleting branch: feature/old-login ... ✓ Success
Deleting branch: bugfix/legacy-api ... ✓ Success
Deleting branch: experimental/prototype ... ✓ Success

=== Deletion Summary ===
Successfully deleted: 3 branch(es)

=== Remaining Remote Branches ===
  origin/HEAD -> origin/main
  origin/develop
  origin/main

Branch cleanup completed!
```

## Safety Features

- **No Automatic Deletion**: Always requires explicit user confirmation
- **Protected Branch List**: Prevents accidental deletion of important branches
- **Clear Visual Feedback**: Uses colors and symbols to indicate status
- **Detailed Logging**: Shows exactly which branches were processed
- **Error Resilience**: Continues processing even if some deletions fail

## Customization

### Changing the Age Threshold

To modify the 1-month threshold, edit these lines in the script:

```bash
# For macOS
CUTOFF_DATE=$(date -v-1m '+%Y-%m-%d')
CUTOFF_TIMESTAMP=$(date -v-1m '+%s')

# For Linux  
CUTOFF_DATE=$(date -d '1 month ago' '+%Y-%m-%d')
CUTOFF_TIMESTAMP=$(date -d '1 month ago' '+%s')
```

Examples:
- 2 weeks: `-v-2w` (macOS) or `'2 weeks ago'` (Linux)
- 3 months: `-v-3m` (macOS) or `'3 months ago'` (Linux)
- 6 months: `-v-6m` (macOS) or `'6 months ago'` (Linux)

### Adding More Protected Branches

Edit the `PROTECTED_BRANCHES` array:

```bash
PROTECTED_BRANCHES=("main" "master" "dev" "develop" "HEAD" "staging" "production")
```

## Troubleshooting

### Permission Denied
If you get permission errors when deleting branches:
- Ensure you have push access to the repository
- Check if branch protection rules are enabled on the remote
- Verify you're authenticated with the correct Git credentials

### Script Won't Run
```bash
chmod +x cleanup_old_branches.sh
```

### No Branches Found
This is normal if:
- All branches are newer than 1 month
- All old branches are protected
- Repository has very few branches

## License

This script is provided as-is for educational and productivity purposes. Use at your own risk and always ensure you have backups of important branches before running cleanup operations.
