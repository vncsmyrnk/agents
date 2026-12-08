AC_INIT([agents], [1.0])
AM_INIT_AUTOMAKE([-Wall -Werror foreign])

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

AC_PATH_PROG([SRT], [srt])
AS_IF([test -z "$SRT"], [AC_MSG_WARN([srt not found; 'agents opencode' requires srt at runtime])])

AC_CONFIG_FILES([Makefile])
AC_OUTPUT
