#!/bin/bash

# Define the PSQL command variable to query the database
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# 1. Check if an argument is provided
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
else
  # 2. Determine if the input is a Number or a String (Symbol/Name)
  # If input is a number (regex checks for digits)
  if [[ $1 =~ ^[0-9]+$ ]]
  then
    CONDITION="atomic_number=$1"
  else
    # If input is a string
    CONDITION="symbol='$1' OR name='$1'"
  fi

  # 3. Query the database
  # We join elements, properties, and types tables to get all required data
  ELEMENT_RESULT=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements INNER JOIN properties USING(atomic_number) INNER JOIN types USING(type_id) WHERE $CONDITION")

  # 4. Check if the result is empty (Element not found)
  if [[ -z $ELEMENT_RESULT ]]
  then
    echo "I could not find that element in the database."
  else
    # 5. Format the output
    # We use 'read' with IFS='|' because psql output with --no-align uses | as separator
    echo "$ELEMENT_RESULT" | while IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING
    do
      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
    done
  fi
fi
