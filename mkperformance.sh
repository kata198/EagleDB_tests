#!/bin/bash

date;
cat ../Makefile | grep ^'export CC' | sed 's/.*=//'

if [ "$1" != "--notests" ];
then
    echo -en "\n-- Eagle Tests:\n\n"

    ./run_eagle_tests.py | grep -E '(Ran for|passed)'
fi

kill `pidof2 eagle_sql_server` >/dev/null 2>/dev/null
sleep .1;

while [ "x$(pidof2 eagle_sql_server)" != "x" ];
do
    sleep .05;
done;

../eagle_sql_server --nosave -q test_databases/loaded_webstore.db >/dev/null 2>&1 &
SERVER_PID=$!

sleep 1;

echo -en "\n-- Query12:\n\n"
warmtime ./eagle_sql_server_client test_scripts/webstore/query12_sales_by_manufacturer.sql 2>&1 >/dev/null
echo -en "\n-- test3left:\n\n"
warmtime ./eagle_sql_server_client test_scripts/test3left.sql 2>&1 >/dev/null
echo -en "\n-- full_webstore_run2:\n\n"
warmtime ./eagle_sql_server_client test_scripts/full_webstore_run2.sql 2>&1 >/dev/null

kill "${SERVER_PID}"
