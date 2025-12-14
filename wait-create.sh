#!/bin/sh

while getopts "h:i:" opt; do
	case "${opt}" in
		h)
			HOST="${OPTARG}"
			;;
		i)
			IMG="${OPTARG}"
			;;
	esac
	shift $(($OPTIND - 1))
done

. /home/k1/myb-test/conf

CREATE_TMPJSON="${WORK_DIR}/create-${IMG}.json"
STATUS_TMPJSON="${WORK_DIR}/status-${IMG}.json"

status_url=$( cat ${CREATE_TMPJSON} | jq '.status' | tr -d '"\r\n' )
destroy_url=$( cat ${CREATE_TMPJSON} | jq '.destroy' | tr -d '"\r\n' )

echo "Status URL: ${status_url}"
echo "Destroy URL: ${destoy_url}"

for i in $( seq 60 ); do
	curl --no-progress-meter ${status_url} > ${STATUS_TMPJSON} 2>/dev/null
	power=$( cat ${STATUS_TMPJSON} | jq '.is_power_on' | tr -d '"\r\n' )
	echo "power[${i}/60]: [${power}]"
	[ "${power}" = "true" ] && break
	sleep 1
done

if [ ${i} -eq 60 ]; then
	curl --no-progress-meter ${destroy_url} 2>/dev/null
	echo "poweron timeout"
	exit 1
fi

ssh_url=$( cat ${STATUS_TMPJSON} | jq '.ssh_string' | tr -d '"\r\n' | grep ssh )
ret=$?
if [ ${ret} -ne 0 ]; then
	echo "no ssh string"
	curl --no-progress-meter ${destroy_url} 2>/dev/null
	exit 1
fi

echo "SSH String: [${ssh_url}]"

for i in $( seq 20 ); do
	timeout -s SIGKILL 5 ${ssh_url} date
	ret=$?
	if [ ${ret} -eq 0 ]; then
		echo "SSH PASSED"
		curl --no-progress-meter ${destroy_url} 2>/dev/null
		exit 0
	fi
	sleep 1
done

curl --no-progress-meter ${destroy_url} 2>/dev/null
echo "no ssh available [${ssh_url}]"

exit 1
