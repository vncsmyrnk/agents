agentsdir = @agentsdir@

claudedir = @claudedir@
claudeskillsdir = $(claudedir)
claudehooksdir = $(claudedir)/hooks

opencodedir = @opencodedir@
opencodeskillsdir = $(opencodedir)

agentsbuilddir = .agents-out
$(agentsbuilddir):
	$(AM_V_at)mkdir $(agentsbuilddir)

claudebuilddir = .claude-out
$(claudebuilddir):
	$(AM_V_at)mkdir $(claudebuilddir)

opencodebuilddir = .opencode-out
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
	bin/agents-monitor \
	build/merge-json \
	.agents/Caddyfile \
	.agents/secrets.json \
	.agents/srt-settings.json \
	.claude/settings.json \
	.claude/default.mcp.json \
	.claude/srt-settings.json \
	.opencode/opencode.json \
	.opencode/cli.json \
	.opencode/srt-settings.json \
	AGENTS.md

nodist_agents_DATA = \
	$(agentsbuilddir)/Caddyfile \
	$(agentsbuilddir)/secrets.json \
	$(agentsbuilddir)/srt-claude.json \
	$(agentsbuilddir)/srt-opencode.json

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
		-e 's|@BINDIR[@]|$(bindir)|g' \
		-e 's|@AGENTSDIR[@]|$(agentsdir)|g' \
		-e 's|@CLAUDEDIR[@]|$(claudedir)|g' \
		-e 's|@OPENCODEDIR[@]|$(opencodedir)|g' \
		< $< > $@
	$(AM_V_at)chmod u+x $@

agents-monitor: bin/agents-monitor
	$(AM_V_GEN)rm -f $@ && cp $< $@ && chmod u+x $@

nodist_bin_SCRIPTS = \
	agents \
	agents-monitor

CLEANFILES += agents agents-monitor

.PHONY: FORCE
FORCE:

$(agentsbuilddir)/Caddyfile: .agents/Caddyfile FORCE | $(agentsbuilddir)
	$(AM_V_GEN)rm -f $@
	$(AM_V_at)if [ -f "$(srcdir)/.agents/Caddyfile.private" ]; then \
		cat $< > $@ && printf '\n' >> $@ && cat "$(srcdir)/.agents/Caddyfile.private" >> $@; \
	else \
		cp $< $@ && chmod u+w $@; \
	fi

CLEANFILES += $(agentsbuilddir)/Caddyfile

$(agentsbuilddir)/secrets.json: .agents/secrets.json FORCE | $(agentsbuilddir)
	$(AM_V_GEN)rm -f $@
	$(AM_V_at)if [ -f "$(srcdir)/.agents/secrets.private.json" ]; then \
		"$(srcdir)/build/merge-json" $< "$(srcdir)/.agents/secrets.private.json" > $@; \
	else \
		cp $< $@ && chmod u+w $@; \
	fi

CLEANFILES += $(agentsbuilddir)/secrets.json

$(agentsbuilddir)/srt-claude.json: .agents/srt-settings.json .claude/srt-settings.json FORCE | $(agentsbuilddir)
	$(AM_V_GEN)rm -f $@
	$(AM_V_at)"$(srcdir)/build/merge-json" $(srcdir)/.agents/srt-settings.json $(srcdir)/.claude/srt-settings.json > $@.tmp && \
	if [ -f "$(srcdir)/.agents/srt-settings.private.json" ]; then \
		"$(srcdir)/build/merge-json" $@.tmp "$(srcdir)/.agents/srt-settings.private.json" > $@.tmp2 && mv $@.tmp2 $@.tmp; \
	fi && \
	if [ -f "$(srcdir)/.claude/srt-settings.private.json" ]; then \
		"$(srcdir)/build/merge-json" $@.tmp "$(srcdir)/.claude/srt-settings.private.json" > $@.tmp2 && mv $@.tmp2 $@.tmp; \
	fi && \
	sed -e 's|@BINDIR[@]|$(bindir)|g' < $@.tmp > $@ && rm -f $@.tmp

CLEANFILES += $(agentsbuilddir)/srt-claude.json

$(agentsbuilddir)/srt-opencode.json: .agents/srt-settings.json .opencode/srt-settings.json FORCE | $(agentsbuilddir)
	$(AM_V_GEN)rm -f $@
	$(AM_V_at)"$(srcdir)/build/merge-json" $(srcdir)/.agents/srt-settings.json $(srcdir)/.opencode/srt-settings.json > $@.tmp && \
	if [ -f "$(srcdir)/.agents/srt-settings.private.json" ]; then \
		"$(srcdir)/build/merge-json" $@.tmp "$(srcdir)/.agents/srt-settings.private.json" > $@.tmp2 && mv $@.tmp2 $@.tmp; \
	fi && \
	if [ -f "$(srcdir)/.opencode/srt-settings.private.json" ]; then \
		"$(srcdir)/build/merge-json" $@.tmp "$(srcdir)/.opencode/srt-settings.private.json" > $@.tmp2 && mv $@.tmp2 $@.tmp; \
	fi && \
	sed -e 's|@BINDIR[@]|$(bindir)|g' < $@.tmp > $@ && rm -f $@.tmp

CLEANFILES += $(agentsbuilddir)/srt-opencode.json

$(claudebuilddir)/CLAUDE.md: AGENTS.md | $(claudebuilddir)
	$(AM_V_GEN)rm -f $@ && cp $< $@ && chmod u+w $@

CLEANFILES += $(claudebuilddir)/CLAUDE.md

$(claudebuilddir)/settings.json: .claude/settings.json FORCE | $(claudebuilddir)
	$(AM_V_GEN)rm -f $@
	$(AM_V_at)if [ -f "$(srcdir)/.claude/settings.private.json" ]; then \
		"$(srcdir)/build/merge-json" $< "$(srcdir)/.claude/settings.private.json" \
			| sed -e 's|@BINDIR[@]|$(bindir)|g' > $@; \
	else \
		sed -e 's|@BINDIR[@]|$(bindir)|g' < $< > $@ && chmod u+w $@; \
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

nodist_opencode_DATA = \
	$(opencodebuilddir)/AGENTS.md \
	$(opencodebuilddir)/opencode.json \
	$(opencodebuilddir)/cli.json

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

nobase_dist_opencodeskills_DATA = $(SKILLS)

clean-local:
	rm -rf $(agentsbuilddir) $(claudebuilddir) $(opencodebuilddir)

check-local:
	bash -n ./agents
	jq -e '.' $(agentsbuilddir)/secrets.json $(agentsbuilddir)/srt-claude.json $(agentsbuilddir)/srt-opencode.json >/dev/null
	jq -e '.' $(claudebuilddir)/settings.json $(claudebuilddir)/default.mcp.json >/dev/null
	jq -e '.' $(opencodebuilddir)/cli.json $(opencodebuilddir)/opencode.json >/dev/null
	jq -e '.sandbox.enabled == false' $(claudebuilddir)/settings.json >/dev/null
	jq -e '(.filesystem.allowRead | index("$(bindir)/agents")) != null and (.filesystem.allowRead | index("$(bindir)/agents-monitor")) != null' $(agentsbuilddir)/srt-claude.json >/dev/null
	jq -e '(.filesystem.allowRead | index("$(bindir)/agents")) != null and (.filesystem.allowRead | index("$(bindir)/agents-monitor")) != null' $(agentsbuilddir)/srt-opencode.json >/dev/null
	if command -v caddy >/dev/null 2>&1; then AGENTS_PROXY_SOCKET=/tmp/check.sock caddy adapt --config $(agentsbuilddir)/Caddyfile --adapter caddyfile >/dev/null; fi
	./agents monitor --self-test >/dev/null
