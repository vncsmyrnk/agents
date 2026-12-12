claudedir = @claudedir@
claudeskillsdir = $(claudedir)
claudehooksdir = $(claudedir)/hooks

copilotdir = @copilotdir@
copilotskillsdir = $(copilotdir)

opencodedir = @opencodedir@
opencodeskillsdir = $(opencodedir)

claudebuilddir =  .claude-out
$(claudebuilddir):
	$(AM_V_at)mkdir $(claudebuilddir)

copilotbuilddir =  .copilot-out
$(copilotbuilddir):
	$(AM_V_at)mkdir $(copilotbuilddir)

opencodebuilddir =  .opencode-out
$(opencodebuilddir):
	$(AM_V_at)mkdir $(opencodebuilddir)

SKILLS = skills/add-agents-requirement/SKILL.md \
	skills/brainstorm/SKILL.md \
	skills/discussion/SKILL.md \
	skills/monitor/SKILL.md \
	skills/pre-change-gate/SKILL.md \
	skills/session-journal/SKILL.md

CLEANFILES =
EXTRA_DIST = \
	bin/agents \
	build/merge-json \
	.claude/settings.json \
	.claude/default.mcp.json \
	.opencode/opencode.json \
	.opencode/cli.json \
	.opencode/srt-settings.json \
	AGENTS.md

dist_claude_DATA = \
	.claude/settings.unattended.json

nodist_claude_DATA = \
	$(claudebuilddir)/CLAUDE.md \
	$(claudebuilddir)/settings.json \
	$(claudebuilddir)/default.mcp.json

dist_claudehooks_SCRIPTS = \
	.claude/hooks/mcp-ask-unlisted.sh \
	.claude/hooks/bash-ask-network.sh

dist_claude_SCRIPTS = \
	.claude/statusline-command.sh

agents: bin/agents
	$(AM_V_GEN)sed \
		-e 's|@CLAUDEDIR[@]|$(claudedir)|g' \
		-e 's|@OPENCODEDIR[@]|$(opencodedir)|g' \
		< $< > $@
	$(AM_V_at)chmod u+x $@

nodist_bin_SCRIPTS = \
	agents

CLEANFILES += agents

.PHONY: FORCE
FORCE:

$(claudebuilddir)/CLAUDE.md: AGENTS.md | $(claudebuilddir)
	$(AM_V_GEN)rm -f $@ && cp $< $@ && chmod u+w $@

CLEANFILES += $(claudebuilddir)/CLAUDE.md

$(claudebuilddir)/settings.json: .claude/settings.json FORCE | $(claudebuilddir)
	$(AM_V_GEN)rm -f $@
	$(AM_V_at)if [ -f "$(srcdir)/.claude/settings.private.json" ]; then \
		"$(srcdir)/build/merge-json" $< "$(srcdir)/.claude/settings.private.json" > $@; \
	else \
		cp $< $@ && chmod u+w $@; \
	fi

CLEANFILES += $(claudebuilddir)/settings.json

$(claudebuilddir)/default.mcp.json: .claude/default.mcp.json FORCE | $(claudebuilddir)
	$(AM_V_GEN)rm -f $@
	$(AM_V_at)if [ -f "$(srcdir)/.claude/default.mcp.private.json" ]; then \
		"$(srcdir)/build/merge-json" $< "$(srcdir)/.claude/default.mcp.private.json" > $@; \
	else \
		cp $< $@ && chmod u+w $@; \
	fi

CLEANFILES += $(claudebuilddir)/default.mcp.json

nobase_dist_claudeskills_DATA = $(SKILLS)

dist_copilot_DATA = \
	.copilot/settings.json

nodist_copilot_DATA = \
	$(copilotbuilddir)/copilot-instructions.md

$(copilotbuilddir)/copilot-instructions.md: AGENTS.md | $(copilotbuilddir)
	$(AM_V_GEN)rm -f $@ && cp $< $@ && chmod u+w $@

CLEANFILES += $(copilotbuilddir)/copilot-instructions.md

nobase_dist_copilotskills_DATA = $(SKILLS)

dist_opencode_DATA = \
	.opencode/Caddyfile

nodist_opencode_DATA = \
	$(opencodebuilddir)/AGENTS.md \
	$(opencodebuilddir)/opencode.json \
	$(opencodebuilddir)/cli.json \
	$(opencodebuilddir)/srt-settings.json

$(opencodebuilddir)/AGENTS.md: AGENTS.md | $(opencodebuilddir)
	$(AM_V_GEN)rm -f $@ && cp $< $@ && chmod u+w $@

CLEANFILES += $(opencodebuilddir)/AGENTS.md

$(opencodebuilddir)/opencode.json: .opencode/opencode.json FORCE | $(opencodebuilddir)
	$(AM_V_GEN)rm -f $@
	$(AM_V_at)if [ -f "$(srcdir)/.opencode/opencode.private.json" ]; then \
		"$(srcdir)/build/merge-json" $< "$(srcdir)/.opencode/opencode.private.json" > $@; \
	else \
		cp $< $@ && chmod u+w $@; \
	fi

CLEANFILES += $(opencodebuilddir)/opencode.json

$(opencodebuilddir)/cli.json: .opencode/cli.json FORCE | $(opencodebuilddir)
	$(AM_V_GEN)rm -f $@
	$(AM_V_at)if [ -f "$(srcdir)/.opencode/cli.private.json" ]; then \
		"$(srcdir)/build/merge-json" $< "$(srcdir)/.opencode/cli.private.json" > $@; \
	else \
		cp $< $@ && chmod u+w $@; \
	fi

CLEANFILES += $(opencodebuilddir)/cli.json

$(opencodebuilddir)/srt-settings.json: .opencode/srt-settings.json FORCE | $(opencodebuilddir)
	$(AM_V_GEN)rm -f $@
	$(AM_V_at)if [ -f "$(srcdir)/.opencode/srt-settings.private.json" ]; then \
		"$(srcdir)/build/merge-json" $< "$(srcdir)/.opencode/srt-settings.private.json" > $@; \
	else \
		cp $< $@ && chmod u+w $@; \
	fi

CLEANFILES += $(opencodebuilddir)/srt-settings.json

nobase_dist_opencodeskills_DATA = $(SKILLS)

clean-local:
	rm -rf $(claudebuilddir) $(copilotbuilddir) $(opencodebuilddir)

check-local:
	jq -e '.' $(claudebuilddir)/settings.json $(claudebuilddir)/default.mcp.json >/dev/null
	jq -e '.' $(opencodebuilddir)/cli.json $(opencodebuilddir)/opencode.json $(opencodebuilddir)/srt-settings.json >/dev/null
