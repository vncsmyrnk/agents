#!/bin/sh
# Auto-allow sandboxed Bash commands when network domains match the sandbox
# allowlist (sandbox.network.allowedDomains in ~/.claude/settings.json).
# Denies dangerouslyDisableSandbox; asks on non-allowlisted domains or missing
# sandbox config. Fails safe: unreadable settings or unparseable input both ask.
input=$(cat)
settings="$HOME/.claude/settings.json"
sandbox_ok=$(jq -r '(.sandbox.enabled == true) and (.sandbox.allowUnsandboxedCommands == false)' "$settings" 2>/dev/null) || sandbox_ok=false
if [ "$sandbox_ok" != "true" ]; then
  jq -n '{hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "ask",
    permissionDecisionReason: "Sandbox enforcement missing in settings.json"
  }}'
  exit 0
fi

allow=$(jq -c '.sandbox.network.allowedDomains // []' "$settings" 2>/dev/null) || allow='[]'
decision=$(printf '%s' "$input" | jq -c --argjson allow "$allow" '
  def allowed($p):
    if ($p | startswith("*.")) then endswith("." + ($p[2:])) else . == $p end;
  if .tool_input.dangerouslyDisableSandbox == true then
    {
      permissionDecision: "deny",
      permissionDecisionReason: "Unsandboxed Bash execution is disabled"
    }
  else
    ((.tool_input.allowed_domains // [])
      | map(. as $d | select([$allow[] as $p | $d | allowed($p)] | any | not))
      | join(", ")) as $u
    | if $u != "" then
        {
          permissionDecision: "ask",
          permissionDecisionReason: ("Command requests network access to non-allowlisted domains: " + $u)
        }
      else
        {
          permissionDecision: "allow",
          permissionDecisionReason: "Sandboxed Bash with allowlisted network"
        }
      end
  end
  | {hookSpecificOutput: ({hookEventName: "PreToolUse"} + .)}
' 2>/dev/null) || decision='{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"Unparseable hook input"}}'
printf '%s\n' "$decision"
