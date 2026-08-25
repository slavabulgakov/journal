#!/bin/bash

DB_PATH="../Resources/DefaultDataSet/Journal.sqlite"
COLUMN="ZISSYSTEMPREFILLED"

for TABLE in ZATTACHMENT ZCUSTOMFIELDDEFINITION ZFOLDER ZNOTE; do
    COLUMN_EXISTS=$(sqlite3 "$DB_PATH" "
        SELECT EXISTS (
            SELECT 1
            FROM pragma_table_info('$TABLE')
            WHERE name = '$COLUMN'
        );
    ")

    if [ "$COLUMN_EXISTS" -eq 0 ]; then
        echo "Adding $COLUMN to $TABLE..."

        sqlite3 "$DB_PATH" "
            ALTER TABLE $TABLE
            ADD COLUMN $COLUMN INTEGER DEFAULT 0;
        "
    else
        echo "$COLUMN already exists in $TABLE."
    fi

    echo "Setting $COLUMN = 1 in $TABLE..."

    sqlite3 "$DB_PATH" "
        UPDATE $TABLE
        SET $COLUMN = 1;
    "
done
