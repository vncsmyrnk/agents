claudedir = @claudedir@
claudeskillsdir = $(claudedir)
claudehooksdir = $(claudedir)/hooks

copilotdir = @copilotdir@
copilotskillsdir = $(copilotdir)

opencodedir = @opencodedir@
opencodeskillsdir = $(opencodedir)

claudebuilddir =  .claude-out
$(claudebuilddir):
	mkdir $(claudebuilddir)

copilotbuilddir =  .copilot-out
$(copilotbuilddir):
	mkdir $(copilotbuilddir)

opencodebuilddir =  .opencode-out
$(opencodebuilddir):
	mkdir $(opencodebuilddir)

SKILLS = skills/add-agents-requirement/SKILL.md \
	skills/brainstorm/SKILL.md \
	skills/discussion/SKILL.md \
	skills/pre-change-gate/SKILL.md \
	skills/session-journal/SKILL.md

CLEANFILES =
EXTRA_DIST = \
	bin/agents \
	.claude/settings.json \
	.claude/settings.private.json \
	.claude/default.mcp.json \
	.claude/default.mcp.private.json \
	.opencode/opencode.json \
	.opencode/opencode.private.json \
	.opencode/cli.json \
	.opencode/cli.private.json \
	.opencode/srt-settings.json \
	.opencode/srt-settings.private.json \
	AGENTS.md

dist_claude_DATA = \
	$(claudebuilddir)/CLAUDE.md \
	$(claudebuilddir)/settings.json \
	$(claudebuilddir)/default.mcp.json \
	.claude/settings.unattended.json

dist_claudehooks_SCRIPTS = \
	.claude/hooks/mcp-ask-unlisted.sh \
	.claude/hooks/bash-ask-network.sh

dist_claude_SCRIPTS = \
	.claude/statusline-command.sh

agents: bin/agents
	sed \
		-e 's|@CLAUDEDIR[@]|$(claudedir)|g' \
		-e 's|@OPENCODEDIR[@]|$(opencodedir)|g' \
		< $< > $@
	chmod u+x $@

dist_bin_SCRIPTS = \
	agents

CLEANFILES += agents

$(claudebuilddir)/CLAUDE.md: AGENTS.md | $(claudebuilddir)
	cp $< $@

CLEANFILES += $(claudebuilddir)/CLAUDE.md

$(claudebuilddir)/settings.json: .claude/settings.json .claude/settings.private.json | $(claudebuilddir)
	@if [ ! -f .claude/settings.private.json ]; then \
		cp $< $@; \
		exit 0; \
	fi
	./build/merge-json $^ > $@

CLEANFILES += $(claudebuilddir)/settings.json

.claude/settings.private.json:
	echo "{}" > $@

$(claudebuilddir)/default.mcp.json: .claude/default.mcp.json .claude/default.mcp.private.json | $(claudebuilddir)
	@if [ ! -f .claude/default.mcp.private.json ]; then \
		cp $< $@; \
		exit 0; \
	fi
	./build/merge-json $^ > $@

CLEANFILES += $(claudebuilddir)/default.mcp.json

.claude/default.mcp.private.json:
	echo "{}" > $@

nobase_dist_claudeskills_DATA = $(SKILLS)

dist_copilot_DATA = \
	$(copilotbuilddir)/copilot-instructions.md \
	.copilot/settings.json

$(copilotbuilddir)/copilot-instructions.md: AGENTS.md | $(copilotbuilddir)
	cp $< $@

CLEANFILES += $(copilotbuilddir)/copilot-instructions.md

nobase_dist_copilotskills_DATA = $(SKILLS)

dist_opencode_DATA = \
	$(opencodebuilddir)/AGENTS.md \
	$(opencodebuilddir)/opencode.json \
	$(opencodebuilddir)/cli.json \
	$(opencodebuilddir)/srt-settings.json

$(opencodebuilddir)/AGENTS.md: AGENTS.md | $(opencodebuilddir)
	cp $< $@

CLEANFILES += $(opencodebuilddir)/AGENTS.md

$(opencodebuilddir)/opencode.json: .opencode/opencode.json .opencode/opencode.private.json | $(opencodebuilddir)
	@if [ ! -f .opencode/opencode.private.json ]; then \
		cp $< $@; \
		exit 0; \
	fi
	./build/merge-json $^ > $@

CLEANFILES += $(opencodebuilddir)/opencode.json

.opencode/opencode.private.json:
	echo "{}" > $@

$(opencodebuilddir)/cli.json: .opencode/cli.json .opencode/cli.private.json | $(opencodebuilddir)
	@if [ ! -f .opencode/cli.private.json ]; then \
		cp $< $@; \
		exit 0; \
	fi
	./build/merge-json $^ > $@

CLEANFILES += $(opencodebuilddir)/cli.json

.opencode/cli.private.json:
	echo "{}" > $@

$(opencodebuilddir)/srt-settings.json: .opencode/srt-settings.json .opencode/srt-settings.private.json | $(opencodebuilddir)
	@if [ ! -f .opencode/srt-settings.private.json ]; then \
		cp $< $@; \
		exit 0; \
	fi
	./build/merge-json $^ > $@

CLEANFILES += $(opencodebuilddir)/srt-settings.json

.opencode/srt-settings.private.json:
	echo "{}" > $@

nobase_dist_opencodeskills_DATA = $(SKILLS)
