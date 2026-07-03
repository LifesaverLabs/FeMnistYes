# MCP Atlassian Integration Setup

## Overview
This document explains how to set up the MCP Atlassian integration for Claude Code to interact with Jira and Confluence.

## Files Created
1. `mcp/atlassian.json` - Contains the Docker configuration for the MCP Atlassian server
2. `.claude/settings.local.json` - Already exists with proper permissions

## Setup Instructions

### 1. Update Claude Desktop Configuration

The MCP server needs to be registered in Claude's desktop configuration file:

**Location**: `~/Library/Application Support/Claude/claude_desktop_config.json`

Add the following to the `mcpServers` section:

```json
{
  "mcpServers": {
    "mcp-atlassian": {
      "command": "docker",
      "args": [
        "run",
        "-i",
        "--rm",
        "-e", "CONFLUENCE_URL",
        "-e", "CONFLUENCE_USERNAME",
        "-e", "CONFLUENCE_API_TOKEN",
        "-e", "JIRA_URL",
        "-e", "JIRA_USERNAME",
        "-e", "JIRA_API_TOKEN",
        "ghcr.io/sooperset/mcp-atlassian:latest"
      ],
      "env": {
        "CONFLUENCE_URL": "https://healthyconsent.atlassian.net/wiki",
        "CONFLUENCE_USERNAME": "your_email@healthyconsent.com",
        "CONFLUENCE_API_TOKEN": "your_API_token",
        "JIRA_URL": "https://healthyconsent.atlassian.net",
        "JIRA_USERNAME": "your_email@healthyconsent.com",
        "JIRA_API_TOKEN": "your_API_token"
      }
    }
  }
}
```

### 2. Prerequisites

1. **Docker Desktop** must be installed and running
2. **Claude Desktop App** must be restarted after updating the configuration

### 3. Verify Setup

After restarting Claude Desktop:
1. Open a project in Claude
2. Run `/mcp` command
3. You should see `mcp-atlassian` listed as an available server

### 4. Available MCP Tools

Once configured, the following tools will be available:
- `mcp__mcp-atlassian__jira_add_comment` - Add comments to Jira issues
- `mcp__mcp-atlassian__jira_search_issues` - Search for Jira issues
- `mcp__mcp-atlassian__jira_create_issue` - Create new Jira issues
- `mcp__mcp-atlassian__jira_update_issue` - Update existing issues
- And more...

### 5. Security Notes

⚠️ **IMPORTANT**: The `mcp/atlassian.json` file contains API tokens and should be:
1. Added to `.gitignore` to prevent accidental commits
2. Never shared publicly
3. Regenerated if compromised

### 6. Using MCP in Code

After setup, you can use MCP tools in Claude Code like this:

```python
# Example: Adding a comment to a Jira issue
result = await mcp__mcp-atlassian__jira_add_comment(
    issue_key="APP-117",
    comment="Fixed mise integration issues in commit abc123"
)
```

### 7. Troubleshooting

If MCP doesn't work:
1. Check Docker is running: `docker ps`
2. Verify the configuration file syntax
3. Restart Claude Desktop
4. Check Claude logs for errors
5. Ensure the API tokens are valid and not expired