AC_INIT([agents], [1.0])
AM_INIT_AUTOMAKE([-Wall -Werror foreign])

AC_ARG_WITH([claude-dir],
    [AS_HELP_STRING([--with-claude-dir=DIR], [Path to claude])],
    [claudedir="$withval"],
    [claudedir="$HOME/.claude"]
)
AC_SUBST([claudedir])

AC_ARG_WITH([opencode-dir],
    [AS_HELP_STRING([--with-opencode-dir=DIR], [Path to opencode])],
    [opencodedir="$withval"],
    [opencodedir="$HOME/.config/opencode"]
)
AC_SUBST([opencodedir])

AC_ARG_WITH([private-config],
    [AS_HELP_STRING([--with-private-config=FILE], [Path to private config overlay])],
    [privateconfig="$withval"],
    [privateconfig="$HOME/.config/agents/private.json"]
)
AC_SUBST([privateconfig])

AC_PATH_PROG([JQ], [jq])
AS_IF([test -z "$JQ"], [AC_MSG_ERROR([jq is required to build and run hooks])])

AC_PATH_PROG([SRT], [srt])
AS_IF([test -z "$SRT"], [AC_MSG_WARN([srt not found; 'agents opencode' requires srt at runtime])])

AC_PATH_PROG([CADDY], [caddy])
AS_IF([test -z "$CADDY"],
    [AC_MSG_WARN([caddy v2 not found; 'agents opencode' MCP proxy requires caddy v2 at runtime])],
    [AS_IF([! "$CADDY" version >/dev/null 2>&1],
        [AC_MSG_WARN([installed caddy is not v2; 'agents opencode' MCP proxy requires caddy v2 at runtime])])])

AC_CONFIG_FILES([Makefile])
AC_OUTPUT
