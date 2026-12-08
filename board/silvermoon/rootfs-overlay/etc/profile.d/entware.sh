# Entware (entware-setup) installs its programs in /opt
if [ -x /opt/bin/opkg ]; then
	case ":$PATH:" in
	*:/opt/bin:*) ;;
	*) export PATH="/opt/bin:/opt/sbin:$PATH" ;;
	esac
fi
