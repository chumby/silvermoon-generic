# tslib (ts_calibrate, ts_test, SDL programs on the framebuffer)
for n in /sys/class/input/event*/device/name; do
	if [ "$(cat $n 2>/dev/null)" = "Chumby 8 touchscreen" ]; then
		e=${n%/device/name}
		export TSLIB_TSDEVICE=/dev/input/${e##*/}
		break
	fi
done
export TSLIB_FBDEVICE=/dev/fb0 TSLIB_CALIBFILE=/etc/pointercal
unset n e
