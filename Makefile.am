claudedir = @claudedir@
claudeskillsdir = $(claudedir)
claudehooksdir = $(claudedir)/hooks

opencodedir = @opencodedir@
opencodeskillsdir = $(opencodedir)

privateconfig = @privateconfig@

claudebuilddir = .claude-out
$(claudebuilddir):
	mkdir $(claudebuilddir)

opencodebuilddir = .opencode-out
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
	build/merge-json \
	build/compile-config \
	config.json \
	AGENTS.md

.PHONY: FORCE
FORCE:

merged-config.json: config.json FORCE
	@rm -f $@
	@if [ -f "$(privateconfig)" ]; then \
		"$(srcdir)/build/merge-json" $< "$(privateconfig)" > $@; \
	else \
		cp $< $@ && chmod u+w $@; \
	fi

CLEANFILES += merged-config.json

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

agents: bin/agents merged-config.json $(srcdir)/build/compile-config
	@rm -f $@ $@.caddy
	@"$(srcdir)/build/compile-config" opencode-caddy-sh merged-config.json > $@.caddy
	@sed \
		-e 's|@CLAUDEDIR[@]|$(claudedir)|g' \
		-e 's|@OPENCODEDIR[@]|$(opencodedir)|g' \
		-e '/@OPENCODE_CADDY_SH@/r $@.caddy' \
		-e '/@OPENCODE_CADDY_SH@/d' \
		< $< > $@
	@rm -f $@.caddy
	@chmod u+x $@

nodist_bin_SCRIPTS = \
	agents

CLEANFILES += agents

$(claudebuilddir)/CLAUDE.md: AGENTS.md | $(claudebuilddir)
	rm -f $@ && cp $< $@ && chmod u+w $@

CLEANFILES += $(claudebuilddir)/CLAUDE.md

$(claudebuilddir)/settings.json: merged-config.json $(srcdir)/build/compile-config | $(claudebuilddir)
	@rm -f $@
	@"$(srcdir)/build/compile-config" claude-settings merged-config.json > $@

CLEANFILES += $(claudebuilddir)/settings.json

$(claudebuilddir)/default.mcp.json: merged-config.json $(srcdir)/build/compile-config | $(claudebuilddir)
	@rm -f $@
	@"$(srcdir)/build/compile-config" claude-mcp merged-config.json > $@

CLEANFILES += $(claudebuilddir)/default.mcp.json

nobase_dist_claudeskills_DATA = $(SKILLS)

nodist_opencode_DATA = \
	$(opencodebuilddir)/AGENTS.md \
	$(opencodebuilddir)/opencode.json \
	$(opencodebuilddir)/cli.json \
	$(opencodebuilddir)/srt-settings.json \
	$(opencodebuilddir)/Caddyfile

$(opencodebuilddir)/AGENTS.md: AGENTS.md | $(opencodebuilddir)
	rm -f $@ && cp $< $@ && chmod u+w $@

CLEANFILES += $(opencodebuilddir)/AGENTS.md

$(opencodebuilddir)/opencode.json: merged-config.json $(srcdir)/build/compile-config | $(opencodebuilddir)
	@rm -f $@
	@"$(srcdir)/build/compile-config" opencode-config merged-config.json > $@

CLEANFILES += $(opencodebuilddir)/opencode.json

$(opencodebuilddir)/cli.json: merged-config.json $(srcdir)/build/compile-config | $(opencodebuilddir)
	@rm -f $@
	@"$(srcdir)/build/compile-config" opencode-cli merged-config.json > $@

CLEANFILES += $(opencodebuilddir)/cli.json

$(opencodebuilddir)/srt-settings.json: merged-config.json $(srcdir)/build/compile-config | $(opencodebuilddir)
	@rm -f $@
	@"$(srcdir)/build/compile-config" opencode-srt merged-config.json > $@

CLEANFILES += $(opencodebuilddir)/srt-settings.json

$(opencodebuilddir)/Caddyfile: merged-config.json $(srcdir)/build/compile-config | $(opencodebuilddir)
	@rm -f $@
	@"$(srcdir)/build/compile-config" opencode-caddyfile merged-config.json > $@

CLEANFILES += $(opencodebuilddir)/Caddyfile

nobase_dist_opencodeskills_DATA = $(SKILLS)

clean-local:
	rm -rf $(claudebuilddir) $(opencodebuilddir)
