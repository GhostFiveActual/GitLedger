# Contributing to GitLedger

Thank you for contributing to GitLedger.

GitLedger is an open-source GitHub portfolio intelligence and repository lifecycle management tool.

## Development Workflow

Please do not commit directly to `main`.

Use the following workflow:

1. Fork the repository
2. Create a branch
3. Make your changes
4. Test locally
5. Submit a Pull Request

## Branch Strategy

main
: Stable releases only

dev
: Active integration branch

feature/*
: New features

fix/*
: Bug fixes

docs/*
: Documentation changes

## Testing

Before submitting a Pull Request:

### Bash Version

```bash
./gitledger
```

### PowerShell Version

```powershell
.\GitLedger.ps1
```
Verify:

* Application launches successfully
* Repository selection works
* Export works
* Archive workflow works
* Unarchive workflow works
* Delete workflow remains protected

### Safety Requirements

GitLedger manages repositories.

Changes must never:

* Delete repositories automatically
* Bypass confirmation prompts
* Remove safety warnings
* Store GitHub credentials
* Perform destructive actions without user consent

### Pull Requests

Please include:

* Summary of change
* Why the change is needed
* Testing performed
* Screenshots or terminal output when helpful
