#! /usr/bin/env fish

set -q AGENT_STATE_HOME; or set -gx AGENT_STATE_HOME /workspaces/.agent-state
set -gx CLAUDE_CONFIG_DIR $AGENT_STATE_HOME/claude
set -gx PI_CODING_AGENT_DIR $AGENT_STATE_HOME/pi
set -gx PI_CODING_AGENT_SESSION_DIR $AGENT_STATE_HOME/pi/sessions
