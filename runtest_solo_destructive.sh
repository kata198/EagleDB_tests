#!/bin/bash

if [ $# -lt 2 ];
then
    if [ $# -eq 1 ];
    then
        TEST_SQL_FILE_EAGLE="$1"
        TEST_SQL_FILE_PSQL="$1"
    else
        echo "Usage: $0 [for eagle].sql  [for psql ].sql" >&2
        exit 1;
    fi
else
    TEST_SQL_FILE_EAGLE="$1"
    TEST_SQL_FILE_PSQL="$2"
fi

NUM_THREADS=6

cpuwarm() {
    # ~40 ms of tight busy-work; enough to kick most cores into performance mode
    python3 -c '
import time
end = time.perf_counter() + 0.04
while time.perf_counter() < end:
    pass
'
}

cpuwarm;
echo;
echo "Eagle:"

#cp -f webstore.db destroy.db;

do_eagle() {
    for i in `seq ${NUM_THREADS}`;
    do
        ./eagle_sql_server_client ${TEST_SQL_FILE_EAGLE} > "output_eagle_${i}" &
    done
    wait

}

cpuwarm;
time do_eagle;

cp -f webstore.db destroy.db;

rm -f output_eagle;
echo "Processing output..."
for i in `seq ${NUM_THREADS}`;
do
    cat "output_eagle_${i}" >> output_eagle
done

echo;
NUM_ROWS_EAGLE=$(wc -l output_eagle | awk {'print $1'})

echo "Eagle rows:    ${NUM_ROWS_EAGLE}"

echo

