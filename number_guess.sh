#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -q -c"

echo "Enter your username:"
read -r USERNAME

USERNAME_SQL=${USERNAME//\'/\'\'}

USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME_SQL'")

if [[ -z "$USER_ID" ]]
then
  USER_ID=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME_SQL') RETURNING user_id")

  DB_USERNAME=$($PSQL "SELECT username FROM users WHERE user_id=$USER_ID")

  echo "Welcome, $DB_USERNAME! It looks like this is your first time here."
else
  DB_USERNAME=$($PSQL "SELECT username FROM users WHERE user_id=$USER_ID")

  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id=$USER_ID")

  BEST_GAME=$($PSQL "SELECT COALESCE(MIN(number_of_guesses), 0) FROM games WHERE user_id=$USER_ID")

  echo "Welcome back, $DB_USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
NUMBER_OF_GUESSES=0

echo "Guess the secret number between 1 and 1000:"
read -r GUESS

while true
do
  if [[ ! $GUESS =~ ^-?[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  else
    if [[ $GUESS == -* ]]
    then
      GUESS_NUMBER=$((-10#${GUESS#-}))
    else
      GUESS_NUMBER=$((10#$GUESS))
    fi

    NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES + 1))

    if (( GUESS_NUMBER > SECRET_NUMBER ))
    then
      echo "It's lower than that, guess again:"
    elif (( GUESS_NUMBER < SECRET_NUMBER ))
    then
      echo "It's higher than that, guess again:"
    else
      break
    fi
  fi

  read -r GUESS
done

echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

$PSQL "INSERT INTO games(user_id, number_of_guesses) VALUES($USER_ID, $NUMBER_OF_GUESSES)" > /dev/null