#!/bin/sh
# todo: test profiles in same way
HOST="http://172.16.0.92"

cat > ~/.ssh/config <<EOF
Host *
ControlMaster auto
#ControlPath ~/.ssh/sockets/%r@%h:%p
StrictHostKeyChecking no
UserKnownHostsFile /dev/null
BatchMode=yes
StrictHostKeyChecking=no
ConnectTimeout=5
ServerAliveInterval=10
EOF


IMAGES=$( curl --no-progress-meter ${HOST}/images 2>/dev/null | jq '.images' | grep '"' | tr -d '",' | xargs )

if [ -z "${IMAGES}" ]; then
	echo "empty images"
	exit 1
fi

echo "Image list: [${IMAGES}]"

. /home/k1/myb-test/conf
truncate -s0 ${RESULT_FILE}

#
DATE_CMD="date"

FULL_ST_TIME=$( ${DATE_CMD} +%s )
st_time=$( ${DATE_CMD} +%s )

for img in ${IMAGES}; do
	/home/k1/myb-test/create.sh -h "${HOST}" -i ${img}
done

_abs_end_time=$( ${DATE_CMD} +%s )
