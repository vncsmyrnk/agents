AC_INIT([agents], [1.0])
AM_INIT_AUTOMAKE([-Wall -Werror foreign])

AC_ARG_WITH([claudedir],
    [AS_HELP_STRING([--with-claude-dir=DIR], [Path to claude])],
    [claudedir="$withval"],
    [claudedir="$HOME/.claude"]
)
AC_SUBST([claudedir])

AC_ARG_WITH([copilotdir],
    [AS_HELP_STRING([--with-copilot-dir=DIR], [Path to copilot])],
    [copilotdir="$withval"],
    [copilotdir="$HOME/.copilot"]
)
AC_SUBST([copilotdir])

AC_ARG_WITH([opencodedir],
    [AS_HELP_STRING([--with-opencode-dir=DIR], [Path to opencode])],
    [opencodedir="$withval"],
    [opencodedir="$HOME/.config/opencode"]
)
AC_SUBST([opencodedir])

AC_PATH_PROG([SRT], [srt])

AC_CONFIG_FILES([Makefile])
AC_OUTPUT
