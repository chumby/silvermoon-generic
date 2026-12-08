# X programs started from a console shell go to the running X server
[ -z "$DISPLAY" ] && [ -e /tmp/.X11-unix/X0 ] && export DISPLAY=:0
