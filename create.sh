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

[ ! -d "${WORK_DIR}" ] && mkdir -p ${WORK_DIR}

TPL="${ROOT_DIR}/template.json"
DST="${WORK_DIR}/work.json"
CREATE_TMPJSON="${WORK_DIR}/create-${IMG}.json"
STATUS_TMPJSON="${WORK_DIR}/status-${IMG}.json"

sed "s:%%IMAGE%%:${IMG}:g" ${TPL} > ${DST}

set -o xtrace
curl -X POST -H "Content-Type: application/json" -d @${DST} ${HOST}/api/v1/create/_ | jq > ${CREATE_TMPJSON}

res=$( cat ${CREATE_TMPJSON} | jq '.Message' | tr -d '"\r\n')

if [ -n "${res}" ]; then
	if [ "${res}" != "null" ]; then
		echo "${IMG}: failed: ${res}" >> ${RESULT_FILE}
		echo "Error: ${res}"
		exit 1
	fi
fi

res=$( ${ROOT_DIR}/wait-create.sh -h "${HOST}" -i ${IMG} )
ret=$?

if [ ${ret} -eq 0 ]; then
	status="passed"
	rm -f ${CREATE_TMPJSON} ${STATUS_TMPJSON}
	res="ok"
else
	rm -f ${CREATE_TMPJSON}
	status="failed"
fi

echo "Saved result file: ${RESULT_FILE}"
echo "${IMG}: ${status}: ${ok}" >> ${RESULT_FILE}

exit 0
