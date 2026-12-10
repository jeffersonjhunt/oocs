# pins.sh: sourced by the SDK's scripts: sdk/pins's NAME=value lines as shell variables. (POSIX sh)
eval "$(sed -n "s/^\([A-Z0-9_]*\)=\([^ #]*\).*$/\1='\2'/p" "$(dirname "$0")/pins")"
