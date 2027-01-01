AC_INIT([agents], [1.0])
AM_INIT_AUTOMAKE([-Wall -Werror foreign])
AM_SILENT_RULES([yes])

AC_ARG_WITH([agents-dir],
    [AS_HELP_STRING([--with-agents-dir=DIR], [Path to shared agents config])],
    [agentsdir="$withval"],
    [agentsdir="$HOME/.config/agents"]
)
AC_SUBST([agentsdir])

AC_ARG_WITH([claude-dir],
    [AS_HELP_STRING([--with-claude-dir=DIR], [Path to claude])],
    [claudedir="$withval"],
    [claudedir="$HOME/.claude"]
)
AC_SUBST([claudedir])

AC_ARG_WITH([copilot-dir],
    [AS_HELP_STRING([--with-copilot-dir=DIR], [Path to copilot])],
    [copilotdir="$withval"],
    [copilotdir="$HOME/.copilot"]
)
AC_SUBST([copilotdir])

AC_ARG_WITH([opencode-dir],
    [AS_HELP_STRING([--with-opencode-dir=DIR], [Path to opencode])],
    [opencodedir="$withval"],
    [opencodedir="$HOME/.config/opencode"]
)
AC_SUBST([opencodedir])

AC_PATH_PROG([JQ], [jq])
AS_IF([test -z "$JQ"], [AC_MSG_ERROR([jq is required to build and run hooks])])

AC_PATH_PROG([PYTHON3], [python3])
AS_IF([test -z "$PYTHON3"], [AC_MSG_ERROR([python3 is required to run agents-monitor])])

AC_PATH_PROG([SRT], [srt])
AS_IF([test -z "$SRT"], [AC_MSG_WARN([srt not found; 'agents claude' and 'agents opencode' require srt at runtime])])

AC_PATH_PROG([CADDY], [caddy])
AS_IF([test -z "$CADDY"],
    [AC_MSG_WARN([caddy v2 not found; 'agents' MCP proxy requires caddy v2 at runtime])],
    [AS_IF([! "$CADDY" version >/dev/null 2>&1],
        [AC_MSG_WARN([installed caddy is not v2; 'agents' MCP proxy requires caddy v2 at runtime])])])

AC_CONFIG_FILES([Makefile])
AC_OUTPUT
