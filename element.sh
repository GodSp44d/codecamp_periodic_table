#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [ "$#" -eq 0 ]; then
  echo "Please provide an element as an argument."
  exit
fi

USER_INPUT="$1"

# 1. Atomic number (integer)
if [[ "$USER_INPUT" =~ ^[0-9]+$ ]]; then
    ELEMENT=$($PSQL "SELECT e.atomic_number,e.symbol,e.name,p.atomic_mass,p.melting_point_celsius,p.boiling_point_celsius,t.type FROM elements e LEFT JOIN properties p ON e.atomic_number = p.atomic_number LEFT JOIN types t ON p.type_id=t.type_id WHERE e.atomic_number=$USER_INPUT;")
# 2. Symbol (single letter)
elif [[ "$USER_INPUT" =~ ^[a-zA-Z]{1,2}$ ]]; then
    ELEMENT=$($PSQL "SELECT e.atomic_number,e.symbol,e.name,p.atomic_mass,p.melting_point_celsius,p.boiling_point_celsius,t.type FROM elements e LEFT JOIN properties p ON e.atomic_number = p.atomic_number LEFT JOIN types t ON p.type_id=t.type_id WHERE e.symbol='$USER_INPUT';")
# 3. Name (word)
else
    ELEMENT=$($PSQL "SELECT e.atomic_number,e.symbol,e.name,p.atomic_mass,p.melting_point_celsius,p.boiling_point_celsius,t.type FROM elements e LEFT JOIN properties p ON e.atomic_number = p.atomic_number LEFT JOIN types t ON p.type_id=t.type_id WHERE e.name='$USER_INPUT';")
fi

# Check if any result
if [[ -z "$ELEMENT" ]]; then
    echo "I could not find that element in the database."
    exit
fi

# Read data into variables
IFS="|" read -r ATOMIC_NUMBER SYMBOL NAME ATOMIC_MASS MELTING_POINT BOILING_POINT TYPE <<< "$ELEMENT"

# Output exactly as freeCodeCamp expects
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
