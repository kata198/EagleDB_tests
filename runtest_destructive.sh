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

echo "Pgsql:"

cpuwarm() {
    # ~40 ms of tight busy-work; enough to kick most cores into performance mode
    python3 -c '
import time
end = time.perf_counter() + 0.04
while time.perf_counter() < end:
    pass
'
}

dropdb --if-exists webstore_test >/dev/null 2>&1
createdb -T webstore_golden webstore_test

do_pgsql() {

    for i in `seq ${NUM_THREADS}`;
    do
        psql webstore_test < ${TEST_SQL_FILE_PSQL} > "output_pgsql_${i}" &
    done
    wait
}

cpuwarm;
time do_pgsql;

sync;
sleep 2;
sync;
sleep 2;

echo;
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
rm -f output_pgsql;
rm -f processed_pgsql;
echo "Processing output..."
for i in `seq ${NUM_THREADS}`;
do
    cat "output_eagle_${i}" >> output_eagle
    cat "output_pgsql_${i}" | grep -v '^INSERT' | grep -v '[(][0-9][0-9]* rows[)]' > output_pgsql.tmp
    ./process_psql_output.py output_pgsql.tmp >> processed_pgsql
done

echo;
NUM_ROWS_EAGLE=$(wc -l output_eagle | awk {'print $1'})
NUM_ROWS_PSQL=$(wc -l processed_pgsql | awk {'print $1'})

echo "Eagle rows:    ${NUM_ROWS_EAGLE}"
echo "Psql  rows:    ${NUM_ROWS_PSQL}"

#sort output_eagle > sorted_eagle
#sort processed_pgsql > sorted_pgsql

if [ 0 -eq 1 ];
then
# COMMENTED OUT
DIFF_OUTPUT="$(diff -u sorted_eagle sorted_pgsql)"

if [ -z "${DIFF_OUTPUT}" ];
then
    echo "Validated output is THE SAME";
else
    echo "Mismatched output. Press any key..."
    read x;
    echo "${DIFF_OUTPUT}";
    echo;
    echo "Eagle rows:    ${NUM_ROWS_EAGLE}"
    echo "Psql  rows:    ${NUM_ROWS_PSQL}"
fi

fi

echo

