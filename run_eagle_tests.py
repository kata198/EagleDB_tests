#!/usr/bin/env python3
##################################################################################
#    Eagle/EagleDB/EagleSQL  / tests -- run_eagle_tests.py
#
#    Copyright (c) 2026 Timothy Savannah
#
#    This program is free software; you can redistribute it and/or modify
#    it under the terms of the GNU General Public License as published by
#    the Free Software Foundation; version 2 of the License only.
#
#    This program is distributed in the hope that it will be useful,
#    but WITHOUT ANY WARRANTY; without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#    GNU General Public License for more details.
#
#    You should have received a copy of the GNU General Public License
#    along with this program as LICENSE; if not, see <https://www.gnu.org/licenses/>
#
#SPDX-License-Identifier: GPL-2.0-only
#
#    run_eagle_tests.py - Run the Eagle test suite
#
#           Whenever possible, the expected results are generated from sqlite3 and we ensure
#           byte-for-byte output.
#
#           In some cases, like floating point precision or using Eagle-only features, we may generate with a modified script or with proven evaluation
#
##################################################################################


import os
import re
import shutil
import subprocess
import sys
import time
import tempfile
from typing import Dict, List, Optional, Pattern, Tuple

from pathlib import Path

# color codes
COLOR_RED = "\033[31m"
COLOR_BOLD_RED = "\033[1;31m"
#COLOR_BOLD_RED = "\033[1;36m"
COLOR_GREEN = "\033[32m"
COLOR_BOLD_GREEN = "\033[1;32m"
COLOR_ORANGE = "\033[38;5;208m"
COLOR_RESET = "\033[0m"
COLOR_BOLD_CYAN = "\033[1;36m"

COLOR_LOW_INTENSITY = "\033[6;m"

COLOR_LOW_INTENSITY_CYAN = "\033[6;36m"
COLOR_LOW_INTENSITY_GREEN = "\033[6;32m"

COLOR_DEFAULT_FIXED_WIDTH = "\033[6;m"

# Category name -> list of [databaseName, sqlFileName, expectedOutputFileName].
# Paths are relative to test_databases/, test_scripts/, expected_output/ 
TEST_ITEMS: Dict[str, List[List[str]]] = {
    "join": [
        ["loaded_webstore.db", "test3.sql", "test3.txt"],
        ["loaded_webstore.db", "test3left.sql", "test3left.txt"],
        ["smallwebstore.db", "tertiaryjoin1.sql", "tertiaryjoin1.txt"],
        ["smallwebstore.db", "tertiaryjoin2.sql", "tertiaryjoin2.txt"],
        ["smalltriple.db", "test3triple.sql", "smalltriple.txt"],
        ["loaded_webstore.db", "test3triple.sql", "test3triple.txt"],
        ["normalized_users.db", "normalized_users_joins2.sql", "normalized_users_joins2.txt"],
        ["loaded_webstore.db", "joins_with_constants.sql", "joins_with_constants.txt"],
        ["", "string_join_test.sql", "string_join_test.txt"],
        ["loaded_webstore.db", "table_aliases_multi_table.sql", "table_aliases_multi_table.txt"],
    ],
    "select": [
        ["randusers1_14000.db", "users_select_range1.sql", "users1_select_range1.txt"],
        ["normalized_users.db", "subquery_normalized_users.sql", "subquery_normalized_users.txt"],
        ["normalized_users.db", "normalized_users_count_star.sql", "normalized_users_count_star.txt"],
        ["randusers1_14000.db", "constant_selects.sql", "randusers_constant_selects.txt"],
        ["emptyusers.db", "test_mixed_type_filtering.sql", "test_mixed_type_filtering.txt"],
        ["emptyusers_noindexes.db", "test_mixed_type_filtering.sql", "test_mixed_type_filtering.txt"],
        ["loaded_webstore.db", "field_aliases_group_and_sort.sql", "field_aliases_group_and_sort.txt"],
        ["randusers1_14000.db", "single_tablename_alias.sql", "randusers_single_tablename_alias.txt"],
        ["randusers1_14000.db", "where_on_field_alias_single_table.sql", "where_on_field_alias_single_table.txt"],
        ["randusers1_14000.db", "users_offset_and_limit.sql", "randusers_offset_and_limit.txt"],
        ["normalized_users.db", "field_name_collisions.sql", "normusers_field_name_collisions.txt"],
    ],

    "insert" : [
        ["randusers1_14000.db" , "insert_mixed_field_types.sql", "insert_mixed_field_types__randusers.txt"],
        ["normalized_users.db" , "insert_mixed_field_types.sql", "insert_mixed_field_types__normalized_users.txt"],
    ],

    "update" : [
        ["randusers1_14000.db", "users_update_and_search.sql", "randusers_update_and_search.txt"],
        ["normalized_users.db", "users_update_and_search.sql", "normalized_users_update_and_search.txt"],
    ],

    "delete": [
        ["randusers1_14000.db", "randusers_delete_and_search1.sql", "randusers_delete_and_search1.txt"],
    ],

    "groups": [
        ["normalized_users.db", "normalized_users_groupby1.sql", "normalized_users_groupby1.txt"],
    ],

    "math" : [
        ["loaded_webstore.db", "query_math_single_table_no_groups.sql", "query_math_single_table_no_groups.txt"],
        ["loaded_webstore.db", "query_math_single_table_with_groups.sql", "query_math_single_table_with_groups.txt"],
        ["loaded_webstore.db", "query_math_joins_no_group.sql", "query_math_joins_no_group.txt"],
        ["loaded_webstore.db", "query_math_joins_with_groups.sql", "query_math_joins_with_groups.txt"],
        ["randusers1_14000.db", "query_math_update.sql", "query_math_update.txt"],
    ],

    "webstore" : [
        ["loaded_webstore.db", "webstore/query1_catalog_search.sql", "webstore/query1_catalog_search.txt"],
        ["loaded_webstore.db", "webstore/query2_catalog_search_sortorder.sql", "webstore/query2_catalog_search_sortorder.txt"],
        ["loaded_webstore.db", "webstore/query3_manufacturer_catalog.sql", "webstore/query3_manufacturer_catalog.txt"],
        ["loaded_webstore.db", "webstore/query4_specific_user_cart_join.sql", "webstore/query4_specific_user_cart_join.txt"],
        ["loaded_webstore.db", "webstore/query12_sales_by_manufacturer.sql", "webstore/query12_sales_by_manufacturer.txt"],
        ["loaded_webstore__noindexes.db", "webstore/query12_sales_by_manufacturer.sql", "webstore/query12_sales_by_manufacturer.txt"],
        ["loaded_webstore.db", "webstore/query13_sales_by_category_manufacturer_group.sql", "webstore/query13_sales_by_category_manufacturer_group.txt"],
        ["loaded_webstore.db", "webstore/query14_cart_counts.sql", "webstore/query14_cart_counts.txt"],
        ["loaded_webstore.db", "webstore/query16_out_of_stock_or.sql", "webstore/query16_out_of_stock_or.txt"],
        # Query 17 and 18 are test3 and test3left
        ["loaded_webstore.db", "webstore/query18_price_band_sort.sql", "webstore/query18_price_band_sort.txt"],
        ["loaded_webstore.db", "webstore/query19_top_line_items.sql", "webstore/query19_top_line_items.txt"],
    ],

    "full_webstore" : [
        ["loaded_webstore.db", "full_webstore_run2.sql", "full_webstore_run2.txt"],
    ],

}


for _categoryItems in TEST_ITEMS.values():
    for _item in _categoryItems:
        if _item[0]: # Only prepend if a source database is provided
            _item[0] = "test_databases/" + _item[0]
        _item[1] = "test_scripts/" + _item[1]
        _item[2] = "expected_output/" + _item[2]

CONTINUE_AFTER_FAILURE = True
#CONTINUE_AFTER_FAILURE = False


def runSingleTest(databaseName: str, sqlFileName: str, expectedOutputFileName: str, runtimeLst: list, keepMode: bool) -> bool:
    """
    """
    # Safe command that is always printed on failure. Includes -q and --nosave
    # so re-running it cannot overwrite the golden test databases.
    originalCommand = ["./eagle_sql_cli", databaseName, "-q", "--nosave", "-f", sqlFileName]

    temporaryDatabasePath = None

    if keepMode:
        # Create a unique temporary database under /tmp and copy the source into it.
        temporaryFile = tempfile.NamedTemporaryFile(suffix=".db", dir="/tmp", delete=False)
        temporaryDatabasePath = temporaryFile.name
        temporaryFile.close()

        try:
            shutil.copy(databaseName, temporaryDatabasePath)
        except OSError as osError:
            print(f"{COLOR_BOLD_RED}FAILED:{COLOR_RESET} ON GENERIC  {sqlFileName} against {databaseName}: Cannot copy database ({osError})")
            print(f"{COLOR_ORANGE}{' '.join(originalCommand)}{COLOR_RESET}")
            if temporaryDatabasePath:
                print(f"Test database available at: {temporaryDatabasePath}")
            return False

        # Command that actually runs uses the temporary copy (no --nosave needed).
        runCommand = ["./eagle_sql_cli", temporaryDatabasePath, "-q", "-f", sqlFileName]
    else:
        # Default: run against the original database with --nosave so nothing is written.
        runCommand = ["./eagle_sql_cli", databaseName, "-q", "--nosave", "-f", sqlFileName]

    startTime = time.time()
    try:
        completedProcess = subprocess.run(
            runCommand,
            env=os.environ,
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
            check=False,
        )
    except OSError as osError:
        print(f"{COLOR_BOLD_RED}FAILED:{COLOR_RESET} ON GENERIC  {sqlFileName} against {databaseName}: {osError}")
        print(f" {COLOR_ORANGE}{' '.join(originalCommand)}{COLOR_RESET}")
        if keepMode and temporaryDatabasePath:
            print(f"Test database available at: {temporaryDatabasePath}")

        endTime = time.time()
        runtimeLst[0] += endTime - startTime
        return False

    endTime = time.time()
    runtimeLst[0] += endTime - startTime

    if completedProcess.returncode != 0:
        print(f"{COLOR_BOLD_RED}FAILED:{COLOR_RESET} PROGRAM RETURNED NON-ZERO ON {sqlFileName} against {databaseName}: Non-zero exit ({completedProcess.returncode})")
        print(f" {COLOR_ORANGE}{' '.join(originalCommand)}{COLOR_RESET}")
        if keepMode and temporaryDatabasePath:
            print(f"Test database available at: {temporaryDatabasePath}")
        return False

    try:
        with open(expectedOutputFileName, "r", encoding="utf-8") as expectedFile:
            expectedOutput = expectedFile.read()
    except OSError as osError:
        print(f"{COLOR_BOLD_RED}FAILED:{COLOR_RESET} NO OUTPUT FROM TEST ON {sqlFileName} against {databaseName}: Cannot read expected output ({osError})")
        print(f" {COLOR_ORANGE}{' '.join(originalCommand)}{COLOR_RESET}")
        if keepMode and temporaryDatabasePath:
            print(f"Test database available at: {temporaryDatabasePath}")
        return False

    actualOutput = completedProcess.stdout

    if actualOutput != expectedOutput:
        print(f"{COLOR_BOLD_RED}FAILED:{COLOR_RESET} TEST OUTPUT DOES NOT MATCH ON  {sqlFileName} against {databaseName}. ")
        print(f" {COLOR_ORANGE}{' '.join(originalCommand)}{COLOR_RESET}")
        if keepMode and temporaryDatabasePath:
            print(f"Test database available at: {temporaryDatabasePath}")

        # Row-count difference (lines in the output).
        expectedRows = len(expectedOutput.splitlines())
        actualRows = len(actualOutput.splitlines())

        if expectedRows != actualRows:
            print(f"    (Expected {COLOR_LOW_INTENSITY_CYAN}{expectedRows} rows{COLOR_RESET}, but {COLOR_BOLD_CYAN}got {actualRows}{COLOR_RESET})")
        else:
            print(f"    (Rowcount {COLOR_LOW_INTENSITY_GREEN}{actualRows} OK{COLOR_RESET}, but {COLOR_BOLD_CYAN}Data mismatch.{COLOR_RESET})")

        print("")

        return False

    # Success: remove the temporary database if we created one.
    if keepMode and temporaryDatabasePath:
        try:
            os.remove(temporaryDatabasePath)
        except OSError:
            # Non-fatal; the test itself passed.
            pass

    return True


def selectCategories(commandLineArguments: List[str]) -> List[str]:
    """
    """
    excludeMode = False
    namedCategories: List[str] = []

    for argument in commandLineArguments:
        if argument in ("--exclude", "--no"):
            excludeMode = True
        else:
            namedCategories.append(argument)

    allCategoryNames = list(TEST_ITEMS.keys())

    if excludeMode:
        if not namedCategories:
            return allCategoryNames

        unknownCategories = [categoryName for categoryName in namedCategories if categoryName not in TEST_ITEMS]
        if unknownCategories:
            print(f"Unknown categories to exclude: {', '.join(unknownCategories)}")
            sys.exit(1)

        return [categoryName for categoryName in allCategoryNames if categoryName not in namedCategories]

    if not namedCategories:
        return allCategoryNames

    unknownCategories = [categoryName for categoryName in namedCategories if categoryName not in TEST_ITEMS]
    if unknownCategories:
        print(f"Unknown categories: {', '.join(unknownCategories)}")
        sys.exit(1)

    # Preserve order of first appearance, drop duplicates.
    selectedCategories: List[str] = []
    for categoryName in namedCategories:
        if categoryName not in selectedCategories:
            selectedCategories.append(categoryName)
    return selectedCategories


def main() -> int:
    """
    """

    # Parse flags: --keep and -m/--match PATTERN. Everything else is a category name.
    keepMode = False
    matchPattern: Optional[str] = None
    filteredArguments: List[str] = []

    args = sys.argv[1:]
    index = 0
    while index < len(args):
        argument = args[index]
        if argument == "--keep":
            keepMode = True
        elif argument in ("-m", "--match"):
            if index + 1 >= len(args):
                print("Error: -m / --match requires a regular expression argument")
                sys.exit(1)
            matchPattern = args[index + 1]
            index += 1  # consume the pattern
        else:
            filteredArguments.append(argument)
        index += 1

    matchRegex: Optional[Pattern[str]] = None
    if matchPattern is not None:
        try:
            matchRegex = re.compile(matchPattern)
        except re.error as regexError:
            print(f"Invalid regular expression for -m: {regexError}")
            sys.exit(1)

    categoriesToRun = selectCategories(filteredArguments)

    numFailed = 0
    numPassed = 0

    totalTimeLst = [ 0.0 ]

    testsToRun = [ item
                       for key, items in TEST_ITEMS.items()
                           if key in categoriesToRun
                   for item in items
                       if matchRegex is None or matchRegex.search(os.path.basename(item[1]))
    ]

    numTestsToRun = len(testsToRun)


    curTestNum = 1

    CLEAR_SCREEN = ' ' * 100

    for databaseName, sqlFileName, expectedOutputFileName in testsToRun:

        sys.stdout.write (f"\r{CLEAR_SCREEN}\r{COLOR_LOW_INTENSITY}  Running ({curTestNum}/{numTestsToRun}): {sqlFileName} ...{COLOR_RESET}")
        testPassed = runSingleTest(databaseName, sqlFileName, expectedOutputFileName, totalTimeLst, keepMode)

        curTestNum += 1

        if testPassed:
            numPassed += 1
        else:
            numFailed += 1
            if not CONTINUE_AFTER_FAILURE:
                return 1

    sys.stdout.write(f"\r{CLEAR_SCREEN}\r")


    if numFailed == 0:
        print(f"\n    {COLOR_BOLD_GREEN}OK!{COLOR_RESET}{COLOR_GREEN}       ( {numPassed} tests passed! ){COLOR_RESET}")
    else:
        print( f"{COLOR_DEFAULT_FIXED_WIDTH}\n{'=' * 55}\n     ({str(numPassed)} / {str(numPassed + numFailed)}) tests passed... ( {COLOR_RED}{numFailed} tests failed {COLOR_RESET})" )

    print ( f"\n{COLOR_DEFAULT_FIXED_WIDTH}Ran for {round(totalTimeLst[0], 5)} seconds...\n{COLOR_RESET}")

    return 0


# Test databases are too large for github, so we ship them gzipped and ensure they are extracted, here.
def ensure_databases_unzipped():
    if not os.path.exists('test_databases/loaded_webstore.db'):
        subprocess.Popen("cd test_databases; gunzip -k *.gz", shell=True).wait()

if __name__ == "__main__":
    os.chdir(Path(__file__).resolve().parent)
    os.environ['ASAN_OPTIONS'] = 'detect_leaks=0'

    ensure_databases_unzipped()

    sys.exit(main())
